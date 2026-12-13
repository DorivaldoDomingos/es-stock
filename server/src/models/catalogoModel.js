const db = require('../config/db');

// listas usadas nos formulários: categorias, localizações, clientes e fornecedores
const CatalogoModel = {
  async categorias() {
    const [linhas] = await db.query(
      'SELECT cat_id AS id, cat_nome AS nome, cat_prefixo AS prefixo FROM categoria ORDER BY cat_nome'
    );
    return linhas;
  },

  async localizacoes() {
    const [linhas] = await db.query(
      `SELECT loc_id AS id, loc_zona AS zona, loc_prateleira AS prateleira,
              CONCAT(loc_zona, ' · ', loc_prateleira) AS nome
       FROM localizacao ORDER BY loc_zona, loc_prateleira`
    );
    return linhas;
  },

  async existeCategoria(id) {
    const [linhas] = await db.query('SELECT 1 FROM categoria WHERE cat_id = ?', [id]);
    return linhas.length > 0;
  },

  async existeLocalizacao(id) {
    const [linhas] = await db.query('SELECT 1 FROM localizacao WHERE loc_id = ?', [id]);
    return linhas.length > 0;
  },

  async clientes() {
    const [linhas] = await db.query(
      `SELECT c.cli_id AS id, u.uti_nome AS nome, u.uti_morada AS morada
       FROM cliente c JOIN utilizador u ON u.uti_id = c.cli_uti_id
       WHERE u.uti_ativo = 1 ORDER BY u.uti_nome`
    );
    return linhas;
  },

  async fornecedores() {
    const [linhas] = await db.query(
      `SELECT f.forn_id AS id, u.uti_nome AS nome, u.uti_morada AS morada
       FROM fornecedor f JOIN utilizador u ON u.uti_id = f.forn_uti_id
       WHERE u.uti_ativo = 1 ORDER BY u.uti_nome`
    );
    return linhas;
  },
};

module.exports = CatalogoModel;
