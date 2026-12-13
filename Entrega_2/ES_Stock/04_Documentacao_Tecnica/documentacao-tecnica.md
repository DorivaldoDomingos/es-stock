# Documentação técnica (2.ª entrega)

## Arquitetura
Ver `../02_Imagens/img_15.jpg`. App Flutter → API REST (Node.js + Express) → MySQL. A app só fala com a API, em HTTP/JSON, com token JWT.

## Organização do código (MVC)
| Camada | Servidor | App |
|---|---|---|
| Model | `src/models/` | `lib/models/` |
| Controller | `src/controllers/` | `lib/controllers/` |
| View / rotas | `src/routes/` | `lib/views/` |
| Serviços | `src/middleware/` | `lib/services/` |

## Ficheiros desta pasta
| Ficheiro | Conteúdo |
|---|---|
| `g07-relatorio-intermedio.pdf` (fonte em markdown: `Documentos/g07-relatorio-intermedio.md` no repositório) | Relatório intermédio (inclui personas, guiões, diagrama de classes, documentação REST, dicionário de dados e guia de dados) |
| `g07-bd-report.pdf` (fonte: `Documentos/g07-bd-report.md`) | BD Report |
| `g07-proposta-v1.pdf` | Proposta inicial (1.ª entrega) |
| `documentacao-rest.md` | Documentação da API REST (primeira versão) |
| `dicionario-de-dados.md` | Dicionário de dados |
| `diagrama-de-classes.md` | Diagrama de classes e modelo ER (Mermaid) |

## Estrutura da base de dados
Ver `../02_Imagens/img_22.jpg` (ER) e `dicionario-de-dados.md`. Scripts em `../05_Artefactos/base_de_dados/`.

## Regras de negócio
- Uma saída não pode exceder o stock atual nem ficar sem destino.
- Se `stock_atual <= stock_minimo` após um movimento, abre-se um alerta; se voltar acima, fecha-se.
- O código QR do artigo é o seu código único (por exemplo, `ES-CAM-0042`).
- Contas novas ficam sempre com o perfil operador.
