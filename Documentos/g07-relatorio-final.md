<div class="capa">

![](imagens/logo-iade.png){.logo}

# ES STOCK — GESTÃO DE INVENTÁRIO COM CÓDIGO QR

<p class="sub">Relatório Final (3.ª entrega)</p>
<p class="emp">ElectroSmart Solutions, S.A. (empresa fictícia)</p>

<p class="f"><b>Universidade:</b> Universidade Europeia</p>
<p class="f"><b>Faculdade:</b> IADE — Faculdade de Design, Tecnologia e Comunicação</p>
<p class="f"><b>Unidade Curricular:</b> Projeto Mobile</p>
<p class="f"><b>Curso:</b> Licenciatura em Engenharia Informática</p>
<p class="f"><b>Ano letivo:</b> 2026–2027 (3.º semestre)</p>
<p class="f"><b>Grupo:</b> 07</p>
<p class="f"><b>Localização:</b> Campus Empresarial — Algarve, Portugal</p>
<p class="f"><b>Ferramenta de implementação:</b> Flutter/Dart, Node.js e MySQL</p>
<p class="f"><b>Repositório GitHub:</b> <a href="https://github.com/DorivaldoDomingos/es-stock">https://github.com/DorivaldoDomingos/es-stock</a></p>
<p class="f"><b>Mockups no Figma:</b> <a href="https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0">https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0</a></p>

<hr>

<p class="f"><b>Membros do grupo:</b></p>
<p class="m">1 — Alcides Sequeira — N.º 20252127</p>
<p class="m">2 — Dorivaldo Domingos — N.º 20252018</p>
<p class="m">3 — Vladmir Benoliel — N.º 20251897</p>

<div class="dt"><p><b>Docente:</b></p><p>Fábio Guilherme</p><p style="margin-top:6mm">Dezembro de 2026</p></div>

</div>

# 1. Contribuição do grupo

Percentagem de contribuição de cada elemento em cada tarefa (cada linha soma 100%).

| Tarefa | Alcides | Dorivaldo | Vladmir |
|---|---:|---:|---:|
| App Flutter/Dart (ecrãs, navegação, QR Code) | 45% | 45% | 10% |
| API REST (Node.js) | 40% | 50% | 10% |
| Base de dados (modelo, create, populate, queries) | 10% | 30% | 60% |
| UX: mockups, personas e testes de usabilidade | 40% | 30% | 30% |
| Documentação, relatórios e GitHub | 30% | 40% | 30% |
| Vídeo, poster e apresentação | 34% | 33% | 33% |

*Valores propostos a partir da distribuição de trabalho (Vladmir: base de dados; Dorivaldo e Alcides: Flutter/Dart e API). O grupo confirma os números antes da submissão.*

# 2. A aplicação e o problema

Num armazém, o stock escrito numa folha raramente coincide com o que está nas prateleiras. Daí vêm três problemas: **stock incorreto**, **falta descoberta tarde** (já com a equipa no cliente) e **falta de rastreabilidade** (ninguém sabe quem levantou o quê).

O **ES Stock** resolve-os num único fluxo: o operador lê o QR Code do artigo com a câmara do telemóvel, indica a quantidade e o destino, e confirma. O stock atualiza-se, a app avisa quando um artigo chega ao mínimo e todos os movimentos ficam num histórico. O contexto é a **ElectroSmart Solutions**, empresa fictícia de segurança eletrónica, redes e automação. Todos os dados são fictícios.

# 3. Objetivos e motivação

**Objetivo geral:** controlar, de forma rápida e fiável, o stock do armazém através de QR Code, com servidor REST e base de dados relacional.

**Motivação:** resolver um problema real que usa a câmara do telemóvel e juntar num só projeto o que aprendemos nas seis unidades curriculares do semestre, com um âmbito realista para um grupo de iniciantes.

**Objetivos específicos:** registar entradas e saídas por QR Code · atualizar o stock automaticamente · alertar no stock mínimo · criar artigos com QR Code para etiqueta · histórico com filtros · autenticação com perfis · interface de uso com uma mão · arquitetura cliente-servidor com MVC · sugerir o stock mínimo a partir do consumo.

# 4. Público-alvo

| Perfil | Necessidade principal |
|---|---|
| **Operador de armazém** (principal) | Registar um movimento em segundos, com uma mão e sem escrever |
| **Gestor de armazém** | Ver alertas e histórico, gerir artigos, saber o que repor |
| **Técnico de instalação** (secundário) | Saber se há material antes de passar pelo armazém |

# 5. Pesquisa de mercado

Comparámos o ES Stock com soluções existentes (consulta a 4 de outubro de 2026; planos e limites mudam com frequência).

| Solução | O que oferece | Limitação neste caso |
|---|---|---|
| **Sortly** | Inventário com QR Code e app móvel | QR Code e leitura na app só em planos pagos |
| **Zoho Inventory** | Gestão de inventário, compras e vendas | Orientado a faturação; pesado para um armazém interno |
| **Snipe-IT** | Open source, API REST, ativos de TI | Instalação e manutenção pesadas |
| **Folha de cálculo** | Gratuita | Sem leitura de QR, erros manuais, sem histórico fiável |

**Diferenciação:** um único fluxo (ler, registar, confirmar), vocabulário do material da empresa, interface para uso com uma mão e funcionamento sem planos pagos.

# 6. Solução implementada

## 6.1 Descrição geral

Três partes: **app Flutter/Dart**, **API REST em Node.js/Express** e **base de dados MySQL**, com o padrão **MVC** na app e no servidor. A app só fala com a API (HTTP/JSON, autenticação por token JWT); a API valida os dados, aplica as regras e acede à base de dados.

![Arquitetura da solução](imagens/arquitetura.png){width=85%}

**Funcionalidades:** login e criação de conta · lista e pesquisa de artigos · leitura de QR Code e de códigos de barras · registo de entrada e de saída · alertas de stock baixo · histórico com filtros · criação e edição de artigos, com QR Code e impressão de etiqueta · estatísticas de consumo e sugestão de stock mínimo (Monte Carlo) · aviso de stock baixo com notificação local · ficha do funcionário (cargo, NIF, contactos) · criação de contas de funcionário pelo gestor.

**Regras de negócio:** uma saída não pode passar do stock nem ficar sem cliente; uma entrada exige fornecedor; o artigo nunca se apaga (fica inativo) e o seu código QR nunca muda, mesmo que seja editado; a criação de conta aberta dá sempre perfil de operador e só o gestor cria contas de gestor; o stock **não é guardado**, calcula-se (entradas menos saídas).

**Segurança:** palavras-passe com hash bcrypt, sessão com token JWT, bloqueio de 15 minutos depois de 10 palavras-passe erradas, limite de contas novas por hora, cabeçalhos de segurança e acesso por HTTPS através de um túnel (a API continua a correr no computador do grupo). **RGPD:** todos os dados são fictícios; a base guarda só o necessário (nome, email, NIF e contactos de exemplo) e nunca palavras-passe em texto simples.

## 6.2 Enquadramento nas unidades curriculares

| Unidade curricular | Contributo |
|---|---|
| **Programação de Dispositivos Móveis** | App Flutter/Dart em MVC com 18 ecrãs; API Node.js; integração |
| **Bases de Dados** | Modelo de 10 tabelas no estilo das aulas; create, populate e queries; vistas |
| **Redes e Comunicação de Dados** | Arquitetura cliente-servidor, HTTP app–API, servidor na rede local |
| **Interfaces e Usabilidade** | Personas, mockups no Figma, heurísticas de Nielsen, testes de usabilidade |
| **Matemática Discreta** | Média, desvio padrão e simulação de Monte Carlo para sugerir o stock mínimo |
| **Projeto Mobile** | Metodologia ágil, GitHub, planeamento, relatórios |

## 6.3 Requisitos técnicos finais

Flutter 3 (Dart 3) com `http`, `mobile_scanner`, `qr_flutter`, `pdf`, `printing` e `flutter_local_notifications` · Node.js com Express, `mysql2`, `bcryptjs` e `jsonwebtoken` · MySQL 5.7 ou superior · telemóvel Android com câmara · computador na mesma rede Wi-Fi como servidor da demonstração · VS Code e MySQL Workbench.

## 6.4 Casos de utilização

| # | Caso de utilização | Ator |
|---|---|---|
| 1 | Entrar e criar conta | Operador, gestor |
| 2 | Consultar e pesquisar artigos | Todos |
| 3 | Ler o QR Code e ver a ficha do artigo | Operador, gestor |
| 4 | Registar uma saída para um cliente | Operador, gestor |
| 5 | Registar uma entrada de um fornecedor | Operador, gestor |
| 6 | Cadastrar um material novo (código lido ou gerado) e imprimir a etiqueta | Gestor |
| 7 | Consultar alertas e histórico com filtros | Operador, gestor |
| 8 | Ver estatísticas e a sugestão de stock mínimo | Gestor |
| 9 | Ver a minha ficha de funcionário | Todos |
| 10 | Editar um artigo (nome, categoria, localização, unidade, stock mínimo) | Gestor |
| 11 | Criar a conta de um funcionário, com perfil de operador ou de gestor | Gestor |
| 12 | Receber o aviso de stock baixo | Operador, gestor |

Os guiões detalhados e os fluxos dos ecrãs estão no relatório intermédio (Anexos A e C).

## 6.5 Diagrama de classes

![](imagens/diagrama_classes.png){width=80%}

## 6.6 Modelo de dados (ER) e dicionário de dados

![](imagens/modelo_er.png){width=90%}

A base tem **10 tabelas**: `perfil`, `utilizador`, `funcionario`, `cliente`, `fornecedor`, `categoria`, `localizacao`, `artigo`, `entrada` e `saida`. **Todo cliente é utilizador, mas nem todo utilizador é cliente** (a ligação é opcional; um utilizador pode ser funcionário, cliente, fornecedor ou só um contacto). Entrada e saída são tabelas separadas, por isso o tipo de movimento não é uma coluna. O stock calcula-se na vista `v_stock_atual`.

Seguimos o estilo dos scripts das aulas: prefixo curto por tabela (`art_`, `ent_`, `uti_`, …), comentário `#` em cada coluna e chaves estrangeiras no fim com `alter table`. Não usamos procedimentos nem restrições CHECK: as regras de escrita estão na API, numa transação.

**Dicionário de dados completo:** [`g07-bd-report.pdf`](g07-bd-report.pdf), capítulo 3.

## 6.7 Guia de dados

Os dados de exemplo (`populate.sql`) simulam o uso real e cobrem todos os casos: fornecedor sem entradas, cliente sem saídas, funcionário e artigo inativos, artigos sem stock, no mínimo e sem movimentos, e um utilizador que é só contacto. **Guia de dados e pesquisas:** [`g07-bd-report.pdf`](g07-bd-report.pdf), capítulos 4 e 5.

## 6.8 Documentação REST e manual do utilizador

| Documento | O que contém | Ligação |
|---|---|---|
| Documentação REST | Todos os endpoints da API, com exemplos de pedidos e respostas | [documentacao-rest.md](https://github.com/DorivaldoDomingos/es-stock/blob/main/docs/documentacao-rest.md) |
| Manual do utilizador | Passo a passo da app, com imagens dos ecrãs | [g07-manual-utilizador.pdf](https://github.com/DorivaldoDomingos/es-stock/blob/main/Documentos/g07-manual-utilizador.pdf) |

# 7. Planeamento e calendarização

![Gráfico de Gantt](imagens/gantt.png){width=95%}

| Entrega | Data | Conteúdo | Estado |
|---|---|---|---|
| 1.ª | 02/10/2026 | Proposta inicial, mockups, planeamento | Entregue |
| 2.ª | 06/11/2026 | Versão alfa (app, API, base de dados), relatório intermédio | Entregue |
| 3.ª | 11/12/2026 | App completa, relatório final, manual, poster, vídeo | Esta entrega |

# 8. Autoavaliação

**O que cumprimos da proposta inicial.** Todos os objetivos específicos: registo de entradas e saídas por QR Code, stock calculado, alertas, histórico com filtros, perfis de operador e gestor, arquitetura cliente-servidor em MVC e sugestão de stock mínimo com Monte Carlo. A API tem **19 testes automáticos** que passam.

**O que mudámos ou acrescentámos.**

- **Base de dados redesenhada duas vezes** por indicação do docente de Bases de Dados: de 6 para 10 tabelas, com fornecedores e clientes como entidades externas, entradas e saídas separadas e stock calculado; depois alinhada com o estilo das aulas (prefixos, comentários, chaves no fim) e sem procedimentos.
- **Acrescentámos** criação de conta, ficha do funcionário, cadastro de qualquer material a partir do código lido (QR ou código de barras) e impressão de etiqueta em PDF.
- **Acrescentámos no fim** a edição de artigos, a criação de contas de funcionário pelo gestor, o aviso de stock baixo (notificação local do Android e faixa dentro da app), o bloqueio de tentativas de login e o acesso por HTTPS com túnel.
- **Retirámos** o ajuste manual de stock: o stock só muda com entradas e saídas, o que mantém o histórico coerente.

**O que não foi feito e porquê.**

| Ponto | Razão |
|---|---|
| Gestão de categorias e localizações pela app | Tempo; hoje o gestor cria e edita artigos, mas as categorias e as localizações são geridas na base de dados |
| Testes de usabilidade com resultados formais | O plano e o guião existem; os resultados ainda não estão tratados neste relatório |
| Alojamento permanente do servidor | A API e o MySQL correm no computador do grupo; o HTTPS é feito com um túnel, que só existe enquanto o computador e o túnel estiverem ligados |
| Notificações com a app fechada (push) | Exigem um serviço externo (por exemplo o Firebase); a notificação é local e funciona com a app aberta ou em segundo plano |
| Ajuste de stock com motivo | Retirado de propósito; o stock só muda com entradas e saídas |

**Limitações conhecidas.** O registo de contas é aberto (qualquer pessoa cria uma conta de operador, com limite de 30 por hora e por IP); a API liga-se à base de dados como `root` (aceitável numa demonstração, não em produção); o CHECK de quantidade positiva é validado só na API.

**Lições aprendidas.** Definir primeiro o modelo de dados e as regras evita retrabalho; separar a app, a API e a base de dados permitiu mudar a base de dados sem alterar a app; testar cedo no telemóvel real expõe problemas de rede e permissões que o computador não mostra.

**Trabalho futuro.** Notificações push com a app fechada, gestão de categorias e localizações pela app, ajustes de stock com motivo, recuperação de palavra-passe, utilizador próprio da API na base de dados e alojamento permanente do servidor.

# 9. Bibliografia

- Flutter. *Flutter documentation*. <https://docs.flutter.dev>
- Dart. *Dart documentation*. <https://dart.dev/guides>
- Node.js. *Node.js documentation*. <https://nodejs.org/docs>
- Express. *Express guide*. <https://expressjs.com>
- Oracle. *MySQL 5.7 Reference Manual*. <https://dev.mysql.com/doc/refman/5.7/en/>
- Nielsen, J. (1994). *10 Usability Heuristics for User Interface Design*. Nielsen Norman Group.
- Sortly, Zoho Inventory, Snipe-IT: páginas oficiais de produto e preços (consultadas a 4 de outubro de 2026).
- Materiais das aulas de Bases de Dados (Miguel Boavida) e do briefing do Projeto Mobile 2026–2027 (Fábio Guilherme).
