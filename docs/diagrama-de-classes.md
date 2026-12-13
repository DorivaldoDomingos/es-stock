# Diagrama de classes e modelo ER · ES Stock

O modelo ER (10 tabelas) está no capítulo 2 do [BD Report](../Documentos/g07-bd-report.md) e em `docs/imagens/er.png`.

![Modelo ER](imagens/er.png)

## Diagrama de classes (conceptual)

```mermaid
classDiagram
  direction LR
  class Utilizador { +nome +nif +email +telefone +morada +ativo }
  class Funcionario { +cargo +password }
  class Cliente
  class Fornecedor
  class Perfil { +nome }
  class Categoria { +nome +prefixo }
  class Localizacao { +zona +prateleira }
  class Artigo { +codigo +nome +unidade +stockMinimo +ativo +stockAtual() }
  class Entrada { +quantidade +dataHora }
  class Saida { +quantidade +dataHora }
  Utilizador <|-- Funcionario
  Utilizador <|-- Cliente
  Utilizador <|-- Fornecedor
  Perfil "1" --> "*" Funcionario
  Categoria "1" --> "*" Artigo
  Localizacao "1" --> "*" Artigo
  Artigo "1" --> "*" Entrada
  Artigo "1" --> "*" Saida
  Fornecedor "1" --> "*" Entrada
  Cliente "1" --> "*" Saida
  Funcionario "1" --> "*" Entrada
  Funcionario "1" --> "*" Saida
```

`stockAtual()` não é um atributo guardado: corresponde à vista `v_stock_atual` (entradas − saídas).
