const express = require('express');
const cors = require('cors');
const rotas = require('./routes');
const { cabecalhos } = require('./middleware/seguranca');
const { naoEncontrado, tratarErros } = require('./middleware/erros');

const app = express();
app.disable('x-powered-by');
// confia no X-Forwarded-For só quando vem de um túnel que corre neste computador
app.set('trust proxy', 'loopback');
app.use(cabecalhos);

// CORS_ORIGENS="https://exemplo.pt,https://outro.pt" restringe quem pode chamar a API a partir de um browser.
// Sem esta variável fica aberto (desenvolvimento). A app Android não usa CORS.
const origens = (process.env.CORS_ORIGENS || '')
  .split(',')
  .map((o) => o.trim())
  .filter(Boolean);
app.use(cors(origens.length ? { origin: origens } : undefined));

app.use(express.json({ limit: '100kb' }));
app.use('/', rotas);
app.use(naoEncontrado);
app.use(tratarErros);

module.exports = app;
