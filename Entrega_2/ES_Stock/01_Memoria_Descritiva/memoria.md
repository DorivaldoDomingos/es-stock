# Memória descritiva — ES Stock

*(Versão atualizada para a 2.ª entrega, novembro de 2026)*

## a. Identificação

| Campo | Informação |
|---|---|
| Nome do projeto | ES Stock — Gestão de Inventário com QR Code |
| Ano letivo | 2026–2027 |
| Semestre | 3.º semestre |
| Unidades curriculares | Projeto Mobile, Programação de Dispositivos Móveis, Bases de Dados, Redes e Comunicação de Dados, Interfaces e Usabilidade, Matemática Discreta |
| Docentes | Fábio Guilherme, João Monge, Miguel Boavida, Nathan Campos, Pedro Rosa, Paula Neves, André Torcato, Ricardo Sousa |

## b. Resumo

O ES Stock é uma aplicação móvel para controlar o inventário do armazém da ElectroSmart Solutions, uma empresa fictícia que instala sistemas de segurança eletrónica, redes e automação de edifícios. O armazém guarda câmaras, routers, sensores e cabos que são levantados para instalações em clientes. Hoje, esse controlo faz-se em papel ou folhas de cálculo, o que provoca diferenças entre o stock registado e o real, falta de material descoberta tarde e dificuldade em saber quem levantou o quê.

Na solução proposta, cada artigo tem um QR Code próprio. O operador lê o código com a câmara do telemóvel, indica a quantidade e o destino e confirma. O stock atualiza-se de imediato, a aplicação avisa quando um artigo fica igual ou abaixo do stock mínimo e todos os movimentos ficam num histórico com pesquisa e filtros por tipo, período, utilizador e artigo. Há dois perfis: o operador consulta e regista movimentos; o gestor cria artigos, vê as estatísticas e gere o stock mínimo.

O sistema tem três partes, organizadas segundo o padrão MVC: uma app em Flutter e Dart, uma API REST em Node.js com Express e uma base de dados relacional em MySQL. A app comunica apenas com a API, em JSON, com autenticação por token JWT; as palavras-passe são guardadas com hash bcrypt. A regra de negócio mais importante, o registo de um movimento, está num procedimento armazenado que corre numa transação e impede saídas superiores ao stock.

Na 2.ª entrega existe uma versão alfa funcional: servidor, base de dados e app a trabalhar em conjunto, com criação de conta e login, lista e pesquisa de artigos, leitura de QR Code, entradas e saídas, alertas, histórico com filtros e estatísticas de consumo com uma sugestão de stock mínimo calculada por simulação de Monte Carlo. A API tem 11 testes automáticos. A 3.ª entrega acrescenta o teste num telemóvel real, as funcionalidades em falta, o manual do utilizador, o poster e o vídeo. Todos os dados são fictícios, em cumprimento do RGPD.

## c. Contexto

- **Problema abordado:** controlo manual e pouco fiável do material do armazém.
- **Motivação:** resolver um problema real e fácil de compreender que usa a câmara do telemóvel, e juntar num só projeto os conhecimentos de Flutter/Dart, API REST, bases de dados, redes, usabilidade e métodos numéricos.
- **Objetivos:** registar movimentos em menos de 30 segundos; manter o stock coerente com o histórico; alertar quando o stock fica abaixo do mínimo; gerar um QR Code único por artigo; disponibilizar histórico com filtros; garantir autenticação com perfis.

## d. Processo

- **Metodologia:** desenvolvimento ágil, com ciclos curtos e revisões semanais; três entregas (02/10, 06/11 e 11/12/2026).
- **Ferramentas:** VS Code, Git e GitHub (repositório e GitHub Projects), Figma (mockups), MySQL Workbench, Postman ou REST Client para testar a API.
- **Tecnologias:** Flutter, Dart, Node.js, Express, MySQL, JWT, bcrypt, mobile_scanner e qr_flutter.
- **Estrutura da equipa:** três elementos, com um responsável por área e apoio dos restantes (base de dados: Dorivaldo Domingos; servidor REST: Vladmir Benoliel; ecrãs, mockups e usabilidade: Alcides Sequeira; documentação e GitHub: Dorivaldo Domingos).

## e. Resultados

- **Solução desenvolvida:** protótipo alfa com 18 endpoints REST, base de dados com 6 tabelas, 3 vistas e 1 procedimento, e app com 15 vistas ligadas à API. Ver `04_Documentacao_Tecnica/` e `05_Artefactos/`.
- **Funcionalidades principais:** criar conta e login; pesquisa de artigos; leitura de QR Code; entradas e saídas; alertas; histórico com filtros; estatísticas e sugestão de stock mínimo; criação de artigos com QR Code.
- **Contributos relevantes:** documentação REST no formato do briefing, dicionário de dados, diagrama de classes, modelo ER, guia de dados e base de dados exemplo coerente com 76 movimentos.

## f. Reflexão

- **Lições aprendidas:** definir cedo a estrutura MVC poupou retrabalho; testar a API com testes automáticos detetou erros antes da integração; dados de exemplo mal construídos (stock negativo no histórico) só se descobriram ao validar o resultado, por isso passámos a verificar a coerência dos dados.
- **Limitações:** a leitura de QR Code com a câmara ainda não foi testada num telemóvel real; a edição completa de artigos e a gestão de categorias e localizações estão por fazer; os testes de usabilidade com utilizadores ainda não foram realizados; os ecrãs 03 a 14 do Figma ainda não foram exportados como imagens.
- **Trabalho futuro:** teste em telemóvel Android, notificação local de stock baixo, impressão de etiquetas, manual do utilizador, poster e vídeo.
