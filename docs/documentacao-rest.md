# Documentação da API REST · ES Stock

Primeira versão, no formato sugerido em [Documenting your API](https://bocoup.com/blog/documenting-your-api).

- **URL base (desenvolvimento):** `http://localhost:3000`
- **Formato:** JSON (UTF-8), cabeçalho `Content-Type: application/json`
- **Autenticação:** token JWT no cabeçalho `Authorization: Bearer <token>`. Só `/saude`, `/auth/login` e `/auth/registar` são públicos.
- **Perfis:** `operador` consulta e regista movimentos; `gestor` faz o mesmo e ainda cria e edita artigos e vê as estatísticas.
- **Erros:** resposta `{ "erro": "mensagem" }` com o código HTTP adequado (400, 401, 403, 404, 409, 500).

Os exemplos usam os dados de `database/populate.sql`.

---

## Autenticação

### POST /auth/login
Autentica o utilizador e devolve o token.

* **Parâmetros de URL:** nenhum
* **Corpo (JSON):** `email` (texto, obrigatório), `password` (texto, obrigatório)
* **Resposta de sucesso:** `200`
  ```json
  { "token": "eyJhbGciOi...", "utilizador": { "id": 1, "nome": "Dorivaldo Domingos", "perfil": "gestor" } }
  ```
* **Respostas de erro:** `400` (campos em falta), `401` (credenciais inválidas)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/auth/login -H "Content-Type: application/json" \
       -d '{"email":"dorivaldo.domingos@electrosmart.pt","password":"EsStock2026!"}'
  ```

### POST /auth/registar
Cria uma conta nova. A conta fica sempre com o perfil `operador`; o gestor é criado pelo grupo na base de dados. Devolve o token, por isso a sessão fica iniciada.

* **Corpo (JSON):** `nome` (mínimo 2 caracteres), `email` (válido e único), `password` (mínimo 8 caracteres)
* **Resposta de sucesso:** `201`
  ```json
  { "token": "eyJhbGciOi...", "utilizador": { "id": 8, "nome": "Maria Santos", "perfil": "operador" } }
  ```
* **Respostas de erro:** `400` (dados inválidos), `409` (já existe uma conta com esse email)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/auth/registar -H "Content-Type: application/json" \
       -d '{"nome":"Maria Santos","email":"maria.santos@electrosmart.pt","password":"palavra123"}'
  ```

### POST /utilizadores
Cria a conta de um funcionário com o perfil e o cargo à escolha. **Só o gestor.**

* **Corpo (JSON):** `nome`, `email`, `password` (mínimo 8 caracteres), `perfil` (`operador` por omissão, ou `gestor`); opcionais `cargo`, `nif`, `telefone`, `morada`
* **Resposta de sucesso:** `201` `{ "id": 9, "nome": "...", "email": "...", "perfil": "gestor", "cargo": "Chefe de armazém" }`
* **Respostas de erro:** `400` (dados ou perfil inválidos), `401`, `403`, `409` (email já existe)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/utilizadores -H "Authorization: Bearer $TOKEN" \
       -H "Content-Type: application/json" \
       -d '{"nome":"Rui Alves","email":"rui.alves@electrosmart.pt","password":"palavra123","perfil":"gestor","cargo":"Chefe de armazém"}'
  ```

### GET /utilizadores
Lista os utilizadores ativos (usado no filtro do histórico).

* **Resposta de sucesso:** `200` `[ { "id": 1, "nome": "Dorivaldo Domingos", "perfil": "gestor" }, ... ]`
* **Respostas de erro:** `401`

---

## Artigos

### GET /artigos
Lista os artigos ativos, por ordem de nome.

* **Parâmetros de URL (opcionais):** `q` (texto no nome ou no código), `categoria` (nome da categoria)
* **Resposta de sucesso:** `200`
  ```json
  [ { "id": 15, "codigo": "ES-RED-0009", "nome": "Switch PoE 8 portas", "categoria": "Redes",
      "localizacao": "Armazém A · Prat. 2", "fornecedor": "NetPro", "unidade": "un",
      "stock": 7, "stockMinimo": 3, "estado": "ok", "ativo": true } ]
  ```
  `estado` é `ok`, `baixo` (stock ≤ mínimo) ou `sem_stock` (stock = 0).
* **Respostas de erro:** `401`
* **Exemplo:** `curl "http://localhost:3000/artigos?categoria=Redes&q=switch" -H "Authorization: Bearer $TOKEN"`

### GET /artigos/codigo/:codigo
Devolve o artigo a partir do código lido no QR Code.

* **Parâmetros de URL:** `codigo` (por exemplo `ES-CAB-0107`)
* **Resposta de sucesso:** `200`, um artigo como no exemplo acima
* **Respostas de erro:** `401`, `404` (`Nenhum artigo com esse código`)

### GET /artigos/:id
Devolve um artigo pelo identificador.

* **Parâmetros de URL:** `id` (inteiro)
* **Resposta de sucesso:** `200`
* **Respostas de erro:** `400` (id inválido), `401`, `404`

### GET /artigos/proximo-codigo
Devolve o próximo código livre de uma categoria.

* **Parâmetros de URL:** `categoriaId` (inteiro, obrigatório)
* **Resposta de sucesso:** `200` `{ "codigo": "ES-AUT-0011" }`
* **Respostas de erro:** `400`, `401`, `404` (categoria inexistente)

### POST /artigos
Cria um artigo com stock 0 e gera o código QR. **Só o gestor.**

* **Corpo (JSON):** `nome` (obrigatório), `categoriaId` (obrigatório), `localizacaoId` (obrigatório), `unidade` (por omissão `un`), `stockMinimo` (inteiro ≥ 0), `codigo` (opcional: código de um QR ou código de barras lido no material, 3 a 100 caracteres; sem ele o servidor gera `ES-XXX-0000`)
* **Resposta de sucesso:** `201`, o artigo criado, por exemplo com `"codigo": "ES-AUT-0011"`
* **Respostas de erro:** `400` (dados ou código inválidos), `401`, `403` (não é gestor), `404` (categoria inexistente), `409` (já existe um artigo com esse código)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/artigos -H "Authorization: Bearer $TOKEN" \
       -H "Content-Type: application/json" \
       -d '{"nome":"Sensor de movimento PIR","categoriaId":6,"localizacaoId":5,"stockMinimo":4}'
  ```

### PUT /artigos/:id
Edita o artigo. **Só o gestor.** O código (QR) nunca muda: se vier no corpo, é ignorado.

* **Corpo (JSON), todos opcionais:** `nome` (1 a 120 caracteres), `unidade` (1 a 10), `stockMinimo` (inteiro ≥ 0), `categoriaId`, `localizacaoId`
* **Resposta de sucesso:** `200`, o artigo atualizado
* **Respostas de erro:** `400` (nome vazio, unidade ou stock mínimo inválidos), `401`, `403`, `404` (artigo, categoria ou localização inexistente)

### DELETE /artigos/:id
Desativa o artigo (não apaga, para manter o histórico). **Só o gestor.**

* **Resposta de sucesso:** `204` sem corpo
* **Respostas de erro:** `400`, `401`, `403`, `404`

### GET /categorias e GET /localizacoes
Listas usadas nos formulários.

* **Resposta de sucesso:** `200`
  `[ { "id": 3, "nome": "Cabos", "prefixo": "CAB" } ]` e `[ { "id": 1, "zona": "Armazém A", "prateleira": "Prat. 1", "nome": "Armazém A · Prat. 1" } ]`

---

## Movimentos

### POST /movimentos
Regista uma entrada ou uma saída. A operação corre numa transação (feita pela API): bloqueia o artigo, confirma o cliente ou fornecedor e o stock disponível, e grava a entrada ou a saída. O stock não é guardado: calcula-se a partir das entradas e das saídas.

* **Corpo (JSON):** `codigo` (obrigatório), `tipo` (`entrada` ou `saida`), `quantidade` (inteiro > 0), `clienteId` (obrigatório na saída), `fornecedorId` (obrigatório na entrada); os ids vêm de `GET /clientes` e `GET /fornecedores`
* **Resposta de sucesso:** `201`
  ```json
  { "movimentoId": 77, "stockAntes": 7, "stockDepois": 2, "stockMinimo": 3, "emAlerta": true }
  ```
* **Respostas de erro:** `400` (`Escolha o cliente`, `Escolha o fornecedor`, `Stock insuficiente`, tipo ou quantidade inválidos; `ajuste` já não existe), `401`, `404` (artigo inexistente)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/movimentos -H "Authorization: Bearer $TOKEN" \
       -H "Content-Type: application/json" \
       -d '{"codigo":"ES-RED-0009","tipo":"saida","quantidade":5,"clienteId":9}'
  ```

### GET /auth/eu
Ficha de quem fez login (usada no ecrã «O meu perfil», ao tocar nas iniciais).

* **Resposta de sucesso:** `200` `{ "id": 1, "nome": "Dorivaldo Domingos", "nif": "213243547", "email": "…", "telefone": null, "morada": "…", "cargo": "Responsável de armazém", "perfil": "gestor", "ativo": 1, "criado_em": "…" }`
* **Respostas de erro:** `401` (sem token ou token inválido)

### GET /clientes e GET /fornecedores
Listas para escolher o destino da saída e a origem da entrada.

* **Resposta de sucesso:** `200` `[ { "id": 9, "nome": "Hotel Sol Algarve" } ]`
* **Respostas de erro:** `401`

### GET /movimentos
Histórico, do mais recente para o mais antigo.

* **Parâmetros de URL (opcionais):** `tipo`, `dias` (1 = só hoje, 7, 30...), `utilizador` (nome), `artigo` (texto no nome ou código), `codigo` (código exato), `limite` (máximo 500, por omissão 200)
* **Resposta de sucesso:** `200`
  ```json
  [ { "id": 77, "codigo": "ES-RED-0009", "artigo": "Switch PoE 8 portas", "tipo": "saida",
      "quantidade": 5, "stockDepois": 2, "utilizador": "Dorivaldo Domingos",
      "dataHora": "2026-11-07 15:55:16", "destinoOrigem": "Hotel Sol Algarve" } ]
  ```
* **Respostas de erro:** `400` (filtro inválido), `401`

### GET /movimentos/resumo
Números do ecrã Início.

* **Resposta de sucesso:** `200` `{ "movimentosHoje": 3, "saidasUltimos7Dias": 45 }`

---

## Alertas e estatísticas

### GET /alertas
Artigos com stock igual ou abaixo do mínimo, do mais crítico para o menos crítico.

* **Resposta de sucesso:** `200`, lista de artigos (formato de `GET /artigos`)

### GET /estatisticas
Consumo semanal e stock mínimo sugerido. **Só o gestor.** Inclui só artigos com pelo menos 4 semanas de saídas.

* **Resposta de sucesso:** `200`
  ```json
  [ { "codigo": "ES-CAB-0107", "nome": "Cabo HDMI 2 m", "minimoAtual": 10,
      "mediaSemanal": 8.2, "desvioPadrao": 3.28, "semanas": 10, "sugerido": 14 } ]
  ```
  `sugerido` vem de uma simulação de Monte Carlo: 5000 semanas de consumo simuladas com distribuição normal (média e desvio do histórico); o valor devolvido cobre 95% das semanas.
* **Respostas de erro:** `401`, `403`

### GET /saude
Verifica se o servidor está a correr. Público. Resposta `200` `{ "estado": "ok" }`.

---

## Limites e segurança

* **Login:** 10 palavras-passe erradas em 15 minutos para o mesmo email e IP bloqueiam esse par (`429`, cabeçalho `Retry-After`). Um login certo repõe o contador. Valores configuráveis em `.env` (`LOGIN_MAX_FALHAS`, `LOGIN_JANELA_MIN`).
* **Criar conta (`POST /auth/registar`):** 30 contas por hora e por IP (`429`), configurável com `REGISTO_MAX_HORA`.
* **Cabeçalhos:** `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`; `Strict-Transport-Security` quando o pedido chega por HTTPS.
* **Corpo dos pedidos:** máximo 100 kb. **CORS:** aberto por omissão; `CORS_ORIGENS` restringe-o.
* **HTTPS:** através de um túnel, ver [`https-tunel.md`](https-tunel.md).
