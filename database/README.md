# database/
Base de dados MySQL do ES Stock.

| Ficheiro | Conteúdo |
|---|---|
| `create.sql` | Cria a base `es_stock`, as 10 tabelas, as chaves estrangeiras e 8 vistas simples (stock atual, alertas, rankings, consumo semanal), no estilo dos scripts das aulas |
| `populate.sql` | Dados fictícios: 21 utilizadores (8 funcionários, 7 clientes, 5 fornecedores e um contacto), 7 categorias, 8 localizações, 27 artigos, 40 entradas, 75 saídas e vários casos de teste (fornecedor sem entradas, cliente sem saídas, funcionário e artigo inativos, artigos em alerta) (palavra-passe de teste `EsStock2026!`) |
| `queries.sql` | pesquisas (stock, alertas, histórico, clientes e fornecedores, rankings, estatística do consumo e tabelas temporárias) |

```bash
mysql -u root -p < create.sql
mysql -u root -p es_stock < populate.sql
mysql -u root -p es_stock < queries.sql
```

O `create.sql` apaga e recria a base `es_stock`. Modelo ER e dicionário de dados em [`../docs`](../docs). Testado em MySQL 8 e MariaDB 10.


Os scripts em `scripts_txt/` (um por tabela e por objeto) juntam-se no `create.sql` com `sh juntar_create.sh`.
