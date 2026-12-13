const db = require('../config/db');
const { ErroHttp } = require('../utils/erros');

function paraJson(l) {
  return {
    id: l.id,
    codigo: l.codigo_qr,
    artigo: l.artigo,
    tipo: l.tipo,
    quantidade: l.quantidade,
    stockDepois: Number(l.stock_depois),
    utilizador: l.utilizador,
    dataHora: l.data_hora, // "AAAA-MM-DD HH:MM:SS"
    destinoOrigem: l.destino_origem,
  };
}

const MovimentoModel = {
  async listar({ tipo, dias, utilizador, artigo, codigo, limite } = {}) {
    const filtros = ['1 = 1'];
    const valores = [];
    if (tipo) {
      filtros.push('tipo = ?');
      valores.push(tipo);
    }
    if (dias) {
      filtros.push('data_hora >= DATE_SUB(CURDATE(), INTERVAL ? DAY)');
      valores.push(Number(dias) - 1); // "1 dia" = só hoje
    }
    if (utilizador) {
      filtros.push('utilizador = ?');
      valores.push(utilizador);
    }
    if (artigo) {
      filtros.push('(artigo LIKE ? OR codigo_qr LIKE ?)');
      valores.push(`%${artigo}%`, `%${artigo}%`);
    }
    if (codigo) {
      filtros.push('codigo_qr = ?');
      valores.push(codigo);
    }
    valores.push(Math.min(Number(limite || 200), 500));
    const [linhas] = await db.query(
      `SELECT * FROM v_movimento WHERE ${filtros.join(' AND ')}
       ORDER BY data_hora DESC, ordem DESC, id DESC LIMIT ?`,
      valores
    );
    if (linhas.length === 0) return [];

    // O stock depois de cada movimento calcula-se aqui, e não na base de dados:
    // percorre-se o histórico de cada artigo do mais antigo para o mais recente
    // e vai-se somando as entradas e subtraindo as saídas.
    const ids = [...new Set(linhas.map((l) => l.artigo_id))];
    const [historico] = await db.query(
      `SELECT id, tipo, quantidade, artigo_id FROM v_movimento
       WHERE artigo_id IN (?) ORDER BY data_hora, ordem, id`,
      [ids]
    );
    const stockPorArtigo = new Map();
    const stockDepois = new Map(); // chave "tipo-id" -> stock depois desse movimento
    for (const m of historico) {
      const atual = (stockPorArtigo.get(m.artigo_id) || 0)
        + (m.tipo === 'entrada' ? m.quantidade : -m.quantidade);
      stockPorArtigo.set(m.artigo_id, atual);
      stockDepois.set(`${m.tipo}-${m.id}`, atual);
    }
    return linhas.map((l) => paraJson({ ...l, stock_depois: stockDepois.get(`${l.tipo}-${l.id}`) }));
  },

  // Regista uma saída (para um cliente) ou uma entrada (de um fornecedor) numa transação:
  // confirma que as pessoas existem, que há stock (nas saídas) e só depois faz o INSERT.
  async registar({ artigoId, tipo, quantidade, parteId, utilizadorId }) {
    const ligacao = await db.getConnection();
    try {
      await ligacao.beginTransaction();
      // bloqueia a linha do artigo: dois pedidos em simultâneo não gastam o mesmo stock
      const [art] = await ligacao.query(
        'SELECT art_stock_minimo AS minimo FROM artigo WHERE art_id = ? AND art_ativo = 1 FOR UPDATE',
        [artigoId]
      );
      if (!art[0]) throw new ErroHttp(400, 'Artigo inexistente');

      const tabelaParte = tipo === 'saida' ? 'cliente' : 'fornecedor';
      const colunaParte = tipo === 'saida' ? 'cli_id' : 'forn_id';
      const [parte] = await ligacao.query(`SELECT ${colunaParte} FROM ${tabelaParte} WHERE ${colunaParte} = ?`, [parteId]);
      if (!parte[0]) {
        throw new ErroHttp(400, tipo === 'saida' ? 'A saída precisa de um cliente válido' : 'A entrada precisa de um fornecedor válido');
      }

      const [stock] = await ligacao.query('SELECT stock_atual FROM v_stock_atual WHERE art_id = ?', [artigoId]);
      const stockAntes = Number(stock[0].stock_atual);
      if (tipo === 'saida' && quantidade > stockAntes) {
        throw new ErroHttp(400, `Stock insuficiente: existem ${stockAntes} unidades`);
      }

      let resultado;
      if (tipo === 'saida') {
        [resultado] = await ligacao.query(
          'INSERT INTO saida (sai_quantidade, sai_art_id, sai_cli_id, sai_fun_id) VALUES (?, ?, ?, ?)',
          [quantidade, artigoId, parteId, utilizadorId]
        );
      } else {
        [resultado] = await ligacao.query(
          'INSERT INTO entrada (ent_quantidade, ent_art_id, ent_forn_id, ent_fun_id) VALUES (?, ?, ?, ?)',
          [quantidade, artigoId, parteId, utilizadorId]
        );
      }
      await ligacao.commit();
      return {
        movimentoId: resultado.insertId,
        stockDepois: tipo === 'saida' ? stockAntes - quantidade : stockAntes + quantidade,
        stockMinimo: Number(art[0].minimo),
      };
    } catch (e) {
      await ligacao.rollback();
      throw e;
    } finally {
      ligacao.release();
    }
  },

  async resumo() {
    const [linhas] = await db.query(
      `SELECT
         (SELECT COUNT(*) FROM entrada WHERE DATE(ent_data) = CURDATE())
         + (SELECT COUNT(*) FROM saida WHERE DATE(sai_data) = CURDATE()) AS hoje,
         (SELECT COALESCE(SUM(sai_quantidade), 0) FROM saida
           WHERE sai_data >= DATE_SUB(CURDATE(), INTERVAL 6 DAY)) AS saidas7`
    );
    return { movimentosHoje: Number(linhas[0].hoje), saidasUltimos7Dias: Number(linhas[0].saidas7) };
  },
};

module.exports = MovimentoModel;
