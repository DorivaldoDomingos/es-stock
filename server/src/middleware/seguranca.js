// Segurança básica da API, sem pacotes extra: cabeçalhos e limite de tentativas.
const { ErroHttp } = require('../utils/erros');

// Cabeçalhos que impedem alguns ataques comuns de browsers.
function cabecalhos(req, res, next) {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  res.setHeader('Cache-Control', 'no-store');
  // atrás de um túnel HTTPS (cloudflared, ngrok), pede ao browser para usar sempre HTTPS
  if (req.secure || req.headers['x-forwarded-proto'] === 'https') {
    res.setHeader('Strict-Transport-Security', 'max-age=15552000');
  }
  next();
}

// Contador de tentativas por chave (por exemplo IP + email), em memória.
// Passado o tempo da janela, o contador volta a zero.
function criarContador({ janelaMs, maximo }) {
  const registos = new Map(); // chave -> { n, inicio }

  const limpeza = setInterval(() => {
    const agora = Date.now();
    for (const [chave, r] of registos) {
      if (agora - r.inicio >= janelaMs) registos.delete(chave);
    }
  }, 60 * 1000);
  limpeza.unref(); // não impede o processo de terminar

  return {
    // milissegundos que faltam até poder tentar outra vez (0 = pode tentar)
    espera(chave) {
      const r = registos.get(chave);
      if (!r) return 0;
      const passou = Date.now() - r.inicio;
      if (passou >= janelaMs) {
        registos.delete(chave);
        return 0;
      }
      return r.n >= maximo ? janelaMs - passou : 0;
    },
    somar(chave) {
      const r = registos.get(chave);
      if (!r || Date.now() - r.inicio >= janelaMs) {
        registos.set(chave, { n: 1, inicio: Date.now() });
      } else {
        r.n += 1;
      }
    },
    limpar(chave) {
      registos.delete(chave);
    },
  };
}

// Lança 429 se ainda não passou o tempo de espera.
function exigirEspera(contador, chave, res, mensagem) {
  const falta = contador.espera(chave);
  if (falta > 0) {
    const minutos = Math.ceil(falta / 60000);
    res.setHeader('Retry-After', String(Math.ceil(falta / 1000)));
    throw new ErroHttp(429, `${mensagem} Tente novamente dentro de ${minutos} minuto${minutos === 1 ? '' : 's'}.`);
  }
}

const numero = (valor, omissao) => {
  const n = Number(valor);
  return Number.isFinite(n) && n > 0 ? n : omissao;
};

// Palavras-passe erradas: por omissão 10 falhas em 15 minutos para o mesmo email e IP.
const falhasDeLogin = criarContador({
  janelaMs: numero(process.env.LOGIN_JANELA_MIN, 15) * 60 * 1000,
  maximo: numero(process.env.LOGIN_MAX_FALHAS, 10),
});

// Criação de contas: por omissão 30 por hora e por IP.
const criacaoDeContas = criarContador({
  janelaMs: 60 * 60 * 1000,
  maximo: numero(process.env.REGISTO_MAX_HORA, 30),
});

module.exports = { cabecalhos, criarContador, exigirEspera, falhasDeLogin, criacaoDeContas };
