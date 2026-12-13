<div class="capa">

<img src="imagens/logo-iade.png" class="logo" alt="IADE — Faculdade de Design, Tecnologia e Comunicação · Universidade Europeia">

<p class="c-titulo">ES STOCK — GESTÃO DE INVENTÁRIO COM CÓDIGO QR</p>
<p class="c-sub">ElectroSmart Solutions, S.A.</p>

</div>

<div class="capa-dados">

**Universidade:** Universidade Europeia

**Faculdade:** IADE — Faculdade de Design, Tecnologia e Comunicação

**Unidade Curricular:** Projeto Mobile

**Curso:** Licenciatura em Engenharia Informática

**Ano letivo:** 2026–2027

**Localização:** Campus Empresarial — Algarve, Portugal

**Ferramenta de implementação:** VS Code

**Membros do grupo (Grupo 07)**

1. Alcides Sequeira — N.º 20252127
2. Dorivaldo Domingos — N.º 20252018
3. Vladmir Benoliel — N.º 20251897

**Docente:** Fábio Guilherme

</div>

<div class="nova-pagina"></div>

## Índice

- [1. Resumo e palavras-chave](#1-resumo-e-palavras-chave)
- [2. Enquadramento](#2-enquadramento)
- [3. Problemática e descrição da aplicação](#3-problemática-e-descrição-da-aplicação)
- [4. Objetivos e motivação](#4-objetivos-e-motivação)
- [5. Público-alvo](#5-público-alvo)
- [6. Pesquisa de mercado](#6-pesquisa-de-mercado)
- [7. Guiões de teste (definição final)](#7-guiões-de-teste-definição-final)
- [8. Descrição da solução](#8-descrição-da-solução)
    - [8.1 Descrição genérica](#81-descrição-genérica)
    - [8.2 Enquadramento nas Unidades Curriculares](#82-enquadramento-nas-unidades-curriculares)
    - [8.3 Requisitos técnicos](#83-requisitos-técnicos)
    - [8.4 Arquitetura da solução](#84-arquitetura-da-solução)
    - [8.5 Tecnologias](#85-tecnologias)
    - [8.6 Documentação REST (primeira versão)](#86-documentação-rest-primeira-versão)
    - [8.7 Mockups e interfaces](#87-mockups-e-interfaces)
    - [8.8 Diagrama de classes (esboço)](#88-diagrama-de-classes-esboço)
    - [8.9 Modelo entidade-relação e dicionário de dados](#89-modelo-entidade-relação-e-dicionário-de-dados)
    - [8.10 Guia de dados (base de dados exemplo)](#810-guia-de-dados-base-de-dados-exemplo)
    - [8.11 Estado da implementação e testes](#811-estado-da-implementação-e-testes)
- [9. Planeamento e calendarização](#9-planeamento-e-calendarização)
- [10. Conclusão](#10-conclusão)
- [11. Bibliografia](#11-bibliografia)
- [Anexo A — Mockups dos 14 ecrãs](#anexo-a--mockups-dos-14-ecrãs)
- [Anexo B — Modelo de domínio](#anexo-b--modelo-de-domínio)
- [Anexo C — WBS e fluxo dos ecrãs](#anexo-c--wbs-e-fluxo-dos-ecrãs)
- [Anexo D — Documentação REST (primeira versão)](#anexo-d--documentação-rest-primeira-versão)
- [Anexo E — Dicionário de dados](#anexo-e--dicionário-de-dados)
- [Anexo F — Pequeno glossário](#anexo-f--pequeno-glossário)

**Lista de figuras e tabelas**

Figuras: Figura 1 (arquitetura em três camadas); Figura 2 (guião 1 — ecrãs 01 (login), 02 (início), 03 (ler QR), 04 (ficha), 05 (saída) e 06 (saída registada)); Figura 3 (guião 2 — ecrãs 07 (artigos), 08 (novo artigo), 09 (QR gerado), 10 (entrada) e 11 (entrada registada)); Figura 4 (diagrama de classes conceptual (esboço)); Figura 5 (modelo entidade-relação com chaves primárias, estrangeiras e únicas); Figura 6 (gráfico de Gantt do projeto (outubro a dezembro de 2026)); Figura 7 (guião 3 — ecrãs 12 (alertas), 13 (histórico) e 14 (filtros)); Figura 8 (modelo de domínio (preliminar)); Figura 9 (decomposição do trabalho (WBS)); Figura 10 (fluxo dos ecrãs por guião).

Tabelas: Tabela 1 (objetivos específicos, medidas de sucesso e estado); Tabela 2 (perfis de utilizador); Tabela 3 (soluções semelhantes e limitações face ao nosso contexto); Tabela 4 (dimensões de comparação e resposta do ES Stock); Tabela 5 (contribuição de cada unidade curricular e estado); Tabela 6 (requisitos funcionais (RF), prioridade e estado); Tabela 7 (requisitos não funcionais (RNF) e estado); Tabela 8 (organização do código em MVC); Tabela 9 (tecnologias utilizadas); Tabela 10 (endpoints da API REST); Tabela 11 (tabelas da base de dados); Tabela 12 (dados de exemplo (populate.sql)); Tabela 13 (project Charter (resumo)); Tabela 14 (entregas e estado); Tabela 15 (distribuição de tarefas); Tabela 16 (riscos, pontos em aberto e ações); Tabela 17 (lista de ecrãs e guiões correspondentes).

<div class="nova-pagina"></div>

## 1. Resumo e palavras-chave

O **ES Stock** nasceu de uma situação que qualquer pessoa que já tenha trabalhado num armazém reconhece: o stock que está escrito numa folha raramente coincide com o que está nas prateleiras. Imaginámos esse problema na **ElectroSmart Solutions**, uma empresa fictícia de segurança eletrónica, redes e automação de edifícios, e construímos uma **aplicação móvel** que o resolve de forma simples. Cada artigo (câmaras, routers, sensores, cabos) tem uma etiqueta com um **QR Code**. O operador aponta a câmara do telemóvel, diz quantas unidades entram ou saem e confirma. O stock atualiza-se logo, a aplicação avisa quando um artigo chega ao mínimo e tudo fica registado num histórico com filtros, onde se vê quem levantou o quê, quando e para onde.

Este relatório intermédio atualiza a proposta inicial entregue a 2 de outubro. Nessa altura tínhamos o desenho: mockups, guiões e planeamento. Agora temos uma **versão alfa que funciona de ponta a ponta**: uma app em **Flutter/Dart** que fala com um servidor **REST em Node.js**, que guarda tudo numa base de dados **MySQL**, com o código organizado segundo o padrão **MVC**. Já é possível criar uma conta, entrar, pesquisar artigos, ler um código, registar entradas e saídas, ver alertas, consultar o histórico com filtros e ver estatísticas de consumo com uma sugestão de stock mínimo.

Para ser claro desde o início sobre o que ainda falta: a leitura do QR Code com a câmara está implementada mas **ainda não foi testada num telemóvel real**, e os **testes de usabilidade com pessoas ainda não aconteceram**. Ambos estão previstos para a 3.ª entrega. Todos os dados usados no projeto são fictícios, em cumprimento do RGPD.

**Palavras-chave:** inventário · armazém · QR Code · Flutter · Dart · API REST · MySQL · Node.js · MVC · gestão de stock · aplicação móvel.

## 2. Enquadramento

O projeto realiza-se no âmbito do **Projeto Mobile** da Licenciatura em Engenharia Informática (IADE, Universidade Europeia, 3.º semestre de 2026–2027) e articula-se com as restantes unidades curriculares do semestre: **Programação de Dispositivos Móveis, Bases de Dados, Redes e Comunicação de Dados, Interfaces e Usabilidade e Matemática Discreta**. A contribuição concreta de cada uma, e o ponto em que estamos, está na secção 8.2.

A ElectroSmart Solutions serve de contexto comum a vários trabalhos do semestre. Instala sistemas de segurança eletrónica, redes informáticas e automação de edifícios, e por isso o seu armazém guarda material muito variado: câmaras IP, access points, sensores, centrais de alarme, baterias, fechaduras eletrónicas e muitos metros de cabo. Esse material é levantado quase todos os dias por equipas que vão instalar ou fazer manutenção em clientes.

O controlo desse material tem de ser **rápido**, porque quem o faz está muitas vezes no terreno e com uma mão ocupada. Escolhemos um sistema de QR Code porque usa a **câmara do telemóvel**, que é o requisito técnico móvel do briefing, e porque mantém o âmbito realista para um grupo que está a aprender Flutter: há um fluxo central claro (ler, registar, confirmar) e margem para extras se houver tempo.

## 3. Problemática e descrição da aplicação

Quem já passou por um armazém sabe como o controlo costuma ser feito: uma folha de papel à entrada, uma folha de cálculo no computador do responsável, ou apenas a memória de quem lá trabalha. Daí resultam três problemas, que são o ponto de partida do projeto:

1. **Stock incorreto:** o stock registado não coincide com o stock real. Alguém leva dois cabos e esquece-se de escrever; passado um mês ninguém sabe quantos há.
2. **Falta descoberta tarde:** só se sabe que falta material quando ele é preciso para uma instalação, com a equipa já no cliente, o que atrasa o trabalho e custa dinheiro.
3. **Falta de rastreabilidade:** se um artigo desaparece, não é fácil saber quem o levantou, quando e para que obra.

**Solução proposta.** No ES Stock, o operador lê o QR Code da etiqueta com a câmara, indica a quantidade e confirma. O stock atualiza-se de imediato, a app alerta quando um artigo fica no mínimo definido e todos os movimentos ficam guardados num histórico consultável.

**Pergunta de partida:** *como pode uma aplicação móvel simples, baseada em QR Code, tornar o controlo do stock de um armazém mais rápido, fiável e rastreável?*

> **Âmbito da demonstração.** Todos os dados da aplicação são fictícios: utilizadores, emails, artigos, fornecedores e clientes. Não são tratados dados pessoais reais.

## 4. Objetivos e motivação

**Motivação.** Resolver um problema real e fácil de compreender, que usa a câmara do telemóvel; **juntar num só projeto tudo o que aprendemos** em Flutter/Dart, API REST, bases de dados, redes, usabilidade e métodos numéricos; e escolher um **âmbito realista** para um grupo de iniciantes, com margem para funcionalidades extra.

**Objetivo geral.** Desenvolver uma aplicação móvel que permita controlar, de forma rápida e fiável, o stock do armazém da ElectroSmart Solutions através da leitura de QR Code, com servidor REST e base de dados relacional.

Para cada objetivo específico definimos desde o início uma forma de saber se o cumprimos. Na última coluna está o ponto em que estamos nesta 2.ª entrega.

<p class="cap" align="center"><b>Tabela 1.</b> <i>Objetivos específicos, medidas de sucesso e estado.</i></p>

| # | Objetivo específico | Medida de sucesso | Estado |
|---|---|---|---|
| 1 | Registar entradas e saídas lendo o QR Code com a câmara | Movimento completo em menos de 30 segundos | Implementado; cronometragem por fazer no telemóvel |
| 2 | Atualizar o stock automaticamente após cada movimento | Stock coerente com o histórico de movimentos | Cumprido e verificado na base de dados |
| 3 | Definir stock mínimo por artigo e alertar quando é atingido | Lista de alertas visível na app | Cumprido |
| 4 | Criar e gerir artigos, com QR Code único para a etiqueta | Um QR Code por artigo, pronto a imprimir | Criar e consultar cumpridos; edição completa na 3.ª entrega |
| 5 | Disponibilizar histórico com pesquisa e filtros | Filtros por artigo, data, tipo e utilizador | Cumprido |
| 6 | Garantir autenticação com perfis de operador e de gestor | Palavras-passe guardadas em hash | Cumprido, com criação de conta |
| 7 | Desenhar uma interface clara, com ação principal ao alcance de uma mão | Testes de usabilidade com utilizadores | Interface feita; testes por fazer |
| 8 | Implementar arquitetura cliente-servidor com API REST e MVC | Demonstração num telemóvel real (3.ª entrega) | Cumprido no computador; telemóvel por testar |
| 9 | Aplicar um método de Matemática Discreta aos dados | Sugestão de stock mínimo a partir do consumo | Cumprido (Monte Carlo e estatística descritiva) |

## 5. Público-alvo

Pensámos em três tipos de utilizador, que escrevemos como **personas**, ou seja, pessoas fictícias que nos ajudam a decidir o que a app deve fazer e como. Baseiam-se no contexto da empresa e **ainda não foram validadas com entrevistas**. Essa validação será feita com a unidade curricular de Interfaces e Usabilidade.

<p class="cap" align="center"><b>Tabela 2.</b> <i>Perfis de utilizador.</i></p>

| Perfil | Descrição | Necessidades |
|---|---|---|
| **Operador de armazém** (principal) | Recebe e entrega material, muitas vezes com uma mão ocupada | Registo rápido, ecrãs simples, botões grandes |
| **Gestor de armazém** | Responsável pelo stock e pelas compras | Visão geral, alertas, histórico, gestão de artigos e estatísticas |
| **Técnico de instalação** (secundário) | Levanta material para as instalações | Saber se há material disponível |

**Ricardo, operador de armazém, 34 anos.** Trabalha no armazém há seis anos e levanta material para as equipas de instalação. Usa o telemóvel de pé, muitas vezes com uma mão ocupada, e tem pouca paciência para formulários. Quer **registar uma saída em segundos, sem escrever**. O que mais o irrita são as folhas de cálculo desatualizadas e descobrir à última hora que falta um cabo.

**Sofia, gestora de armazém, 41 anos.** É responsável pelo stock e pelas compras. Trabalha ao computador e consulta o telemóvel entre reuniões. Quer saber **o que repor antes de faltar** e poder explicar à direção para onde foi o material. O que a incomoda é não saber quem levantou o quê nem para que instalação.

**Tomás, técnico de instalação, 28 anos.** Passa os dias em clientes e só precisa de saber se o material existe antes de passar pelo armazém. Precisa de uma **pesquisa rápida** por nome ou por código.

Os restantes colaboradores da empresa não são utilizadores da app nesta versão.

## 6. Pesquisa de mercado

Antes de decidir fazer a nossa própria aplicação, quisemos ver o que já existe. Consultámos as páginas oficiais de preços e de produto das soluções abaixo a **4 de outubro de 2026** e comparámo-las com o método que muitos armazéns pequenos ainda usam, a folha de cálculo. Os planos e limites mudam com frequência, por isso vamos reconfirmá-los antes da entrega final.

<p class="cap" align="center"><b>Tabela 3.</b> <i>Soluções semelhantes e limitações face ao nosso contexto.</i></p>

| Solução | O que oferece | Limitação para este caso |
|---|---|---|
| **Sortly** | Plano gratuito com 100 itens e 1 utilizador; QR Code e leitura na app apenas em planos pagos | Serviço comercial; o QR Code, central para nós, não está no plano gratuito |
| **Zoho Inventory** | Plano gratuito (50 encomendas por mês, 1 utilizador); códigos de barras a partir do plano Premium | Orientado a compras e vendas; complexo para um armazém interno |
| **Snipe-IT** | Open source; ativos de TI e consumíveis; API REST; alojamento próprio ou na nuvem paga | Foco em ativos de TI; instalação e manutenção pesadas |
| **Folhas de cálculo** | Gratuitas e fáceis de começar | Sem leitura de QR, erros manuais, histórico pouco fiável |

Para organizar a comparação definimos seis perguntas, que são as que mais nos interessam quando olhamos para a nossa app, e respondemos a cada uma com o que o ES Stock já faz.

<p class="cap" align="center"><b>Tabela 4.</b> <i>Dimensões de comparação e resposta do ES Stock.</i></p>

| Dimensão | Pergunta | O que o ES Stock faz |
|---|---|---|
| Ecrã principal | Que informação aparece logo, sem navegar? | Resumo, ações rápidas e artigos em alerta |
| Alertas | Como se mostra a gravidade e o estado? | Artigos no mínimo ou sem stock, do mais crítico para o menos crítico |
| Histórico | Que filtros existem? | Por tipo, período, utilizador e artigo |
| Leitura de código | Como se encontra um artigo? | QR Code com a câmara; código manual como alternativa |
| Integração | Que API existe? | API REST própria, documentada |
| Uso em movimento | Que decisões se tomam depressa num telemóvel? | Registo de um movimento em poucos toques, com botões grandes |

**Diferenciação.** O ES Stock concentra-se num único fluxo, **ler o QR e registar o movimento**, e deixa tudo o resto fora. Usa o vocabulário do material de segurança eletrónica e de redes, tem uma interface pensada para uso com uma mão e funciona com dados totalmente fictícios, sem depender de planos pagos.

## 7. Guiões de teste (definição final)

Os guiões descrevem o percurso do utilizador na aplicação e referem os ecrãs correspondentes (secção 8.7 e Anexo A). Os três primeiros vêm da proposta inicial e foram ajustados ao que está implementado. O **quarto é novo**, porque entretanto acrescentámos a criação de conta. Cada guião termina com um critério de sucesso que vamos validar com utilizadores.

### Guião 1 — Caso core: registar a saída de material

**Ator:** operador · **Ecrãs:** 01 a 06 · **Pré-condição:** sessão iniciada; artigo com stock.

1. O operador toca em «Ler QR Code» no ecrã inicial e aponta a câmara para a etiqueta de uma câmara IP.
2. A app mostra a ficha: Câmara IP Dome 4MP, ES-CAM-0042, stock 6, mínimo 5.
3. Toca em «Registar saída», indica a quantidade (2) e o destino («Instalação Cliente X») e confirma.
4. A app mostra o sucesso e o novo stock (4). Como 4 é menor que 5, aparece o aviso de stock baixo e fica registado um alerta.

**Resultado esperado:** movimento guardado, stock atualizado e alerta gerado. **Critério de sucesso:** completar o percurso sem ajuda, em menos de 30 segundos, e explicar o que aconteceu ao stock.

### Guião 2 — Criar um novo artigo e registar a entrada

**Ator:** gestor · **Ecrãs:** 07 a 11.

1. O gestor abre «Artigos» e toca em «Novo artigo».
2. Preenche o nome (Sensor de movimento PIR), a categoria, a localização e o stock mínimo; a app propõe o código seguinte (ES-SEN-0024).
3. Toca em «Guardar e gerar QR»; a app mostra o QR Code para imprimir a etiqueta.
4. Regista a entrada de 10 unidades e vê a confirmação.

**Resultado esperado:** artigo criado com QR Code único e stock inicial registado.

### Guião 3 — Consultar alertas, histórico e estatísticas

**Ator:** gestor · **Ecrãs:** 02, 12, 13 e 14.

1. O gestor vê no ecrã inicial o número de artigos com stock baixo e abre a lista de alertas.
2. Abre o histórico e filtra por tipo (saídas), período (7 dias) e utilizador.
3. Verifica quem fez cada movimento e quando.
4. Abre as estatísticas, vê o consumo médio semanal de um artigo e a sugestão de stock mínimo, e aplica-a.

**Resultado esperado:** o gestor identifica o que repor e consegue justificar o consumo.

### Guião 4 — Criar conta e entrar *(novo)*

**Ator:** novo utilizador · **Ecrã:** login e registo.

1. No ecrã de login, toca em «Criar conta».
2. Indica o nome, o email e uma palavra-passe com pelo menos 8 caracteres.
3. A sessão fica iniciada e o utilizador entra com o perfil de operador.
4. Numa utilização seguinte, entra com o email e a palavra-passe.

**Resultado esperado:** conta criada com a palavra-passe guardada em hash; um email já usado é recusado com uma mensagem compreensível.

## 8. Descrição da solução

### 8.1 Descrição genérica

O sistema tem três partes: a **app móvel** (Flutter), o **servidor REST** (Node.js) e a **base de dados** (MySQL). A app nunca acede diretamente à base de dados: comunica com o servidor por pedidos HTTP em JSON. O servidor valida os dados, aplica as regras de negócio e guarda a informação.

Há algumas regras que a aplicação nunca deixa quebrar. Ficaram **na base de dados e não apenas no ecrã**, para que valham sempre, mesmo que alguém use a API diretamente:

- Uma saída nunca pode ser maior do que o stock existente, nem ficar sem destino.
- Depois de cada movimento, se o stock ficar igual ou abaixo do mínimo, abre-se um alerta; se voltar a ficar acima, o alerta fecha-se.
- Um artigo nunca se apaga: fica desativado, para que o histórico continue a fazer sentido.
- As contas novas ficam sempre com o perfil de operador; o gestor é criado pelo grupo na base de dados.

**O que acontece quando se regista uma saída.** O operador lê o QR Code e a app pede a ficha à API (`GET /artigos/codigo/ES-CAM-0042`), juntando o token da sessão. A API confirma o token, consulta a base de dados e devolve a ficha. O operador indica a quantidade e o destino e a app envia `POST /movimentos`. A API chama o procedimento `sp_registar_movimento`, que, **dentro de uma transação**, bloqueia a linha do artigo, confirma que há stock, grava o movimento com o stock resultante e abre ou fecha o alerta. Sem esse bloqueio, dois operadores a retirarem o mesmo artigo ao mesmo tempo poderiam deixar o stock negativo.

**Onde corre o servidor.** No cenário real da empresa, a API ficaria num servidor da rede interna e os telemóveis ligar-se-iam pelo Wi-Fi. Na nossa demonstração, o **computador do grupo faz de servidor** (API e MySQL) e o telemóvel liga-se pela mesma rede Wi-Fi, à porta 3000. Escolhemos esta solução porque não sabemos se a rede da universidade permite aceder a servidores externos e assim temos o controlo de tudo. Se a rede da universidade isolar os dispositivos uns dos outros, o plano B é usar o **ponto de acesso do telemóvel**.

### 8.2 Enquadramento nas Unidades Curriculares

O projeto serve seis unidades curriculares ao mesmo tempo e cada uma avalia a parte que lhe diz respeito. Por isso mantivemos duas decisões que não negociámos: **MVC** na estrutura do código e **MySQL** como base de dados.

<p class="cap" align="center"><b>Tabela 5.</b> <i>Contribuição de cada unidade curricular e estado.</i></p>

| Unidade curricular (docente) | Contribuição no ES Stock | Estado |
|---|---|---|
| **Programação de Dispositivos Móveis** (João Monge) | App Flutter/Dart em MVC com 15 vistas ligadas à API; servidor Node.js REST; integração com a base de dados; Git e documentação | Teste em telemóvel real e notificação local por fazer |
| **Bases de Dados** (Miguel Boavida) | Modelo ER em MySQL; create.sql, populate.sql e queries.sql; vistas e procedimento armazenado; base de dados fictícia coerente | Afinar pesquisas e documentação |
| **Redes e Comunicação de Dados** (Nathan Campos e Pedro Rosa) | Arquitetura cliente-servidor; comunicação HTTP app–API; servidor na rede local, com um script que abre a porta 3000 na firewall | Validar a demonstração na rede da universidade |
| **Interfaces e Usabilidade** (Paula Neves) | Personas; mockups de 14 ecrãs no Figma; guia de estilo; heurísticas de Nielsen no desenho | Testes de usabilidade e avaliação heurística |
| **Matemática Discreta** (André Torcato e Ricardo Sousa) | Média e desvio padrão do consumo semanal; simulação de Monte Carlo para sugerir o stock mínimo | Rever a interpretação dos resultados com os docentes |
| **Projeto Mobile** (Fábio Guilherme) | Metodologia ágil, GitHub e GitHub Projects, planeamento e apresentações | Relatório final, poster e vídeo |

**Como funciona a sugestão de stock mínimo.** Quando se define o stock mínimo de um artigo, escolhe-se normalmente um número «a olho». Quisemos que a app ajudasse a escolhê-lo com base no que realmente se consome. O servidor junta as saídas de cada artigo por semana e calcula a **média** e o **desvio padrão**. Depois faz uma **simulação de Monte Carlo**: gera 5000 semanas de consumo com essas características, numa distribuição normal, e devolve o valor que cobre 95% delas. Em palavras simples: *«com este stock mínimo, em 95 de cada 100 semanas não ficaríamos sem material»*. O gestor vê a sugestão no ecrã de estatísticas e decide se a aplica. A ideia foi aprovada pelos docentes de Matemática Discreta. É um apoio à decisão e não uma garantia, porque os dados do projeto são sintéticos.

### 8.3 Requisitos técnicos

<p class="cap" align="center"><b>Tabela 6.</b> <i>Requisitos funcionais (RF), prioridade e estado.</i></p>

| ID | Requisito | Prioridade | Estado |
|---|---|---|---|
| RF01 | Autenticação com perfis (operador e gestor) | Alta | Feito (login, criação de conta, perfis) |
| RF02 | Criar, consultar, editar e desativar artigos | Alta | Edição completa na 3.ª entrega |
| RF03 | Gerar um QR Code único por artigo | Alta | Feito |
| RF04 | Ler QR Code com a câmara e abrir a ficha do artigo | Alta | Implementado; por testar num telemóvel |
| RF05 | Registar movimentos de entrada, saída e ajuste | Alta | Feito (ajuste previsto na base de dados) |
| RF06 | Atualizar o stock automaticamente | Alta | Feito |
| RF07 | Definir stock mínimo e gerar alertas | Alta | Feito |
| RF08 | Histórico com pesquisa e filtros | Média | Feito |
| RF09 | Gerir categorias e localizações | Média | Consulta feita; gestão na 3.ª entrega |
| RF10 | Estatísticas de consumo | Baixa | Feito, com sugestão de stock mínimo |
| RF11 | Notificação local de stock baixo | Baixa (extra) | 3.ª entrega |

<p class="cap" align="center"><b>Tabela 7.</b> <i>Requisitos não funcionais (RNF) e estado.</i></p>

| ID | Requisito | Estado |
|---|---|---|
| RNF01 | Android (e, se possível, iOS), testado num telemóvel real | Corre no Chrome; Android por testar |
| RNF02 | Registo de movimento em menos de 30 segundos | A medir no telemóvel |
| RNF03 | Palavras-passe com hash (bcrypt) e comunicação autenticada com token | Feito |
| RNF04 | Dados totalmente fictícios, em cumprimento do RGPD | Feito |
| RNF05 | Código em módulos segundo o padrão MVC (front-end e back-end) | Feito |
| RNF06 | Interface clara, botões grandes e erros compreensíveis | Feito; a validar com utilizadores |
| RNF07 | API documentada no formato indicado no briefing | Primeira versão feita (Anexo D) |

### 8.4 Arquitetura da solução

O sistema divide-se em três camadas que falam entre si por ordem, sem saltar etapas. Isto protege os dados e permite mudar uma das partes sem mexer nas outras.

![Arquitetura em três camadas](imagens/arquitetura.png)

<p class="cap" align="center"><b>Figura 1.</b> <i>Arquitetura em três camadas.</i></p>

**MVC.** O briefing pede MVC no servidor e na app, e é isso que fizemos. Nos dois lados a ideia é a mesma: os **modelos** sabem de onde vêm os dados, os **controladores** decidem o que fazer com eles e as **vistas** só mostram.

<p class="cap" align="center"><b>Tabela 8.</b> <i>Organização do código em MVC.</i></p>

| Camada | Servidor (Node.js + Express) | App (Flutter/Dart) |
|---|---|---|
| **Model** | `src/models/`: acesso à base de dados | `lib/models/`: Artigo, Movimento e Estatistica |
| **Controller** | `src/controllers/`: regras e respostas HTTP | `lib/controllers/`: estado dos dados e chamadas à API |
| **View / rotas** | `src/routes/`: endereços da API | `lib/views/`: ecrãs e componentes |
| **Serviços** | `src/middleware/`: token, perfis e erros | `lib/services/api_service.dart`: pedidos HTTP |

### 8.5 Tecnologias

<p class="cap" align="center"><b>Tabela 9.</b> <i>Tecnologias utilizadas.</i></p>

| Área | Tecnologia |
|---|---|
| App móvel | Flutter e Dart, com o editor VS Code |
| QR Code | Pacotes `mobile_scanner` (leitura) e `qr_flutter` (geração) |
| Servidor | Node.js com Express |
| Base de dados | MySQL (MySQL Workbench) |
| Autenticação | JWT e bcrypt |
| Mockups | Figma |
| Gestão do projeto | Git, GitHub e GitHub Projects |
| Testes da API | Testes automáticos em Node.js (`npm test`) e REST Client do VS Code |

### 8.6 Documentação REST (primeira versão)

A API tem **18 endereços**, descritos no Anexo D no formato sugerido em *Documenting your API* (parâmetros, corpo, resposta de sucesso, respostas de erro e exemplo). Resumo:

<p class="cap" align="center"><b>Tabela 10.</b> <i>Endpoints da API REST.</i></p>

| Método | Rota | Perfil | Descrição |
|---|---|---|---|
| GET | `/saude` | público | Estado do servidor |
| POST | `/auth/login` | público | Autenticar utilizador |
| POST | `/auth/registar` | público | Criar conta (perfil operador) |
| GET | `/utilizadores`, `/categorias`, `/localizacoes` | autenticado | Listas de apoio |
| GET | `/artigos` | autenticado | Listar artigos (com filtros) |
| GET | `/artigos/codigo/:codigo` | autenticado | Obter artigo pelo código do QR |
| GET | `/artigos/:id` | autenticado | Obter artigo pelo identificador |
| GET | `/artigos/proximo-codigo` | autenticado | Próximo código livre de uma categoria |
| POST, PUT, DELETE | `/artigos`, `/artigos/:id` | gestor | Criar, editar e desativar artigo |
| POST | `/movimentos` | autenticado | Registar entrada, saída ou ajuste |
| GET | `/movimentos`, `/movimentos/resumo` | autenticado | Histórico com filtros e totais |
| GET | `/alertas` | autenticado | Listar alertas de stock baixo |
| GET | `/estatisticas` | gestor | Média, desvio padrão e sugestão de stock mínimo |

### 8.7 Mockups e interfaces

Os mockups foram desenhados no Figma: **14 ecrãs** de 390 × 844 px, protótipo navegável, guia de estilo (cores, tipografia, espaçamentos e componentes) e três secções, uma por guião. A identidade visual usa azul-marinho como cor principal e verde-lima para a ação principal, com a tipografia Inter. Os botões têm 52 px de altura e a ação principal está sempre em baixo, para uso com uma mão. Todos os dados são fictícios.

![Guião 1: ecrãs 01 a 06](imagens/fig_guiao1.png)

<p class="cap" align="center"><b>Figura 2.</b> <i>Guião 1 — ecrãs 01 (login), 02 (início), 03 (ler QR), 04 (ficha), 05 (saída) e 06 (saída registada).</i></p>

![Guião 2: ecrãs 07 a 11](imagens/fig_guiao2.png)

<p class="cap" align="center"><b>Figura 3.</b> <i>Guião 2 — ecrãs 07 (artigos), 08 (novo artigo), 09 (QR gerado), 10 (entrada) e 11 (entrada registada).</i></p>

Aplicam-se as heurísticas de Nielsen: **visibilidade do estado do sistema** («Stock: 6 → 4» antes de confirmar), **prevenção de erros** (aviso de stock abaixo do mínimo), **reconhecimento em vez de memorização** (ficha do artigo após a leitura do QR) e **consistência** (mesmos componentes em todos os ecrãs). O guião 3 e a lista completa dos ecrãs estão no Anexo A. Os mockups mostram o desenho; a app já implementada segue-os, e os ecrãs de criar conta e de estatísticas foram acrescentados depois.

### 8.8 Diagrama de classes (esboço)

O diagrama de classes é conceptual: mostra as entidades e as relações entre elas, sem entrar nos pormenores de implementação. **Lê-se assim:** uma categoria classifica muitos artigos, um artigo sofre muitos movimentos e gera muitos alertas, e um utilizador regista muitos movimentos.

![Diagrama de classes conceptual](imagens/diagrama_classes.png)

<p class="cap" align="center"><b>Figura 4.</b> <i>Diagrama de classes conceptual (esboço).</i></p>

### 8.9 Modelo entidade-relação e dicionário de dados

O modelo ER é a tradução do diagrama de classes para a base de dados, com as chaves primárias (PK), estrangeiras (FK) e únicas (UK). A base de dados tem **6 tabelas, 3 vistas e 1 procedimento armazenado**. A descrição de cada coluna está no dicionário de dados (Anexo E) e a explicação das decisões no documento BD Report.

![Modelo entidade-relação](imagens/modelo_er.png)

<p class="cap" align="center"><b>Figura 5.</b> <i>Modelo entidade-relação com chaves primárias, estrangeiras e únicas.</i></p>

<p class="cap" align="center"><b>Tabela 11.</b> <i>Tabelas da base de dados.</i></p>

| Tabela | Conteúdo | Chaves |
|---|---|---|
| `utilizador` | Pessoas que usam a app e o respetivo perfil | PK `id`; UK `email` |
| `categoria` | Famílias de artigos e prefixo do código | PK `id`; UK `nome`, `prefixo` |
| `localizacao` | Zona e prateleira do armazém | PK `id` |
| `artigo` | Artigos com código QR, stock atual e mínimo | PK `id`; UK `codigo_qr`; FK categoria e localização |
| `movimento` | Entradas, saídas e ajustes, com o stock resultante | PK `id`; FK artigo e utilizador |
| `alerta` | Alertas de stock baixo, abertos ou resolvidos | PK `id`; FK artigo e movimento |

### 8.10 Guia de dados (base de dados exemplo)

A base de dados exemplo simula cerca de **dez semanas** de trabalho no armazém, para que a app tenha com que trabalhar e para podermos testar todas as situações. As datas dos movimentos são relativas ao dia em que se carregam os dados, o que garante que os filtros «últimos 7 dias» e «últimos 30 dias» têm sempre resultados.

<p class="cap" align="center"><b>Tabela 12.</b> <i>Dados de exemplo (populate.sql).</i></p>

| Tabela | Registos | O que contém |
|---|---|---|
| `utilizador` | 7 | 1 gestor (Dorivaldo Domingos) e 6 operadores; emails `nome.apelido@electrosmart.example` |
| `categoria` | 6 | Alarmes, Automação, Cabos, Câmaras, Redes e Sensores |
| `localizacao` | 7 | Armazéns A, B e C, com duas ou três prateleiras |
| `artigo` | 23 | De 3 a 5 artigos por categoria, com códigos como ES-CAM-0042 |
| `movimento` | 76 | 73 saídas (246 unidades) e 3 entradas (33 unidades) |
| `alerta` | 4 | ES-CAB-0107 (sem stock), ES-AUT-0010, ES-RED-0013 e ES-ALM-0003 |

Os dados simulam artigos sem stock e abaixo do mínimo (para testar alertas), saídas para seis destinos e entradas de dois fornecedores, movimentos de seis utilizadores e um consumo semanal que varia de artigo para artigo (para dar sentido à média, ao desvio padrão e à simulação de Monte Carlo). Todos os utilizadores têm a mesma palavra-passe de teste, guardada em hash.

**Coerência.** O stock registado depois de cada movimento é calculado a partir do stock atual do artigo, desfazendo os movimentos mais recentes. Assim, **o último movimento de cada artigo coincide sempre com o seu stock atual e nenhum stock fica negativo**. O ficheiro `queries.sql` tem 14 pesquisas sobre estes dados, descritas no BD Report.

### 8.11 Estado da implementação e testes

- **API:** 11 testes automáticos, que se correm com `npm test`. Verificam o login e os pedidos sem token, os perfis, a pesquisa de artigos, a leitura pelo código QR, os alertas, a criação de artigos por perfil, as saídas com validação de stock e de destino, o histórico com filtros, as estatísticas e a criação de conta. Passam todos.
- **Base de dados:** os scripts correm sem erros e verificámos que o stock atual de cada artigo coincide com o stock registado no último movimento dele.
- **Aplicação:** testada no Chrome, com login e navegação a funcionar contra o servidor local.
- **Por fazer:** testes no telemóvel Android (câmara e rede) e testes de usabilidade com pessoas.

## 9. Planeamento e calendarização

<p class="cap" align="center"><b>Tabela 13.</b> <i>Project Charter (resumo).</i></p>

| Campo | Descrição |
|---|---|
| **Objetivo** | App móvel para controlar o inventário do armazém da ElectroSmart Solutions com QR Code |
| **Âmbito incluído** | Login e criação de conta, gestão de artigos, QR Code, movimentos, alertas, histórico e estatísticas |
| **Fora do âmbito** | Compras a fornecedores, faturação, integração com ERP |
| **Entregas** | 1.ª: 02/10/2026 · 2.ª: 06/11/2026 · 3.ª: 11/12/2026 |
| **Riscos** | Inexperiência em Flutter; atrasos na integração app–API; falta de tempo para extras |
| **Mitigação** | Entregar primeiro um MVP; ciclos curtos; revisões semanais |

<p class="cap" align="center"><b>Tabela 14.</b> <i>Entregas e estado.</i></p>

| Entrega | Data | O que inclui | Estado |
|---|---|---|---|
| 1.ª | 02/10/2026 | Proposta inicial, mockups e planeamento | Entregue |
| 2.ª | 06/11/2026 | Versão alfa com servidor, base de dados e app; relatório intermédio; BD Report; ficheiros SQL | Este relatório; defesa a 10/11/2026 |
| 3.ª | 11/12/2026 | App completa num telemóvel real; relatório final; manual do utilizador; poster; vídeo de 3 minutos; apresentação de 10 minutos | Em planeamento |

![Gráfico de Gantt](imagens/gantt.png)

<p class="cap" align="center"><b>Figura 6.</b> <i>Gráfico de Gantt do projeto (outubro a dezembro de 2026).</i></p>

<p class="cap" align="center"><b>Tabela 15.</b> <i>Distribuição de tarefas.</i></p>

| Área | Responsável principal | Apoio |
|---|---|---|
| Base de dados (SQL e modelo ER) | Dorivaldo Domingos | Alcides Sequeira |
| Servidor REST (Node.js) | Vladmir Benoliel | Dorivaldo Domingos |
| App Flutter: ecrãs e navegação | Alcides Sequeira | Vladmir Benoliel |
| App Flutter: QR Code e integração com a API | Vladmir Benoliel | Alcides Sequeira |
| Mockups, usabilidade e testes | Alcides Sequeira | Dorivaldo Domingos |
| Documentação, GitHub e apresentações | Dorivaldo Domingos | Vladmir Benoliel |

Todos os elementos participam em todas as áreas, com um **responsável principal por tarefa**. A WBS está no Anexo C.

**Para a 3.ª entrega:** testar a app num telemóvel Android; notificação local de stock baixo; edição completa de artigos e gestão de categorias e localizações; impressão de etiquetas; testes de usabilidade com pessoas; manual do utilizador, poster e vídeo.

### Riscos e pontos em aberto

<p class="cap" align="center"><b>Tabela 16.</b> <i>Riscos, pontos em aberto e ações.</i></p>

| Risco ou ponto em aberto | O que fazemos |
|---|---|
| A leitura de QR Code com a câmara ainda não foi testada num telemóvel real | Testar cedo com o APK e manter o código manual como alternativa |
| A rede da universidade pode isolar os dispositivos | Ponto de acesso do telemóvel como plano B; testar antes da apresentação |
| O servidor depende de um computador do grupo | Guia de arranque rápido, script de preparação da rede e cópia dos scripts SQL |
| Inexperiência em Flutter e Dart | Ciclos curtos, revisões semanais e testes automáticos da API |
| Dados de exemplo incoerentes | Verificar os dados depois de cada carga (já encontrámos e corrigimos um caso de stock negativo no histórico de um artigo) |
| Segurança e privacidade | Hash bcrypt, token com validade, dados fictícios e segredo do token fora do repositório |
| O briefing refere «código java» na 3.ª entrega | Confirmar com os docentes que o requisito técnico é Flutter/Dart e Node.js |
| Pesquisa de mercado datada | Reconfirmar as fontes antes do relatório final |

### Gestão e controlo

- O repositório tem um README com as ligações para toda a documentação e uma pasta `Documentos` com este relatório e o BD Report, em markdown e em PDF.
- Usamos o GitHub Projects para as tarefas, os responsáveis e o estado, e registamos o progresso semanal.
- Em cada entrega revemos o âmbito e registamos o que foi adiado ou alterado.
- Os mockups ficam no Figma e guardamos capturas da app a funcionar como evidência para a memória descritiva.

**Ligações do projeto**

- Repositório GitHub: <https://github.com/DorivaldoDomingos/es-stock.git>
- GitHub Projects: <https://github.com/users/DorivaldoDomingos/projects/1>
- Mockups no Figma: <https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0>

## 10. Conclusão

O ES Stock responde a um problema concreto da ElectroSmart Solutions: o controlo fiável do material do armazém. Nesta 2.ª entrega passámos do desenho para uma aplicação que **funciona de ponta a ponta**: um servidor REST, uma base de dados relacional em MySQL e uma app em Flutter que consome os serviços, tudo organizado em MVC, com testes automáticos na API e dados de exemplo verificados. Acrescentámos também o que não estava na proposta inicial, a criação de conta e as estatísticas de consumo com sugestão de stock mínimo, sem retirar nada do que tínhamos prometido.

Ainda há trabalho importante pela frente. O mais urgente é **testar a leitura de QR Code num telemóvel real** e confirmar que a demonstração funciona na rede onde vamos apresentar. Depois vêm as funcionalidades que faltam, os testes de usabilidade com pessoas e a documentação final. Os objetivos a atingir são:

- **3.ª entrega (11/12):** app completa num telemóvel real, com movimentos, alertas e histórico, mais manual do utilizador, poster e vídeo.
- **Extras, se houver tempo:** notificações locais e impressão de etiquetas.

Há uma lição que levamos desta fase: **confirmar sempre o resultado** em vez de confiar que está certo. Foi ao verificar os dados de exemplo que descobrimos um stock negativo no histórico de um artigo, um erro que passaria despercebido numa demonstração rápida mas que daria resultados errados nas estatísticas. Alterações significativas ao âmbito serão registadas numa versão 2 da proposta (g07-proposta-v2.pdf).

## 11. Bibliografia

- Universidade Europeia. *Projeto Mobile — Project Briefing (L-EI)*, 2026–2027, 3.º semestre. Documento fornecido pelo corpo docente.
- Flutter. *Flutter documentation*. <https://docs.flutter.dev>
- Dart. *Dart documentation*. <https://dart.dev/guides>
- OpenJS Foundation. *Express — Node.js web framework*. <https://expressjs.com>
- Oracle. *MySQL Reference Manual*. <https://dev.mysql.com/doc/>
- pub.dev. *mobile_scanner*. <https://pub.dev/packages/mobile_scanner>
- pub.dev. *qr_flutter*. <https://pub.dev/packages/qr_flutter>
- Bocoup. *Documenting Your API*. <https://bocoup.com/blog/documenting-your-api>
- Parlamento Europeu e Conselho. *Regulamento (UE) 2016/679 (RGPD)*. <https://eur-lex.europa.eu/eli/reg/2016/679/oj>
- Nielsen, J. *10 Usability Heuristics for User Interface Design*. <https://www.nngroup.com/articles/ten-usability-heuristics/>
- Sortly. *Pricing*. <https://www.sortly.com/pricing/> (consultado em 04/10/2026)
- Zoho. *Zoho Inventory pricing*. <https://www.zoho.com/us/inventory/pricing/> (consultado em 04/10/2026)
- Snipe-IT. *Open source asset management*. <https://snipeitapp.com/> (consultado em 04/10/2026)

## Anexo A — Mockups dos 14 ecrãs

Ficheiro Figma: <https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0> (páginas «Capa», «Guia de estilo» e «Ecrãs»).

<p class="cap" align="center"><b>Tabela 17.</b> <i>Lista de ecrãs e guiões correspondentes.</i></p>

| Ecrã | Descrição | Guião |
|---|---|---|
| 01 Login | Email e palavra-passe | 1 |
| 02 Início | Resumo, ações rápidas e alertas | 1 e 3 |
| 03 Ler QR Code | Câmara com moldura de leitura | 1 |
| 04 Ficha do artigo | Stock atual, mínimo e detalhes | 1 |
| 05 Registo de saída | Quantidade, destino e pré-visualização do stock | 1 |
| 06 Saída registada | Resumo e aviso de stock baixo | 1 |
| 07 Lista de artigos | Pesquisa e filtros por categoria | 2 |
| 08 Novo artigo | Formulário de criação | 2 |
| 09 QR Code gerado | Etiqueta para impressão | 2 |
| 10 Registo de entrada | Quantidade e origem | 2 |
| 11 Entrada registada | Confirmação | 2 |
| 12 Alertas | Artigos abaixo do mínimo | 3 |
| 13 Histórico | Movimentos por dia, com filtros ativos | 3 |
| 14 Filtros | Painel por tipo, período, utilizador e artigo | 3 |

![Guião 3: ecrãs 12 a 14](imagens/fig_guiao3.png)

<p class="cap" align="center"><b>Figura 7.</b> <i>Guião 3 — ecrãs 12 (alertas), 13 (histórico) e 14 (filtros).</i></p>

## Anexo B — Modelo de domínio

O modelo de domínio é o desenho inicial da proposta, mantido como referência. O modelo entidade-relação atual está na secção 8.9.

![Modelo de domínio](imagens/dominio.png)

<p class="cap" align="center"><b>Figura 8.</b> <i>Modelo de domínio (preliminar).</i></p>

## Anexo C — WBS e fluxo dos ecrãs

![WBS](imagens/wbs.png)

<p class="cap" align="center"><b>Figura 9.</b> <i>Decomposição do trabalho (WBS).</i></p>

![Fluxo dos ecrãs](imagens/fluxos.png)

<p class="cap" align="center"><b>Figura 10.</b> <i>Fluxo dos ecrãs por guião.</i></p>

## Anexo D — Documentação REST (primeira versão)

Primeira versão, no formato sugerido em [Documenting your API](https://bocoup.com/blog/documenting-your-api).

- **URL base (desenvolvimento):** `http://localhost:3000`
- **Formato:** JSON (UTF-8), cabeçalho `Content-Type: application/json`
- **Autenticação:** token JWT no cabeçalho `Authorization: Bearer <token>`. Só `/saude`, `/auth/login` e `/auth/registar` são públicos.
- **Perfis:** `operador` consulta e regista movimentos; `gestor` faz o mesmo e ainda cria e edita artigos e vê as estatísticas.
- **Erros:** resposta `{ "erro": "mensagem" }` com o código HTTP adequado (400, 401, 403, 404, 409, 500).

Os exemplos usam os dados de `database/populate.sql`.

---

### Autenticação

#### POST /auth/login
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
       -d '{"email":"dorivaldo.domingos@electrosmart.example","password":"EsStock2026!"}'
  ```

#### POST /auth/registar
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
       -d '{"nome":"Maria Santos","email":"maria.santos@electrosmart.example","password":"palavra123"}'
  ```

#### GET /utilizadores
Lista os utilizadores ativos (usado no filtro do histórico).

* **Resposta de sucesso:** `200` `[ { "id": 1, "nome": "Dorivaldo Domingos", "perfil": "gestor" }, ... ]`
* **Respostas de erro:** `401`

---

### Artigos

#### GET /artigos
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

#### GET /artigos/codigo/:codigo
Devolve o artigo a partir do código lido no QR Code.

* **Parâmetros de URL:** `codigo` (por exemplo `ES-CAB-0107`)
* **Resposta de sucesso:** `200`, um artigo como no exemplo acima
* **Respostas de erro:** `401`, `404` (`Nenhum artigo com esse código`)

#### GET /artigos/:id
Devolve um artigo pelo identificador.

* **Parâmetros de URL:** `id` (inteiro)
* **Resposta de sucesso:** `200`
* **Respostas de erro:** `400` (id inválido), `401`, `404`

#### GET /artigos/proximo-codigo
Devolve o próximo código livre de uma categoria.

* **Parâmetros de URL:** `categoriaId` (inteiro, obrigatório)
* **Resposta de sucesso:** `200` `{ "codigo": "ES-AUT-0011" }`
* **Respostas de erro:** `400`, `401`, `404` (categoria inexistente)

#### POST /artigos
Cria um artigo com stock 0 e gera o código QR. **Só o gestor.**

* **Corpo (JSON):** `nome` (obrigatório), `categoriaId` (obrigatório), `localizacaoId` (obrigatório), `fornecedor`, `unidade` (por omissão `un`), `stockMinimo` (inteiro ≥ 0)
* **Resposta de sucesso:** `201`, o artigo criado, por exemplo com `"codigo": "ES-AUT-0011"`
* **Respostas de erro:** `400` (dados inválidos), `401`, `403` (não é gestor), `404` (categoria inexistente)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/artigos -H "Authorization: Bearer $TOKEN" \
       -H "Content-Type: application/json" \
       -d '{"nome":"Sensor de movimento PIR","categoriaId":6,"localizacaoId":5,"stockMinimo":4}'
  ```

#### PUT /artigos/:id
Atualiza campos do artigo. **Só o gestor.**

* **Corpo (JSON), todos opcionais:** `nome`, `fornecedor`, `unidade`, `stockMinimo`, `categoriaId`, `localizacaoId`
* **Resposta de sucesso:** `200`, o artigo atualizado
* **Respostas de erro:** `400`, `401`, `403`, `404`

#### DELETE /artigos/:id
Desativa o artigo (não apaga, para manter o histórico). **Só o gestor.**

* **Resposta de sucesso:** `204` sem corpo
* **Respostas de erro:** `400`, `401`, `403`, `404`

#### GET /categorias e GET /localizacoes
Listas usadas nos formulários.

* **Resposta de sucesso:** `200`
  `[ { "id": 3, "nome": "Cabos", "prefixo": "CAB" } ]` e `[ { "id": 1, "zona": "Armazém A", "prateleira": "Prat. 1", "nome": "Armazém A · Prat. 1" } ]`

---

### Movimentos

#### POST /movimentos
Regista uma entrada, saída ou ajuste. A operação corre numa transação (procedimento `sp_registar_movimento`): valida, atualiza o stock, grava o movimento e cria ou fecha o alerta.

* **Corpo (JSON):** `codigo` (obrigatório), `tipo` (`entrada`, `saida` ou `ajuste`), `quantidade` (inteiro; no ajuste é o stock contado), `destinoOrigem` (obrigatório na saída)
* **Resposta de sucesso:** `201`
  ```json
  { "movimentoId": 77, "stockAntes": 7, "stockDepois": 2, "stockMinimo": 3, "emAlerta": true }
  ```
* **Respostas de erro:** `400` (`A saída precisa de um destino`, `Stock insuficiente para esta saída`, tipo ou quantidade inválidos), `401`, `404` (artigo inexistente)
* **Exemplo:**
  ```bash
  curl -X POST http://localhost:3000/movimentos -H "Authorization: Bearer $TOKEN" \
       -H "Content-Type: application/json" \
       -d '{"codigo":"ES-RED-0009","tipo":"saida","quantidade":5,"destinoOrigem":"Hotel Sol Algarve"}'
  ```

#### GET /movimentos
Histórico, do mais recente para o mais antigo.

* **Parâmetros de URL (opcionais):** `tipo`, `dias` (1 = só hoje, 7, 30...), `utilizador` (nome), `artigo` (texto no nome ou código), `codigo` (código exato), `limite` (máximo 500, por omissão 200)
* **Resposta de sucesso:** `200`
  ```json
  [ { "id": 77, "codigo": "ES-RED-0009", "artigo": "Switch PoE 8 portas", "tipo": "saida",
      "quantidade": 5, "stockDepois": 2, "utilizador": "Dorivaldo Domingos",
      "dataHora": "2026-11-07 15:55:16", "destinoOrigem": "Hotel Sol Algarve" } ]
  ```
* **Respostas de erro:** `400` (filtro inválido), `401`

#### GET /movimentos/resumo
Números do ecrã Início.

* **Resposta de sucesso:** `200` `{ "movimentosHoje": 3, "saidasUltimos7Dias": 45 }`

---

### Alertas e estatísticas

#### GET /alertas
Artigos com stock igual ou abaixo do mínimo, do mais crítico para o menos crítico.

* **Resposta de sucesso:** `200`, lista de artigos (formato de `GET /artigos`)

#### GET /estatisticas
Consumo semanal e stock mínimo sugerido. **Só o gestor.** Inclui só artigos com pelo menos 4 semanas de saídas.

* **Resposta de sucesso:** `200`
  ```json
  [ { "codigo": "ES-CAB-0107", "nome": "Cabo HDMI 2 m", "minimoAtual": 10,
      "mediaSemanal": 8.2, "desvioPadrao": 3.28, "semanas": 10, "sugerido": 14 } ]
  ```
  `sugerido` vem de uma simulação de Monte Carlo: 5000 semanas de consumo simuladas com distribuição normal (média e desvio do histórico); o valor devolvido cobre 95% das semanas.
* **Respostas de erro:** `401`, `403`

#### GET /saude
Verifica se o servidor está a correr. Público. Resposta `200` `{ "estado": "ok" }`.

## Anexo E — Dicionário de dados

Base de dados MySQL `es_stock` (script `database/create.sql`). PK = chave primária, FK = chave estrangeira.

### utilizador
Pessoas que usam a app.

| Coluna | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT UNSIGNED | PK, auto incremento | Identificador |
| nome | VARCHAR(100) | obrigatório | Nome completo |
| email | VARCHAR(120) | obrigatório, único | Utilizado no login |
| password_hash | VARCHAR(100) | obrigatório | Hash bcrypt da palavra-passe |
| perfil | ENUM('operador','gestor') | obrigatório, por omissão `operador` | Define o que pode fazer na app |
| ativo | TINYINT(1) | por omissão 1 | 0 impede o login |
| criado_em | TIMESTAMP | por omissão agora | Data de criação |

### categoria
| Coluna | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT UNSIGNED | PK | Identificador |
| nome | VARCHAR(60) | obrigatório, único | Por exemplo Cabos |
| prefixo | CHAR(3) | obrigatório, único | Entra no código do artigo (CAB) |

### localizacao
| Coluna | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT UNSIGNED | PK | Identificador |
| zona | VARCHAR(40) | obrigatório | Por exemplo Armazém A |
| prateleira | VARCHAR(40) | obrigatório | Por exemplo Prat. 1 (a combinação zona + prateleira é única) |

### artigo
| Coluna | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT UNSIGNED | PK | Identificador |
| codigo_qr | VARCHAR(20) | obrigatório, único | Conteúdo do QR Code, formato `ES-CAB-0107` |
| nome | VARCHAR(120) | obrigatório | Nome do artigo |
| fornecedor | VARCHAR(80) | por omissão vazio | Fornecedor habitual |
| unidade | VARCHAR(10) | por omissão `un` | Unidade de medida |
| stock_atual | INT | ≥ 0 | Unidades em armazém |
| stock_minimo | INT | ≥ 0 | Abaixo ou igual a este valor gera alerta |
| ativo | TINYINT(1) | por omissão 1 | 0 = desativado (não se apaga, para manter o histórico) |
| categoria_id | INT UNSIGNED | FK → categoria.id | Categoria |
| localizacao_id | INT UNSIGNED | FK → localizacao.id | Onde está arrumado |
| criado_em | TIMESTAMP | por omissão agora | Data de criação |

### movimento
Cada entrada, saída ou ajuste de stock.

| Coluna | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT UNSIGNED | PK | Identificador |
| tipo | ENUM('entrada','saida','ajuste') | obrigatório | Tipo de movimento |
| quantidade | INT UNSIGNED | > 0 (exceto ajuste) | Unidades movimentadas; no ajuste, a diferença em valor absoluto |
| stock_depois | INT | pode ser nulo | Stock do artigo logo a seguir (nulo nos dados históricos de exemplo) |
| destino_origem | VARCHAR(120) | por omissão vazio | Cliente de destino (saída) ou fornecedor (entrada) |
| data_hora | DATETIME | por omissão agora | Quando aconteceu |
| artigo_id | INT UNSIGNED | FK → artigo.id | Artigo movimentado |
| utilizador_id | INT UNSIGNED | FK → utilizador.id | Quem registou |

### alerta
| Coluna | Tipo | Restrições | Descrição |
|---|---|---|---|
| id | INT UNSIGNED | PK | Identificador |
| data_hora | DATETIME | por omissão agora | Quando o alerta foi criado |
| resolvido | TINYINT(1) | por omissão 0 | 1 quando o stock volta acima do mínimo |
| artigo_id | INT UNSIGNED | FK → artigo.id | Artigo em alerta |
| movimento_id | INT UNSIGNED | FK → movimento.id, pode ser nulo | Movimento que o provocou |

### Vistas e procedimento

| Objeto | Para que serve |
|---|---|
| `v_artigo` | Artigo com categoria, localização e `estado` (`ok`, `baixo`, `sem_stock`) |
| `v_movimento` | Movimento com o nome do artigo e do utilizador |
| `v_consumo_semanal` | Total de saídas por artigo e por semana, base das estatísticas |
| `sp_registar_movimento` | Valida e regista um movimento numa transação: bloqueia o artigo, atualiza o stock, grava o movimento e cria ou fecha o alerta |


## Anexo F — Pequeno glossário

| Termo | O que quer dizer |
|---|---|
| **QR Code** | Código de barras em forma de quadrado que a câmara do telemóvel lê. No ES Stock contém o código do artigo. |
| **API REST** | Serviço do servidor que responde a pedidos da app por endereços e métodos (GET para ler, POST para criar, PUT para alterar, DELETE para desativar). |
| **JSON** | Formato de texto em que a app e a API trocam informação. |
| **JWT (token)** | Bilhete digital que o servidor entrega depois do login; a app mostra-o em cada pedido para provar quem é o utilizador. |
| **Hash (bcrypt)** | Forma de guardar uma palavra-passe de modo que ninguém a consiga ler, nem quem tem acesso à base de dados. |
| **MVC** | Maneira de organizar o código em modelos (dados), vistas (ecrãs) e controladores (decisões). |
| **Stock mínimo** | Quantidade abaixo da qual se considera que é preciso repor o artigo. |
| **Alerta** | Aviso criado quando o stock de um artigo fica igual ou abaixo do mínimo. |
| **Procedimento armazenado** | Pequeno programa guardado na base de dados que executa várias operações de uma só vez e sem erros a meio. |
| **Transação** | Conjunto de operações que ou acontecem todas ou não acontece nenhuma. |
| **Simulação de Monte Carlo** | Técnica que repete muitas vezes uma situação com números aleatórios para estimar o que é provável. |
