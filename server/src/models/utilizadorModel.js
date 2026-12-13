const db = require('../config/db');

// Quem entra na app é um funcionário (tabela funcionario).
const UtilizadorModel = {
  async porEmail(email) {
    const [linhas] = await db.query(
      `SELECT f.fun_id AS id, u.uti_nome AS nome, u.uti_email AS email,
              f.fun_password AS password_hash, p.per_nome AS perfil, u.uti_ativo AS ativo
       FROM utilizador u
       JOIN funcionario f ON f.fun_uti_id = u.uti_id
       JOIN perfil p      ON p.per_id = f.fun_per_id
       WHERE u.uti_email = ?`,
      [email]
    );
    return linhas[0] || null;
  },

  // ficha completa do funcionário (vista v_funcionario)
  async ficha(id) {
    const [linhas] = await db.query('SELECT * FROM v_funcionario WHERE id = ?', [id]);
    return linhas[0] || null;
  },

  // cria uma conta nova: primeiro o utilizador, depois o funcionário (por omissão operador)
  async criar({
    nome, email, passwordHash, nif = null, telefone = null, morada = null,
    perfil = 'operador', cargo = 'Operador de armazém',
  }) {
    const ligacao = await db.getConnection();
    try {
      await ligacao.beginTransaction();
      const [u] = await ligacao.query(
        'INSERT INTO utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada) VALUES (?, ?, ?, ?, ?)',
        [nome, nif, email, telefone, morada]
      );
      const [f] = await ligacao.query(
        `INSERT INTO funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id)
         VALUES (?, ?, ?, (SELECT per_id FROM perfil WHERE per_nome = ?))`,
        [cargo, passwordHash, u.insertId, perfil]
      );
      await ligacao.commit();
      return f.insertId;
    } catch (e) {
      await ligacao.rollback();
      throw e;
    } finally {
      ligacao.release();
    }
  },

  async listar() {
    const [linhas] = await db.query(
      `SELECT f.fun_id AS id, u.uti_nome AS nome, p.per_nome AS perfil
       FROM funcionario f
       JOIN utilizador u ON u.uti_id = f.fun_uti_id
       JOIN perfil p     ON p.per_id = f.fun_per_id
       WHERE u.uti_ativo = 1 ORDER BY u.uti_nome`
    );
    return linhas;
  },
};

module.exports = UtilizadorModel;
