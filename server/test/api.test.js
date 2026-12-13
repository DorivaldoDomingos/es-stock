// Testes da API. Precisam do servidor a correr (npm start) e da base de dados populada.
// Executar:  npm test      (variável API_URL para outro endereço)
const test = require('node:test');
const assert = require('node:assert/strict');

const BASE = process.env.API_URL || 'http://localhost:3000';
const SENHA = 'EsStock2026!';

async function pedir(metodo, caminho, { token, corpo } = {}) {
  const resposta = await fetch(BASE + caminho, {
    method: metodo,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: corpo ? JSON.stringify(corpo) : undefined,
  });
  const texto = await resposta.text();
  return { status: resposta.status, dados: texto ? JSON.parse(texto) : null };
}

async function entrar(email) {
  const r = await pedir('POST', '/auth/login', { corpo: { email, password: SENHA } });
  assert.equal(r.status, 200);
  return r.dados.token;
}

test('login com credenciais erradas devolve 401', async () => {
  const r = await pedir('POST', '/auth/login', {
    corpo: { email: 'dorivaldo.domingos@electrosmart.pt', password: 'errada' },
  });
  assert.equal(r.status, 401);
});

test('pedido sem token devolve 401', async () => {
  assert.equal((await pedir('GET', '/artigos')).status, 401);
});

test('gestor e operador entram com o perfil certo', async () => {
  const g = await pedir('POST', '/auth/login', {
    corpo: { email: 'dorivaldo.domingos@electrosmart.pt', password: SENHA },
  });
  const o = await pedir('POST', '/auth/login', {
    corpo: { email: 'alcides.sequeira@electrosmart.pt', password: SENHA },
  });
  assert.equal(g.dados.utilizador.perfil, 'gestor');
  assert.equal(o.dados.utilizador.perfil, 'operador');
});

test('lista de artigos e pesquisa', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const todos = await pedir('GET', '/artigos', { token });
  assert.equal(todos.status, 200);
  assert.ok(todos.dados.length >= 23);
  const redes = await pedir('GET', '/artigos?categoria=Redes&q=switch', { token });
  assert.equal(redes.dados.length, 1);
  assert.equal(redes.dados[0].codigo, 'ES-RED-0009');
});

test('o código lido no QR devolve a ficha do artigo', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const r = await pedir('GET', '/artigos/codigo/ES-CAB-0107', { token });
  assert.equal(r.status, 200);
  assert.equal(r.dados.nome, 'Cabo HDMI 2 m');
  assert.equal((await pedir('GET', '/artigos/codigo/XX-0000', { token })).status, 404);
});

test('alertas incluem os artigos sem stock', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const r = await pedir('GET', '/alertas', { token });
  assert.ok(r.dados.length >= 4);
  assert.ok(r.dados.some((a) => a.codigo === 'ES-CAB-0107' && a.estado === 'sem_stock'));
});

test('operador não pode criar artigos, gestor pode e o código é gerado', async () => {
  const op = await entrar('alcides.sequeira@electrosmart.pt');
  const gestor = await entrar('dorivaldo.domingos@electrosmart.pt');
  const corpo = { nome: 'Artigo de teste', categoriaId: 2, localizacaoId: 4, stockMinimo: 2 };
  assert.equal((await pedir('POST', '/artigos', { token: op, corpo })).status, 403);
  const criado = await pedir('POST', '/artigos', { token: gestor, corpo });
  assert.equal(criado.status, 201);
  assert.match(criado.dados.codigo, /^ES-AUT-\d{4}$/);
  assert.equal(criado.dados.stock, 0);
  // limpeza
  assert.equal((await pedir('DELETE', `/artigos/${criado.dados.id}`, { token: gestor })).status, 204);
});

test('cadastrar material com um código lido (QR ou código de barras)', async () => {
  const gestor = await entrar('dorivaldo.domingos@electrosmart.pt');
  const ean = '5601234567890';
  const corpo = { nome: 'Material com código de barras', categoriaId: 3, localizacaoId: 6, stockMinimo: 1, codigo: ean };
  const criado = await pedir('POST', '/artigos', { token: gestor, corpo });
  assert.equal(criado.status, 201);
  assert.equal(criado.dados.codigo, ean);
  assert.equal((await pedir('GET', `/artigos/codigo/${ean}`, { token: gestor })).dados.nome, corpo.nome);
  assert.equal((await pedir('POST', '/artigos', { token: gestor, corpo })).status, 409);
  assert.equal((await pedir('POST', '/artigos', { token: gestor, corpo: { ...corpo, codigo: 'ab' } })).status, 400);
  assert.equal((await pedir('DELETE', `/artigos/${criado.dados.id}`, { token: gestor })).status, 204);
});

test('ficha do utilizador: id, cargo, perfil, NIF e contactos', async () => {
  const token = await entrar('dorivaldo.domingos@electrosmart.pt');
  const r = await pedir('GET', '/auth/eu', { token });
  assert.equal(r.status, 200);
  assert.equal(r.dados.nome, 'Dorivaldo Domingos');
  assert.equal(r.dados.perfil, 'gestor');
  assert.equal(r.dados.cargo, 'Responsável de armazém');
  assert.match(r.dados.nif, /^\d{9}$/);
  assert.equal(r.dados.email, 'dorivaldo.domingos@electrosmart.pt');
  assert.equal((await pedir('GET', '/auth/eu')).status, 401);
});

test('clientes e fornecedores vêm da base de dados', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const clientes = await pedir('GET', '/clientes', { token });
  const fornecedores = await pedir('GET', '/fornecedores', { token });
  assert.equal(clientes.status, 200);
  assert.equal(fornecedores.status, 200);
  assert.ok(clientes.dados.some((c) => c.nome === 'Hotel Sol Algarve'));
  assert.ok(fornecedores.dados.some((f) => f.nome === 'SecureTech'));
});

test('saída: valida cliente e stock, atualiza o stock (calculado) e cria alerta', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const codigo = 'ES-SEN-0023'; // stock 4, mínimo 2
  const cliente = (await pedir('GET', '/clientes', { token })).dados.find((c) => c.nome === 'Hotel Sol Algarve');
  const fornecedor = (await pedir('GET', '/fornecedores', { token })).dados.find((f) => f.nome === 'SecureTech');

  const semCliente = await pedir('POST', '/movimentos', { token, corpo: { codigo, tipo: 'saida', quantidade: 1 } });
  assert.equal(semCliente.status, 400);

  const clienteFalso = await pedir('POST', '/movimentos', {
    token, corpo: { codigo, tipo: 'saida', quantidade: 1, clienteId: 999999 },
  });
  assert.equal(clienteFalso.status, 400);

  const demais = await pedir('POST', '/movimentos', {
    token, corpo: { codigo, tipo: 'saida', quantidade: 999, clienteId: cliente.id },
  });
  assert.equal(demais.status, 400);
  assert.match(demais.dados.erro, /insuficiente/i);

  const antes = (await pedir('GET', `/artigos/codigo/${codigo}`, { token })).dados.stock;
  const ok = await pedir('POST', '/movimentos', {
    token, corpo: { codigo, tipo: 'saida', quantidade: 3, clienteId: cliente.id },
  });
  assert.equal(ok.status, 201);
  assert.equal(ok.dados.stockAntes, antes);
  assert.equal(ok.dados.stockDepois, antes - 3);
  assert.equal(ok.dados.emAlerta, true);
  // o stock lido da vista bate certo com o devolvido pela API
  assert.equal((await pedir('GET', `/artigos/codigo/${codigo}`, { token })).dados.stock, antes - 3);

  const alertas = (await pedir('GET', '/alertas', { token })).dados;
  assert.ok(alertas.some((a) => a.codigo === codigo));

  // a entrada seguinte repõe o stock e o artigo sai dos alertas
  const semFornecedor = await pedir('POST', '/movimentos', { token, corpo: { codigo, tipo: 'entrada', quantidade: 3 } });
  assert.equal(semFornecedor.status, 400);
  const entrada = await pedir('POST', '/movimentos', {
    token, corpo: { codigo, tipo: 'entrada', quantidade: 3, fornecedorId: fornecedor.id },
  });
  assert.equal(entrada.dados.stockDepois, antes);
  assert.equal(entrada.dados.emAlerta, false);

  // o histórico mostra o movimento com o nome do cliente (tipo e destino calculados na vista)
  const hist = (await pedir('GET', `/movimentos?codigo=${codigo}&limite=2`, { token })).dados;
  assert.equal(hist[0].tipo, 'entrada');
  assert.equal(hist[0].destinoOrigem, 'SecureTech');
  assert.equal(hist[1].tipo, 'saida');
  assert.equal(hist[1].destinoOrigem, 'Hotel Sol Algarve');
});

test('o tipo ajuste já não existe', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const r = await pedir('POST', '/movimentos', { token, corpo: { codigo: 'ES-SEN-0023', tipo: 'ajuste', quantidade: 5 } });
  assert.equal(r.status, 400);
});

test('histórico filtra por tipo e período', async () => {
  const token = await entrar('alcides.sequeira@electrosmart.pt');
  const r = await pedir('GET', '/movimentos?tipo=entrada&dias=30', { token });
  assert.equal(r.status, 200);
  assert.ok(r.dados.length > 0);
  assert.ok(r.dados.every((m) => m.tipo === 'entrada'));
  assert.equal((await pedir('GET', '/movimentos?tipo=roubo', { token })).status, 400);
});

test('estatísticas só para o gestor, com sugestão de Monte Carlo', async () => {
  const op = await entrar('alcides.sequeira@electrosmart.pt');
  const gestor = await entrar('dorivaldo.domingos@electrosmart.pt');
  assert.equal((await pedir('GET', '/estatisticas', { token: op })).status, 403);
  const r = await pedir('GET', '/estatisticas', { token: gestor });
  assert.equal(r.status, 200);
  assert.ok(r.dados.length > 0);
  const hdmi = r.dados.find((e) => e.codigo === 'ES-CAB-0107');
  assert.ok(hdmi.sugerido >= hdmi.mediaSemanal);
  // mesma sugestão em dois pedidos seguidos (a semente é fixa)
  const r2 = await pedir('GET', '/estatisticas', { token: gestor });
  assert.equal(r2.dados.find((e) => e.codigo === 'ES-CAB-0107').sugerido, hdmi.sugerido);
});

test('criar conta: valida os dados, cria operador e permite entrar', async () => {
  const email = `teste${Date.now()}@electrosmart.pt`;
  const mau = await pedir('POST', '/auth/registar', { corpo: { nome: 'Teste', email, password: '123' } });
  assert.equal(mau.status, 400);
  const semEmail = await pedir('POST', '/auth/registar', { corpo: { nome: 'Teste', email: 'sem-arroba', password: 'palavra123' } });
  assert.equal(semEmail.status, 400);

  const criada = await pedir('POST', '/auth/registar', {
    corpo: { nome: 'Conta de Teste', email, password: 'palavra123' },
  });
  assert.equal(criada.status, 201);
  assert.equal(criada.dados.utilizador.perfil, 'operador');
  assert.ok(criada.dados.token);

  const repetida = await pedir('POST', '/auth/registar', {
    corpo: { nome: 'Conta de Teste', email, password: 'palavra123' },
  });
  assert.equal(repetida.status, 409);

  const entrar = await pedir('POST', '/auth/login', { corpo: { email, password: 'palavra123' } });
  assert.equal(entrar.status, 200);
  // uma conta nova não é gestor
  const est = await pedir('GET', '/estatisticas', { token: entrar.dados.token });
  assert.equal(est.status, 403);
});

test('editar artigo: só o gestor, valida os campos e o código nunca muda', async () => {
  const gestor = await entrar('dorivaldo.domingos@electrosmart.pt');
  const operador = await entrar('alcides.sequeira@electrosmart.pt');
  const categorias = (await pedir('GET', '/categorias', { token: gestor })).dados;
  const locais = (await pedir('GET', '/localizacoes', { token: gestor })).dados;

  const criado = await pedir('POST', '/artigos', {
    token: gestor,
    corpo: { nome: 'Artigo para editar', categoriaId: categorias[0].id, localizacaoId: locais[0].id, stockMinimo: 3 },
  });
  assert.equal(criado.status, 201);
  const { id, codigo } = criado.dados;

  const semPermissao = await pedir('PUT', `/artigos/${id}`, { token: operador, corpo: { nome: 'X' } });
  assert.equal(semPermissao.status, 403);

  const nomeVazio = await pedir('PUT', `/artigos/${id}`, { token: gestor, corpo: { nome: '   ' } });
  assert.equal(nomeVazio.status, 400);
  const categoriaFalsa = await pedir('PUT', `/artigos/${id}`, { token: gestor, corpo: { categoriaId: 99999 } });
  assert.equal(categoriaFalsa.status, 404);
  const minimoNegativo = await pedir('PUT', `/artigos/${id}`, { token: gestor, corpo: { stockMinimo: -1 } });
  assert.equal(minimoNegativo.status, 400);

  const editado = await pedir('PUT', `/artigos/${id}`, {
    token: gestor,
    corpo: {
      nome: 'Artigo editado', unidade: 'cx', stockMinimo: 7,
      categoriaId: categorias[1].id, localizacaoId: locais[1].id, codigo: 'ES-FALSO-9999',
    },
  });
  assert.equal(editado.status, 200);
  assert.equal(editado.dados.nome, 'Artigo editado');
  assert.equal(editado.dados.unidade, 'cx');
  assert.equal(editado.dados.stockMinimo, 7);
  assert.equal(editado.dados.categoria, categorias[1].nome);
  assert.equal(editado.dados.codigo, codigo); // o código enviado é ignorado
});

test('o gestor cria contas de gestor ou operador; o operador não pode', async () => {
  const gestor = await entrar('dorivaldo.domingos@electrosmart.pt');
  const operador = await entrar('alcides.sequeira@electrosmart.pt');
  const email = `gestor${Date.now()}@electrosmart.pt`;
  const corpo = { nome: 'Gestor de Teste', email, password: 'palavra123', perfil: 'gestor', cargo: 'Chefe de armazém' };

  assert.equal((await pedir('POST', '/utilizadores', { token: operador, corpo })).status, 403);
  assert.equal((await pedir('POST', '/utilizadores', { corpo })).status, 401);
  const perfilMau = await pedir('POST', '/utilizadores', { token: gestor, corpo: { ...corpo, perfil: 'administrador' } });
  assert.equal(perfilMau.status, 400);

  const criada = await pedir('POST', '/utilizadores', { token: gestor, corpo });
  assert.equal(criada.status, 201);
  assert.equal(criada.dados.perfil, 'gestor');
  assert.equal((await pedir('POST', '/utilizadores', { token: gestor, corpo })).status, 409);

  const login = await pedir('POST', '/auth/login', { corpo: { email, password: 'palavra123' } });
  assert.equal(login.status, 200);
  assert.equal(login.dados.utilizador.perfil, 'gestor');
  assert.equal((await pedir('GET', '/estatisticas', { token: login.dados.token })).status, 200);
  const ficha = await pedir('GET', '/auth/eu', { token: login.dados.token });
  assert.equal(ficha.dados.cargo, 'Chefe de armazém');
});

test('segurança: demasiadas palavras-passe erradas bloqueiam (429) só esse email', async () => {
  const email = `bloqueio${Date.now()}@electrosmart.pt`;
  let bloqueou = false;
  for (let i = 0; i < 15 && !bloqueou; i++) {
    const r = await pedir('POST', '/auth/login', { corpo: { email, password: 'errada123' } });
    if (r.status === 429) bloqueou = true;
    else assert.equal(r.status, 401);
  }
  assert.ok(bloqueou, 'devia devolver 429 depois de várias falhas');
  // outro email não é afetado
  const outro = await pedir('POST', '/auth/login', {
    corpo: { email: 'dorivaldo.domingos@electrosmart.pt', password: SENHA },
  });
  assert.equal(outro.status, 200);
});

test('segurança: cabeçalhos protegem as respostas e não revelam o Express', async () => {
  const r = await fetch(BASE + '/saude');
  assert.equal(r.headers.get('x-content-type-options'), 'nosniff');
  assert.equal(r.headers.get('x-frame-options'), 'DENY');
  assert.equal(r.headers.get('x-powered-by'), null);
});
