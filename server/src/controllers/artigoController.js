const ArtigoModel = require('../models/artigoModel');
const CatalogoModel = require('../models/catalogoModel');
const { ErroHttp } = require('../utils/erros');

function validarId(valor) {
  const id = Number(valor);
  if (!Number.isInteger(id) || id <= 0) throw new ErroHttp(400, 'Identificador inválido');
  return id;
}

const ArtigoController = {
  async listar(req, res) {
    res.json(await ArtigoModel.listar({ q: req.query.q, categoria: req.query.categoria }));
  },

  async obter(req, res) {
    const artigo = await ArtigoModel.porId(validarId(req.params.id));
    if (!artigo) throw new ErroHttp(404, 'Artigo não encontrado');
    res.json(artigo);
  },

  // o QR Code contém o código do artigo, por exemplo ES-CAB-0107
  async obterPorCodigo(req, res) {
    const artigo = await ArtigoModel.porCodigo(req.params.codigo);
    if (!artigo || !artigo.ativo) throw new ErroHttp(404, 'Nenhum artigo com esse código');
    res.json(artigo);
  },

  async proximoCodigo(req, res) {
    const codigo = await ArtigoModel.proximoCodigo(validarId(req.query.categoriaId));
    if (!codigo) throw new ErroHttp(404, 'Categoria não encontrada');
    res.json({ codigo });
  },

  async criar(req, res) {
    const { nome, categoriaId, localizacaoId, unidade, stockMinimo, codigo } = req.body || {};
    if (!nome || !String(nome).trim()) throw new ErroHttp(400, 'O nome é obrigatório');
    if (!categoriaId || !localizacaoId) throw new ErroHttp(400, 'Escolha a categoria e a localização');
    const minimo = Number(stockMinimo ?? 0);
    if (!Number.isInteger(minimo) || minimo < 0) throw new ErroHttp(400, 'Stock mínimo inválido');

    // código lido pela câmara (QR ou código de barras de qualquer material); opcional
    let codigoLido = null;
    if (codigo !== undefined && codigo !== null && String(codigo).trim() !== '') {
      codigoLido = String(codigo).trim();
      if (codigoLido.length < 3 || codigoLido.length > 100 || /[\u0000-\u001f]/.test(codigoLido)) {
        throw new ErroHttp(400, 'Código inválido (3 a 100 caracteres)');
      }
      if (await ArtigoModel.porCodigo(codigoLido)) {
        throw new ErroHttp(409, 'Já existe um artigo com esse código');
      }
    }

    const id = await ArtigoModel.criar({
      nome: String(nome).trim(), categoriaId, localizacaoId, unidade, stockMinimo: minimo,
      codigo: codigoLido,
    });
    if (!id) throw new ErroHttp(404, 'Categoria não encontrada');
    res.status(201).json(await ArtigoModel.porId(id));
  },

  async atualizar(req, res) {
    const id = validarId(req.params.id);
    const corpo = req.body || {};
    const campos = {};

    if (corpo.nome !== undefined) {
      const nome = String(corpo.nome).trim();
      if (!nome) throw new ErroHttp(400, 'O nome é obrigatório');
      if (nome.length > 120) throw new ErroHttp(400, 'O nome é demasiado longo');
      campos.nome = nome;
    }
    if (corpo.unidade !== undefined) {
      const unidade = String(corpo.unidade).trim();
      if (!unidade || unidade.length > 10) throw new ErroHttp(400, 'Unidade inválida (1 a 10 caracteres)');
      campos.unidade = unidade;
    }
    if (corpo.stockMinimo !== undefined) {
      const minimo = Number(corpo.stockMinimo);
      if (!Number.isInteger(minimo) || minimo < 0) throw new ErroHttp(400, 'Stock mínimo inválido');
      campos.stockMinimo = minimo;
    }
    if (corpo.categoriaId !== undefined) {
      const categoriaId = validarId(corpo.categoriaId);
      if (!(await CatalogoModel.existeCategoria(categoriaId))) throw new ErroHttp(404, 'Categoria não encontrada');
      campos.categoriaId = categoriaId;
    }
    if (corpo.localizacaoId !== undefined) {
      const localizacaoId = validarId(corpo.localizacaoId);
      if (!(await CatalogoModel.existeLocalizacao(localizacaoId))) throw new ErroHttp(404, 'Localização não encontrada');
      campos.localizacaoId = localizacaoId;
    }

    if (!(await ArtigoModel.porId(id))) throw new ErroHttp(404, 'Artigo não encontrado');
    // o código (QR) nunca muda: está impresso nas etiquetas
    await ArtigoModel.atualizar(id, campos);
    res.json(await ArtigoModel.porId(id));
  },

  async desativar(req, res) {
    const id = validarId(req.params.id);
    const alterados = await ArtigoModel.desativar(id);
    if (!alterados) throw new ErroHttp(404, 'Artigo não encontrado');
    res.status(204).end();
  },

  async categorias(req, res) {
    res.json(await CatalogoModel.categorias());
  },

  async localizacoes(req, res) {
    res.json(await CatalogoModel.localizacoes());
  },

  async clientes(req, res) {
    res.json(await CatalogoModel.clientes());
  },

  async fornecedores(req, res) {
    res.json(await CatalogoModel.fornecedores());
  },

  async alertas(req, res) {
    res.json(await ArtigoModel.alertas());
  },
};

module.exports = ArtigoController;
