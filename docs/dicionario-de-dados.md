# Dicionário de dados

O dicionário de dados completo (10 tabelas, atributos, tipos, chaves e scripts) está no capítulo 3 do BD Report: [`Documentos/g07-bd-report.md`](../Documentos/g07-bd-report.md) (PDF: [`g07-bd-report.pdf`](../Documentos/g07-bd-report.pdf)).

Convenção de nomes (a das aulas): prefixo curto por tabela em todas as colunas (`art_nome`, `ent_quantidade`, `uti_nome`); a chave estrangeira leva os dois prefixos (`art_cat_id`, `cli_uti_id`).

Tabelas: perfil, utilizador (geral), funcionario, cliente, fornecedor (ligados a utilizador), categoria, localizacao, artigo, entrada, saida. Todo cliente é utilizador, mas nem todo utilizador é cliente. O stock atual não é guardado: vista `v_stock_atual`.
