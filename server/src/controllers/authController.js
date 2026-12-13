const bcrypt = require('bcryptjs');
const UtilizadorModel = require('../models/utilizadorModel');
const { criarToken } = require('../middleware/auth');
const { exigirEspera, falhasDeLogin, criacaoDeContas } = require('../middleware/seguranca');
const { ErroHttp } = require('../utils/erros');

// NIF português: 9 dígitos com dígito de controlo (módulo 11)
function nifValido(nif) {
  if (!/^\d{9}$/.test(nif)) return false;
  const soma = nif.slice(0, 8).split('').reduce((t, d, i) => t + Number(d) * (9 - i), 0);
  const resto = soma % 11;
  return Number(nif[8]) === (resto < 2 ? 0 : 11 - resto);
}

// valida e limpa os dados de uma conta nova (usado pelo registo e pela criação feita pelo gestor)
async function validarConta(corpo) {
  const { nome, email, password, nif, telefone, morada } = corpo || {};
  const nomeLimpo = String(nome || '').trim();
  const emailLimpo = String(email || '').trim().toLowerCase();

  if (nomeLimpo.length < 2) throw new ErroHttp(400, 'Indique o nome completo');
  if (nomeLimpo.length > 100) throw new ErroHttp(400, 'O nome é demasiado longo');
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailLimpo)) throw new ErroHttp(400, 'Email inválido');
  if (String(password || '').length < 8) {
    throw new ErroHttp(400, 'A palavra-passe precisa de pelo menos 8 caracteres');
  }
  const nifLimpo = String(nif || '').replace(/\s/g, '');
  if (nifLimpo && !nifValido(nifLimpo)) throw new ErroHttp(400, 'NIF inválido');
  if (await UtilizadorModel.porEmail(emailLimpo)) {
    throw new ErroHttp(409, 'Já existe uma conta com esse email');
  }

  return {
    nome: nomeLimpo,
    email: emailLimpo,
    passwordHash: await bcrypt.hash(String(password), 10),
    nif: nifLimpo || null,
    telefone: String(telefone || '').trim() || null,
    morada: String(morada || '').trim() || null,
  };
}

const AuthController = {
  async login(req, res) {
    const { email, password } = req.body || {};
    if (!email || !password) throw new ErroHttp(400, 'Indique o email e a palavra-passe');

    const emailLimpo = String(email).trim().toLowerCase();
    // limite de tentativas falhadas por email e IP (contra adivinhar palavras-passe)
    const chave = `${req.ip}|${emailLimpo}`;
    exigirEspera(falhasDeLogin, chave, res, 'Demasiadas tentativas falhadas.');

    const utilizador = await UtilizadorModel.porEmail(emailLimpo);
    // a mesma mensagem para email errado e palavra-passe errada
    const certa = utilizador && utilizador.ativo
      ? await bcrypt.compare(String(password), utilizador.password_hash)
      : false;
    if (!certa) {
      falhasDeLogin.somar(chave);
      throw new ErroHttp(401, 'Credenciais inválidas');
    }
    falhasDeLogin.limpar(chave);

    res.json({
      token: criarToken(utilizador),
      utilizador: { id: utilizador.id, nome: utilizador.nome, perfil: utilizador.perfil },
    });
  },

  // criar conta: fica sempre como operador (o gestor cria contas de gestor em POST /utilizadores)
  async registar(req, res) {
    exigirEspera(criacaoDeContas, req.ip, res, 'Foram criadas demasiadas contas a partir deste dispositivo.');
    const dados = await validarConta(req.body);
    const id = await UtilizadorModel.criar(dados);
    criacaoDeContas.somar(req.ip);
    const utilizador = { id, nome: dados.nome, perfil: 'operador' };
    res.status(201).json({ token: criarToken(utilizador), utilizador });
  },

  // só o gestor: cria a conta de um funcionário com o perfil e o cargo escolhidos
  async criarConta(req, res) {
    const perfil = String((req.body || {}).perfil || 'operador').trim().toLowerCase();
    if (!['operador', 'gestor'].includes(perfil)) throw new ErroHttp(400, 'Perfil inválido');
    const cargoPedido = String((req.body || {}).cargo || '').trim();
    if (cargoPedido.length > 60) throw new ErroHttp(400, 'O cargo é demasiado longo');
    const cargo = cargoPedido || (perfil === 'gestor' ? 'Gestor de armazém' : 'Operador de armazém');

    const dados = await validarConta(req.body);
    const id = await UtilizadorModel.criar({ ...dados, perfil, cargo });
    res.status(201).json({ id, nome: dados.nome, email: dados.email, perfil, cargo });
  },

  // ficha de quem fez login (id, nome, cargo, perfil, NIF, email, telefone, morada)
  async eu(req, res) {
    const ficha = await UtilizadorModel.ficha(req.utilizador.id);
    if (!ficha) throw new ErroHttp(404, 'Utilizador não encontrado');
    res.json(ficha);
  },

  async utilizadores(req, res) {
    res.json(await UtilizadorModel.listar());
  },
};

module.exports = AuthController;
