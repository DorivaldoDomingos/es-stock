# info.md — ES Stock

| Campo | Informação |
|---|---|
| **Título do projeto** | ES Stock — Gestão de Inventário com QR Code |
| **Ano letivo** | 2026–2027 |
| **Semestre** | 3.º semestre |
| **Curso(s) envolvido(s)** | Licenciatura em Engenharia Informática (L-EI) |
| **Unidade(s) curricular(es)** | Projeto Mobile (projeto multidisciplinar); Programação de Dispositivos Móveis; Bases de Dados; Redes e Comunicação de Dados; Interfaces e Usabilidade; Matemática Discreta |
| **Docente(s)** | Fábio Guilherme (Projeto de Desenvolvimento Móvel); João Pedro Duarte Barros Monge (Programação de Dispositivos Móveis); Miguel Boavida (Bases de Dados); Nathan Campos e Pedro Rosa (Redes e Comunicação de Dados); Paula Neves (Interfaces e Usabilidade); André da Cunha Torcato e Ricardo Manuel Freitas de Sousa (Matemática Discreta) |
| **Estudantes participantes** | Alcides Sequeira (N.º 20252127) · Dorivaldo Domingos (N.º 20252018) · Vladmir Benoliel (N.º 20251897) — Grupo 07 |
| **Instituição** | Universidade Europeia — IADE, Faculdade de Design, Tecnologia e Comunicação |
| **Palavras-chave** | inventário, armazém, QR Code, Flutter, Dart, API REST, MySQL, Node.js, MVC, gestão de stock, aplicação móvel |
| **Tecnologias utilizadas** | Flutter e Dart (app), Node.js e Express (API REST), MySQL (base de dados), JWT e bcrypt (autenticação), mobile_scanner e qr_flutter (QR Code), Figma (mockups), Git, GitHub e GitHub Projects, VS Code |
| **Repositório GitHub** | https://github.com/DorivaldoDomingos/es-stock.git |
| **Figma** | https://www.figma.com/design/iTl0La3VYJ54sVbYtJSMl0 |
| **Entrega** | 2.ª entrega — versão alfa (relatório intermédio g07-relatorio-intermedio.pdf) |

## Resumo curto

O ES Stock é uma aplicação móvel para controlar o inventário do armazém da ElectroSmart Solutions, uma empresa fictícia de segurança eletrónica e redes. Cada artigo tem um QR Code: o operador lê-o com a câmara, indica a quantidade e regista a entrada ou a saída. O stock atualiza-se automaticamente, a aplicação alerta quando um artigo fica abaixo do mínimo e todos os movimentos ficam num histórico com filtros. O sistema tem uma app Flutter, uma API REST em Node.js e uma base de dados MySQL, organizados em MVC. Todos os dados são fictícios, em cumprimento do RGPD. Na 2.ª entrega existe uma versão alfa funcional, com 18 endpoints REST, base de dados com 76 movimentos de exemplo e uma app Flutter com 15 vistas ligadas à API.
