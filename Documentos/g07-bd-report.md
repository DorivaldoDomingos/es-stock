<div class="capa">

![](imagens/logo-iade.png){.logo}

# ES STOCK — BD REPORT

**Relatório de Base de Dados** · Gestão de stock com leitura de QR Code

| | |
|---|---|
| **Universidade** | Universidade Europeia |
| **Faculdade** | Faculdade IADE — Faculdade de Design, Tecnologia e Comunicação |
| **Unidade curricular** | Projeto Mobile (com apoio da UC de Bases de Dados) |
| **Curso** | Licenciatura em Engenharia Informática |
| **Ano letivo** | 2026–2027 |
| **Localização** | Campus Empresarial — Algarve, Portugal |
| **Grupo** | 07 |
| **Membros** | Alcides Sequeira (N.º 20252127) · Dorivaldo Domingos (N.º 20252018) · Vladmir Benoliel (N.º 20251897) |
| **Docente de Projeto Mobile** | Fábio Guilherme |
| **Docente de Bases de Dados** | Miguel Boavida |
| **Versão** | 3.ª entrega · 12/12/2026 |

</div>


# 1. Introdução e objetivos

O **ES Stock** é a aplicação de gestão de armazém da ElectroSmart Solutions: o funcionário lê o QR Code de um artigo, vê o stock e regista uma entrada ou uma saída. Este relatório descreve a **base de dados MySQL** que a suporta, depois de refeita a partir das orientações do docente de Bases de Dados.

**Objetivos da base de dados**

1. Guardar artigos, categorias e localizações do armazém.
2. Guardar todos os movimentos (entradas e saídas) sem perder histórico.
3. Tratar **fornecedores** e **clientes** como entidades externas, ligadas aos movimentos.
4. Calcular o **stock atual** a partir dos movimentos, em vez de o guardar.
5. Responder às perguntas do negócio com **vistas** e **pesquisas**: stock, alertas, rankings dos mais vendidos (geral e por categoria) e consumo semanal.

**O que mudou face à versão anterior**

Depois de analisar os scripts das aulas e de rever o modelo com o docente, a base de dados ficou assim:

| Orientação | Como foi resolvida |
|---|---|
| Todo cliente é utilizador, mas nem todo utilizador é cliente | Tabela `utilizador` com os dados comuns; `funcionario`, `cliente` e `fornecedor` ligam-se a ela (relação 1 para 0..1). Há utilizadores que não são clientes |
| Funcionários descritos em detalhe | `utilizador` (nome, NIF, email, telefone, morada, ativo) + `funcionario` (cargo, palavra-passe, perfil); vista `v_funcionario` |
| Saber as entradas de cada fornecedor | Pesquisas C4 (totais por fornecedor, incluindo quem nunca forneceu) e C5 (detalhe das entradas de um fornecedor) |
| Create e insert como nas aulas | Nomes com prefixo por tabela, comentário `#` em cada coluna, `alter table` no fim para as chaves estrangeiras, um `insert` por linha |
| Inserts refeitos para responder a qualquer pergunta | Conjunto de teste com todos os casos: fornecedor sem entradas, cliente sem saídas, funcionário e artigo inativos, artigos sem stock, no mínimo e sem movimentos, categoria e localização vazias |
| Só tabelas, chaves e vistas simples | Sem procedimentos, CHECK, UNSIGNED nem funções de janela; as regras de stock são aplicadas pela API numa transação |

Mantêm-se as orientações anteriores: fornecedor e cliente como entidades externas, `entrada` e `saida` como tabelas separadas, stock **calculado** (entradas − saídas) e rankings dos mais vendidos.

**Ferramentas:** MySQL (MySQL Workbench para desenho e testes), scripts SQL e .txt, API Node.js e aplicação Flutter/Dart.


# 2. Diagrama ER

![Modelo ER do ES Stock](imagens/modelo_er.png){.er}

**Leitura do diagrama**

- O diagrama mostra só as entidades e as ligações; os atributos estão no dicionário de dados (capítulo 3).
- `UTILIZADOR` guarda os dados comuns. A ligação tracejada é **opcional**: **todo cliente é utilizador, mas nem todo utilizador é cliente**. O mesmo vale para funcionário e fornecedor; um utilizador pode ser só um contacto.
- Um **fornecedor** fornece muitas **entradas**; um **cliente** solicita muitas **saídas**; um **funcionário** regista muitas entradas e saídas.
- Um **artigo** tem muitas entradas e muitas saídas, pertence a uma **categoria** e está numa **localização**.
- Um **perfil** define as permissões de muitos funcionários.
- O stock não aparece no diagrama porque é **derivado**: stock atual = soma das entradas − soma das saídas.
- Todas as colunas começam pelo prefixo da sua tabela (`art_`, `ent_`, `uti_`, …); a chave estrangeira leva os dois prefixos (`ent_art_id`). Um diagrama com todos os atributos está em `imagens/modelo_er_com_atributos.png`.

**Cardinalidades**

| Relação | Cardinalidade |
|---|---|
| utilizador — funcionario / cliente / fornecedor | 1 : 0..1 |
| categoria — artigo | 1 : N |
| localizacao — artigo | 1 : N |
| artigo — entrada | 1 : N |
| artigo — saida | 1 : N |
| fornecedor — entrada | 1 : N |
| cliente — saida | 1 : N |
| funcionario — entrada | 1 : N |
| funcionario — saida | 1 : N |
| perfil — funcionario | 1 : N |

# 3. Dicionário de dados

Para cada tabela: finalidade, tabela de atributos e o **script .txt** correspondente (ficheiros em `database/scripts_txt/`). A ordem é a das dependências: primeiro as tabelas que ninguém referencia.

**Convenção de nomes (a das aulas):** cada tabela tem um prefixo curto (`art_` para artigo, `ent_` para entrada, …) usado em todas as suas colunas; a chave primária é `<prefixo>_id` e a chave estrangeira leva os dois prefixos (`art_cat_id`: coluna da tabela artigo que aponta para categoria; `fun_uti_id`: funcionário → utilizador). Tabelas no singular, minúsculas, sem acentos. A descrição de cada atributo vem do comentário `#` do próprio script.


## 3.1 Tabela `perfil`

Níveis de permissão dos funcionários (operador, gestor).

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `per_id` | INT | Não | PK | AUTO_INCREMENT | identificador (perfil) |
| `per_nome` | VARCHAR(20) | Não |  |  | nome do perfil: operador ou gestor |

**Script `01_perfil.txt`**

```sql
-- 01 · PERFIL: o nível de acesso de um funcionário (operador ou gestor)
create table perfil (
					per_id int not null auto_increment,				# identificador (perfil)
					per_nome varchar(20) not null, 			# nome do perfil: operador ou gestor
					primary key (per_id)
);
```


## 3.2 Tabela `utilizador`

Dados comuns a qualquer pessoa ou empresa ligada ao armazém: nome, NIF, email, telefone e morada. Todo funcionário, cliente e fornecedor é um utilizador, mas nem todo utilizador é cliente (pode ser funcionário, fornecedor ou só um contacto).

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `uti_id` | INT | Não | PK | AUTO_INCREMENT | identificador (utilizador) |
| `uti_nome` | VARCHAR(100) | Não |  |  | nome da pessoa ou da empresa |
| `uti_nif` | CHAR(9) | Sim | único |  | número de contribuinte (9 dígitos) |
| `uti_email` | VARCHAR(120) | Não | único |  | email |
| `uti_telefone` | VARCHAR(20) | Sim |  |  | telefone |
| `uti_morada` | VARCHAR(150) | Sim |  |  | morada |
| `uti_ativo` | TINYINT | Não |  | 1 | 1 = ativo, 0 = desativado |

**Script `02_utilizador.txt`**

```sql
-- 02 · UTILIZADOR: dados comuns a qualquer pessoa ou empresa ligada ao armazém.
-- Todo funcionário, cliente e fornecedor é um utilizador, mas nem todo utilizador é cliente
-- (pode ser funcionário, fornecedor, ou só um contacto).
create table utilizador (
					uti_id int not null auto_increment, 				# identificador (utilizador)
					uti_nome varchar(100) not null, 		# nome da pessoa ou da empresa
					uti_nif char(9), 						# número de contribuinte (9 dígitos)
					uti_email varchar(120) not null, 		# email
					uti_telefone varchar(20), 				# telefone
					uti_morada varchar(150), 				# morada
					uti_ativo tinyint not null default 1, 	# 1 = ativo, 0 = desativado
					primary key (uti_id),
					unique (uti_email),
					unique (uti_nif)
);
```


## 3.3 Tabela `funcionario`

Utilizador que trabalha no armazém e usa a aplicação: cargo, palavra-passe (bcrypt) e perfil. Os dados pessoais estão em `utilizador`.

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `fun_id` | INT | Não | PK | AUTO_INCREMENT | identificador (funcionário) |
| `fun_cargo` | VARCHAR(60) | Não |  |  | função na empresa (o perfil é só a permissão) |
| `fun_password` | VARCHAR(100) | Não |  |  | palavra-passe guardada com bcrypt (nunca em texto simples) |
| `fun_uti_id` | INT | Não | FK → utilizador, único |  | FK para o utilizador (dados pessoais) |
| `fun_per_id` | INT | Não | FK → perfil |  | FK para o perfil |

**Script `03_funcionario.txt`**

```sql
-- 03 · FUNCIONARIO: utilizador que trabalha no armazém e entra na aplicação
create table funcionario (
					fun_id int not null auto_increment, 	# identificador (funcionário)
					fun_cargo varchar(60) not null, 		# função na empresa (o perfil é só a permissão)
					fun_password varchar(100) not null, 	# palavra-passe guardada com bcrypt (nunca em texto simples)
					fun_uti_id int not null, 				# FK para o utilizador (dados pessoais)
					fun_per_id int not null, 				# FK para o perfil
					primary key (fun_id),
					unique (fun_uti_id)
);
```


## 3.4 Tabela `categoria`

Famílias de material (Redes, Cabos, …). O prefixo forma o código do artigo.

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `cat_id` | INT | Não | PK | AUTO_INCREMENT | identificador (categoria) |
| `cat_nome` | VARCHAR(40) | Não |  |  | nome da categoria |
| `cat_prefixo` | CHAR(3) | Não | único |  | 3 letras que entram no código do artigo (ES-CAB-0001) |

**Script `04_categoria.txt`**

```sql
-- 04 · CATEGORIA: família do material (Redes, Cabos, ...)
create table categoria (
					cat_id int not null auto_increment,				# identificador (categoria)
					cat_nome varchar(40) not null, 			# nome da categoria
					cat_prefixo char(3) not null, 			# 3 letras que entram no código do artigo (ES-CAB-0001)
					primary key (cat_id),
					unique (cat_prefixo)
);
```


## 3.5 Tabela `localizacao`

Posição física no armazém: zona e prateleira.

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `loc_id` | INT | Não | PK | AUTO_INCREMENT | identificador (localização) |
| `loc_zona` | VARCHAR(30) | Não |  |  | zona do armazém (Armazém A, B, C) |
| `loc_prateleira` | VARCHAR(30) | Não |  |  | prateleira dentro da zona |

**Script `05_localizacao.txt`**

```sql
-- 05 · LOCALIZACAO: onde o material está no armazém
create table localizacao (
					loc_id int not null auto_increment,				# identificador (localização)
					loc_zona varchar(30) not null, 			# zona do armazém (Armazém A, B, C)
					loc_prateleira varchar(30) not null, 	# prateleira dentro da zona
					primary key (loc_id)
);
```


## 3.6 Tabela `artigo`

Material em armazém. Não guarda o stock: este calcula-se (vista v_stock_atual).

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `art_id` | INT | Não | PK | AUTO_INCREMENT | identificador (artigo) |
| `art_codigo` | VARCHAR(100) | Não | único |  | código lido (QR ou código de barras), ex.: ES-CAB-0107 |
| `art_nome` | VARCHAR(120) | Não |  |  | nome do artigo |
| `art_unidade` | VARCHAR(10) | Não |  | 'un' | unidade de medida |
| `art_stock_minimo` | INT | Não |  | 0 | abaixo ou igual a este valor há alerta |
| `art_ativo` | TINYINT | Não |  | 1 | 1 = ativo, 0 = apagado (mantém o histórico) |
| `art_cat_id` | INT | Não | FK → categoria |  | FK para a categoria |
| `art_loc_id` | INT | Não | FK → localizacao |  | FK para a localização |

**Script `06_artigo.txt`**

```sql
-- 06 · ARTIGO: material em armazém. O stock atual NÃO é guardado aqui:
-- calcula-se a partir das entradas e das saídas (vista v_stock_atual).
create table artigo (
					art_id int not null auto_increment,				# identificador (artigo)
					art_codigo varchar(100) not null, 		# código lido (QR ou código de barras), ex.: ES-CAB-0107
					art_nome varchar(120) not null, 		# nome do artigo
					art_unidade varchar(10) not null default 'un', 	# unidade de medida
					art_stock_minimo int not null default 0, 		# abaixo ou igual a este valor há alerta
					art_ativo tinyint not null default 1, 			# 1 = ativo, 0 = apagado (mantém o histórico)
					art_cat_id int not null, 				# FK para a categoria
					art_loc_id int not null, 				# FK para a localização
					primary key (art_id),
					unique (art_codigo)
);
```


## 3.7 Tabela `fornecedor`

Utilizador externo que fornece o material (entradas).

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `forn_id` | INT | Não | PK | AUTO_INCREMENT | identificador (fornecedor) |
| `forn_uti_id` | INT | Não | FK → utilizador, único |  | FK para o utilizador (nome, NIF, contactos) |

**Script `07_fornecedor.txt`**

```sql
-- 07 · FORNECEDOR: utilizador externo que fornece o material (entradas)
create table fornecedor (
					forn_id int not null auto_increment, 	# identificador (fornecedor)
					forn_uti_id int not null, 				# FK para o utilizador (nome, NIF, contactos)
					primary key (forn_id),
					unique (forn_uti_id)
);
```


## 3.8 Tabela `cliente`

Utilizador externo a quem o material é entregue (saídas).

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `cli_id` | INT | Não | PK | AUTO_INCREMENT | identificador (cliente) |
| `cli_uti_id` | INT | Não | FK → utilizador, único |  | FK para o utilizador (nome, NIF, contactos) |

**Script `08_cliente.txt`**

```sql
-- 08 · CLIENTE: utilizador externo a quem o material é entregue (saídas)
create table cliente (
					cli_id int not null auto_increment, 	# identificador (cliente)
					cli_uti_id int not null, 				# FK para o utilizador (nome, NIF, contactos)
					primary key (cli_id),
					unique (cli_uti_id)
);
```


## 3.9 Tabela `entrada`

Movimento de entrada: material recebido de um fornecedor, registado por um funcionário.

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `ent_id` | INT | Não | PK | AUTO_INCREMENT | identificador (entrada) |
| `ent_quantidade` | INT | Não |  |  | unidades recebidas (maior que 0) |
| `ent_data` | DATETIME | Não |  | CURRENT_TIMESTAMP | data e hora da entrada |
| `ent_art_id` | INT | Não | FK → artigo |  | FK para o artigo |
| `ent_forn_id` | INT | Não | FK → fornecedor |  | FK para o fornecedor |
| `ent_fun_id` | INT | Não | FK → funcionario |  | FK para o funcionário que registou |

**Script `09_entrada.txt`**

```sql
-- 09 · ENTRADA: material que chega ao armazém, vindo de um fornecedor
create table entrada (
					ent_id int not null auto_increment,				# identificador (entrada)
					ent_quantidade int not null, 			# unidades recebidas (maior que 0)
					ent_data datetime not null default current_timestamp, 	# data e hora da entrada
					ent_art_id int not null, 				# FK para o artigo
					ent_forn_id int not null, 				# FK para o fornecedor
					ent_fun_id int not null, 				# FK para o funcionário que registou
					primary key (ent_id)
);
```


## 3.10 Tabela `saida`

Movimento de saída: material entregue a um cliente, registado por um funcionário.

| Atributo | Tipo | Nulo | Chave | Valor por omissão | Descrição |
|---|---|---|---|---|---|
| `sai_id` | INT | Não | PK | AUTO_INCREMENT | identificador (saída) |
| `sai_quantidade` | INT | Não |  |  | unidades entregues (maior que 0) |
| `sai_data` | DATETIME | Não |  | CURRENT_TIMESTAMP | data e hora da saída |
| `sai_art_id` | INT | Não | FK → artigo |  | FK para o artigo |
| `sai_cli_id` | INT | Não | FK → cliente |  | FK para o cliente |
| `sai_fun_id` | INT | Não | FK → funcionario |  | FK para o funcionário que registou |

**Script `10_saida.txt`**

```sql
-- 10 · SAIDA: material que sai do armazém, entregue a um cliente
create table saida (
					sai_id int not null auto_increment,				# identificador (saída)
					sai_quantidade int not null, 			# unidades entregues (maior que 0)
					sai_data datetime not null default current_timestamp, 	# data e hora da saída
					sai_art_id int not null, 				# FK para o artigo
					sai_cli_id int not null, 				# FK para o cliente
					sai_fun_id int not null, 				# FK para o funcionário que registou
					primary key (sai_id)
);
```


## 3.11 Chaves estrangeiras e vistas

As chaves estrangeiras ficam todas no ficheiro `11_chaves_estrangeiras.txt` (`alter table … add constraint … foreign key … ON DELETE NO ACTION ON UPDATE NO ACTION`, como nos exemplos do docente). As vistas estão em `12_vistas.txt` e são apresentadas no capítulo 5.

```sql
-- 11 · CHAVES ESTRANGEIRAS (no fim, como nas aulas)

alter table funcionario
add constraint funcionario_fk_utilizador
foreign key (fun_uti_id) references utilizador(uti_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table cliente
add constraint cliente_fk_utilizador
foreign key (cli_uti_id) references utilizador(uti_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table fornecedor
add constraint fornecedor_fk_utilizador
foreign key (forn_uti_id) references utilizador(uti_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table funcionario
add constraint funcionario_fk_perfil
foreign key (fun_per_id) references perfil(per_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table artigo
add constraint artigo_fk_categoria
foreign key (art_cat_id) references categoria(cat_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table artigo
add constraint artigo_fk_localizacao
foreign key (art_loc_id) references localizacao(loc_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table entrada
add constraint entrada_fk_artigo
foreign key (ent_art_id) references artigo(art_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table entrada
add constraint entrada_fk_fornecedor
foreign key (ent_forn_id) references fornecedor(forn_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table entrada
add constraint entrada_fk_funcionario
foreign key (ent_fun_id) references funcionario(fun_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table saida
add constraint saida_fk_artigo
foreign key (sai_art_id) references artigo(art_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table saida
add constraint saida_fk_cliente
foreign key (sai_cli_id) references cliente(cli_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;

alter table saida
add constraint saida_fk_funcionario
foreign key (sai_fun_id) references funcionario(fun_id)
ON DELETE NO ACTION ON UPDATE NO ACTION;
```


## 3.12 Geração do create

Os ficheiros `.txt` (00 a 12) escrevem-se em paralelo com o dicionário e, no fim, **juntam-se por ordem** no `create.sql`:

```sh
sh database/juntar_create.sh      # cat scripts_txt/*.txt > create.sql
mysql -u root -p < database/create.sql
```

Ordem: `00` base de dados → `01–10` tabelas → `11` chaves estrangeiras → `12` vistas. Resultado verificado: **10 tabelas, 12 chaves estrangeiras e 8 vistas**.


# 4. Guia de dados (INSERT)

Dados fictícios que simulam o uso da aplicação. O ficheiro `database/populate.sql` corre depois do `create.sql`; as datas são relativas ao dia da execução. A **ordem dos INSERT** respeita as dependências (primeiro as tabelas que ninguém referencia: `perfil`, `utilizador`, `categoria`, `localizacao`; depois `funcionario`, `fornecedor`, `cliente` e `artigo`; por fim `entrada` e `saida`).

Palavra-passe dos funcionários de teste: `EsStock2026!` (guardada com bcrypt).

| Tabela | Registos |
|---|---|
| perfil | 2 |
| utilizador | 21 |
| funcionario | 8 |
| cliente | 7 |
| fornecedor | 5 |
| categoria | 7 |
| localizacao | 8 |
| artigo | 27 |
| entrada | 40 |
| saida | 75 |


## 4.1 Perfil

```sql
insert into perfil (per_nome) values ('operador');
insert into perfil (per_nome) values ('gestor');
```


## 4.2 Utilizador

```sql
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Dorivaldo Domingos', '213243547', 'dorivaldo.domingos@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Alcides Sequeira', '223344559', 'alcides.sequeira@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Vladmir Benoliel', '233445560', 'vladmir.benoliel@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Ana Ferreira', '243546572', 'ana.ferreira@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Marta Costa', '253647584', 'marta.costa@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
-- … (mais 16 insert em populate.sql)
```


## 4.3 Funcionario

```sql
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Responsável de armazém', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 1, 2);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Operador de armazém', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 2, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Operador de armazém', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 3, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Técnica de instalação', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 4, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Técnica de redes', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 5, 1);
-- … (mais 3 insert em populate.sql)
```


## 4.4 Categoria

```sql
insert into categoria (cat_nome, cat_prefixo) values ('Alarmes', 'ALM');
insert into categoria (cat_nome, cat_prefixo) values ('Automação', 'AUT');
insert into categoria (cat_nome, cat_prefixo) values ('Cabos', 'CAB');
insert into categoria (cat_nome, cat_prefixo) values ('Câmaras', 'CAM');
insert into categoria (cat_nome, cat_prefixo) values ('Redes', 'RED');
-- … (mais 2 insert em populate.sql)
```


## 4.5 Localizacao

```sql
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém A', 'Prat. 1');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém A', 'Prat. 2');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém A', 'Prat. 3');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém B', 'Prat. 1');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém B', 'Prat. 2');
-- … (mais 3 insert em populate.sql)
```


## 4.6 Fornecedor

```sql
insert into fornecedor (forn_uti_id) values (14);
insert into fornecedor (forn_uti_id) values (15);
insert into fornecedor (forn_uti_id) values (16);
insert into fornecedor (forn_uti_id) values (17);
insert into fornecedor (forn_uti_id) values (18);
```


## 4.7 Cliente

```sql
insert into cliente (cli_uti_id) values (8);
insert into cliente (cli_uti_id) values (9);
insert into cliente (cli_uti_id) values (10);
insert into cliente (cli_uti_id) values (11);
insert into cliente (cli_uti_id) values (12);
-- … (mais 2 insert em populate.sql)
```


## 4.8 Artigo

```sql
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0107', 'Cabo HDMI 2 m', 10, 3, 7);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-AUT-0010', 'Fechadura eletrónica', 2, 2, 4);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-RED-0013', 'Access Point Wi-Fi 6', 4, 5, 2);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-ALM-0003', 'Central de alarme 8 zonas', 5, 1, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-ALM-0012', 'Bateria 12V 7Ah', 6, 1, 5);
-- … (mais 22 insert em populate.sql)
```


## 4.9 Entrada

```sql
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (77, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 1, 1, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (9, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 2, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (27, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 3, 3, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (32, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 4, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (27, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 5, 4, 1);
-- … (mais 35 insert em populate.sql)
```


## 4.10 Saida

```sql
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 68 DAY), '11:49:00'), 20, 4, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 67 DAY), '08:06:00'), 10, 2, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '12:17:00'), 3, 4, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '13:03:00'), 4, 5, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '14:52:00'), 5, 2, 4);
-- … (mais 70 insert em populate.sql)
```


# 5. Vistas e pesquisas relevantes

## 5.1 Vistas

As vistas escondem as contas: a aplicação pede `v_artigo` e recebe o stock já calculado. O stock atual **nunca é guardado**; é sempre `SUM(entradas) − SUM(saídas)`. Só usam `JOIN`, `GROUP BY`, `SUM` e `ORDER BY`.

| Vista | Para que serve |
|---|---|
| `v_stock_atual` | Stock atual de cada artigo (entradas, saídas e diferença) |
| `v_artigo` | Ficha completa do artigo, com categoria, localização, estado e stock (usada pela aplicação) |
| `v_alerta` | Artigos sem stock ou no mínimo |
| `v_movimento` | Entradas e saídas numa só lista (`UNION ALL`), com o tipo calculado; o «stock depois» é somado pela API |
| `v_consumo_semanal` | Unidades saídas por artigo e por semana |
| `v_ranking_vendidos` | Artigos mais vendidos: soma das saídas por artigo, do maior para o menor |
| `v_ranking_vendidos_categoria` | O mesmo ranking, ordenado por categoria |
| `v_funcionario` | Ficha do funcionário (utilizador + funcionário + perfil): nome, NIF, contactos, cargo e estado (ecrã «O meu perfil» da app) |


### `v_stock_atual`

```sql
create view v_stock_atual as
select a.art_id,
       a.art_codigo,
       a.art_nome,
       cast(coalesce(e.total, 0) as signed) as total_entradas,
       cast(coalesce(s.total, 0) as signed) as total_saidas,
       cast(coalesce(e.total, 0) - coalesce(s.total, 0) as signed) as stock_atual
from artigo a
left join (select ent_art_id, sum(ent_quantidade) as total
           from entrada group by ent_art_id) e on e.ent_art_id = a.art_id
left join (select sai_art_id, sum(sai_quantidade) as total
           from saida group by sai_art_id) s on s.sai_art_id = a.art_id;

-- Artigo completo: categoria, localização, stock atual e estado (é a vista que a API lê).
-- O fornecedor é o da entrada mais recente.
```


### `v_artigo`

```sql
create view v_artigo as
select a.art_id as id,
       a.art_codigo as codigo_qr,
       a.art_nome as nome,
       coalesce((select u.uti_nome
                 from entrada e
                 join fornecedor f on f.forn_id = e.ent_forn_id
                 join utilizador u on u.uti_id = f.forn_uti_id
                 where e.ent_art_id = a.art_id
                 order by e.ent_data desc, e.ent_id desc
                 limit 1), '') as fornecedor,
       a.art_unidade as unidade,
       s.stock_atual,
       a.art_stock_minimo as stock_minimo,
       a.art_ativo as ativo,
       c.cat_id as categoria_id,
       c.cat_nome as categoria,
       c.cat_prefixo as prefixo,
       l.loc_id as localizacao_id,
       concat(l.loc_zona, ' · ', l.loc_prateleira) as localizacao,
       case when s.stock_atual <= 0 then 'sem_stock'
            when s.stock_atual <= a.art_stock_minimo then 'baixo'
            else 'ok' end as estado
from artigo a
join v_stock_atual s on s.art_id = a.art_id
join categoria c     on c.cat_id = a.art_cat_id
join localizacao l   on l.loc_id = a.art_loc_id;

-- Alertas: artigos ativos com stock igual ou abaixo do mínimo
```


### `v_alerta`

```sql
create view v_alerta as
select id, codigo_qr, nome, categoria, localizacao, stock_atual, stock_minimo,
       stock_minimo - stock_atual as em_falta
from v_artigo
where ativo = 1 and stock_atual <= stock_minimo;

-- Todos os movimentos numa só lista (entradas e saídas). A coluna ordem desempata movimentos
-- do mesmo segundo: a entrada conta como mais recente que a saída. O tipo não é uma coluna guardada:
-- é escrito aqui conforme a tabela de onde o movimento vem.
```


### `v_movimento`

```sql
create view v_movimento as
select ent_id as id, 'entrada' as tipo, ent_quantidade as quantidade, 1 as ordem,
       ent_data as data_hora, a.art_id as artigo_id, a.art_codigo as codigo_qr, a.art_nome as artigo,
       uf.uti_nome as destino_origem, f.fun_id as utilizador_id, uu.uti_nome as utilizador
from entrada e
join artigo a      on a.art_id = e.ent_art_id
join fornecedor fo on fo.forn_id = e.ent_forn_id
join utilizador uf on uf.uti_id = fo.forn_uti_id
join funcionario f on f.fun_id = e.ent_fun_id
join utilizador uu on uu.uti_id = f.fun_uti_id
union all
select sai_id, 'saida', sai_quantidade, 0,
       sai_data, a.art_id, a.art_codigo, a.art_nome,
       uc.uti_nome, f.fun_id, uu.uti_nome
from saida s
join artigo a      on a.art_id = s.sai_art_id
join cliente c     on c.cli_id = s.sai_cli_id
join utilizador uc on uc.uti_id = c.cli_uti_id
join funcionario f on f.fun_id = s.sai_fun_id
join utilizador uu on uu.uti_id = f.fun_uti_id;

-- Total de saídas por artigo e por semana (base das estatísticas)
```


### `v_consumo_semanal`

```sql
create view v_consumo_semanal as
select sai_art_id as artigo_id,
       yearweek(sai_data, 3) as semana,
       cast(sum(sai_quantidade) as signed) as total_saidas
from saida
group by sai_art_id, yearweek(sai_data, 3);

-- Artigos mais vendidos: o primeiro é o que teve mais unidades saídas
```


### `v_ranking_vendidos`

```sql
create view v_ranking_vendidos as
select a.art_codigo as codigo_qr,
       a.art_nome as artigo,
       cast(sum(s.sai_quantidade) as signed) as unidades_vendidas,
       count(*) as numero_saidas
from saida s
join artigo a on a.art_id = s.sai_art_id
group by a.art_id, a.art_codigo, a.art_nome
order by unidades_vendidas desc;

-- Mais vendidos dentro de cada categoria (ordenar por categoria e por unidades)
```


### `v_ranking_vendidos_categoria`

```sql
create view v_ranking_vendidos_categoria as
select c.cat_nome as categoria,
       a.art_codigo as codigo_qr,
       a.art_nome as artigo,
       cast(sum(s.sai_quantidade) as signed) as unidades_vendidas
from saida s
join artigo a    on a.art_id = s.sai_art_id
join categoria c on c.cat_id = a.art_cat_id
group by c.cat_id, c.cat_nome, a.art_id, a.art_codigo, a.art_nome
order by c.cat_nome, unidades_vendidas desc;

-- Ficha do funcionário: dados pessoais (utilizador), cargo e perfil (ecrã «O meu perfil» da aplicação)
```


### `v_funcionario`

```sql
create view v_funcionario as
select f.fun_id as id,
       u.uti_nome as nome,
       u.uti_nif as nif,
       u.uti_email as email,
       u.uti_telefone as telefone,
       u.uti_morada as morada,
       f.fun_cargo as cargo,
       p.per_nome as perfil,
       u.uti_ativo as ativo
from funcionario f
join utilizador u on u.uti_id = f.fun_uti_id
join perfil p     on p.per_id = f.fun_per_id;
```


## 5.2 Pesquisas

Pesquisas do ficheiro `database/queries.sql`, com o resultado obtido na base de dados do projeto (dados do guia do capítulo 4). Compatíveis com MySQL 5.7 (sem funções de janela). Os resultados dependem da data de execução (os dados são relativos a «hoje»).


### A1. Stock atual de todos os artigos (entradas menos saídas)

```sql
select art_codigo, art_nome, total_entradas, total_saidas, stock_atual
from v_stock_atual
order by stock_atual;
```

Resultado:

```text
+-------------+--------------------------------------+----------------+--------------+-------------+
| art_codigo  | art_nome                             | total_entradas | total_saidas | stock_atual |
+-------------+--------------------------------------+----------------+--------------+-------------+
| ES-ENE-0001 | Painel solar 20 W                    |              0 |            0 |           0 |
| ES-CAB-0107 | Cabo HDMI 2 m                        |             82 |           82 |           0 |
| ES-AUT-0010 | Fechadura eletrónica                 |             13 |           12 |           1 |
| ES-RED-0013 | Access Point Wi-Fi 6                 |             33 |           31 |           2 |
| ES-ALM-0003 | Central de alarme 8 zonas            |             37 |           34 |           3 |
| ES-CAM-0060 | Câmara PTZ 2MP 25x                   |              3 |            0 |           3 |
| ES-SEN-0023 | Sirene interior 110 dB               |              4 |            0 |           4 |
| ES-CAB-0112 | Cabo de alimentação 2×0,75 100 m     |              5 |            1 |           4 |
| ES-RED-0017 | Patch panel 24 portas                |              7 |            2 |           5 |
| ES-CAM-0070 | Câmara Bullet 2MP (descontinuada)    |             12 |            7 |           5 |
| ES-CAB-0131 | Terminal de crimpagem (caixa)        |              5 |            0 |           5 |
| ES-SEN-0019 | Sensor de inundação                  |              5 |            0 |           5 |
| ES-RED-0004 | Router 5G                            |              6 |            0 |           6 |
| ES-CAM-0042 | Câmara IP Dome 4MP                   |              6 |            0 |           6 |
| ES-SEN-0021 | Sensor de temperatura e humidade IoT |              7 |            0 |           7 |
| ES-RED-0009 | Switch PoE 8 portas                  |             21 |           14 |           7 |
| ES-CAM-0051 | Câmara IP Turret 8MP                 |              7 |            0 |           7 |
| ES-CAB-0101 | Bobine cabo UTP Cat6 305 m           |             12 |            4 |           8 |
… (primeiras linhas)
```


### A2. Artigos em alerta (sem stock ou no mínimo), do mais crítico para o menos crítico

```sql
select codigo_qr, nome, categoria, localizacao, stock_atual, stock_minimo, em_falta
from v_alerta
order by em_falta desc, nome;
```

Resultado:

```text
+-------------+-------------------------------+-------------+-----------------------+-------------+--------------+----------+
| codigo_qr   | nome                          | categoria   | localizacao           | stock_atual | stock_minimo | em_falta |
+-------------+-------------------------------+-------------+-----------------------+-------------+--------------+----------+
| ES-CAB-0107 | Cabo HDMI 2 m                 | Cabos       | Armazém C · Prat. 2   |           0 |           10 |       10 |
| ES-RED-0013 | Access Point Wi-Fi 6          | Redes       | Armazém A · Prat. 2   |           2 |            4 |        2 |
| ES-ALM-0003 | Central de alarme 8 zonas     | Alarmes     | Armazém B · Prat. 2   |           3 |            5 |        2 |
| ES-AUT-0010 | Fechadura eletrónica          | Automação   | Armazém B · Prat. 1   |           1 |            2 |        1 |
| ES-ENE-0001 | Painel solar 20 W             | Energia     | Armazém A · Prat. 2   |           0 |            0 |        0 |
| ES-CAB-0131 | Terminal de crimpagem (caixa) | Cabos       | Armazém C · Prat. 2   |           5 |            5 |        0 |
+-------------+-------------------------------+-------------+-----------------------+-------------+--------------+----------+
```


### A3. Número de artigos e unidades em stock por categoria (left join: categorias vazias aparecem com 0)

```sql
select c.cat_nome as categoria, count(v.id) as artigos, coalesce(sum(v.stock_atual), 0) as unidades_em_stock
from categoria c
left join v_artigo v on v.categoria_id = c.cat_id and v.ativo = 1
group by c.cat_id, c.cat_nome
order by unidades_em_stock desc;
```

Resultado:

```text
+-------------+---------+-------------------+
| categoria   | artigos | unidades_em_stock |
+-------------+---------+-------------------+
| Cabos       |       6 |                79 |
| Sensores    |       5 |                41 |
| Automação   |       3 |                29 |
| Alarmes     |       3 |                26 |
| Câmaras     |       4 |                25 |
| Redes       |       4 |                20 |
| Energia     |       1 |                 0 |
+-------------+---------+-------------------+
```


### B1. Ficha de um artigo a partir do código lido no QR Code

```sql
select * from v_artigo where codigo_qr = 'ES-CAB-0107';
```

Resultado:

```text
+----+-------------+---------------+------------+---------+-------------+--------------+-------+--------------+-----------+---------+----------------+-----------------------+-----------+
| id | codigo_qr   | nome          | fornecedor | unidade | stock_atual | stock_minimo | ativo | categoria_id | categoria | prefixo | localizacao_id | localizacao           | estado    |
+----+-------------+---------------+------------+---------+-------------+--------------+-------+--------------+-----------+---------+----------------+-----------------------+-----------+
|  1 | ES-CAB-0107 | Cabo HDMI 2 m | CaboNet    | un      |           0 |           10 |     1 |            3 | Cabos     | CAB     |              7 | Armazém C · Prat. 2   | sem_stock |
+----+-------------+---------------+------------+---------+-------------+--------------+-------+--------------+-----------+---------+----------------+-----------------------+-----------+
```


### B2. Pesquisa de artigos por texto e categoria (ecrã Artigos)

```sql
select codigo_qr, nome, categoria, stock_atual
from v_artigo
where ativo = 1 and categoria = 'Redes' and (nome like '%switch%' or codigo_qr like '%switch%');
```

Resultado:

```text
+-------------+---------------------+-----------+-------------+
| codigo_qr   | nome                | categoria | stock_atual |
+-------------+---------------------+-----------+-------------+
| ES-RED-0009 | Switch PoE 8 portas | Redes     |           7 |
+-------------+---------------------+-----------+-------------+
```


### C1. Histórico dos últimos 7 dias, mais recente primeiro (ecrã Histórico)

```sql
select data_hora, tipo, quantidade, artigo, utilizador, destino_origem
from v_movimento
where data_hora >= date_sub(now(), interval 7 day)
order by data_hora desc, id desc;
```

Resultado:

```text
+---------------------+---------+------------+-------------------------------------+--------------+----------------------------+
| data_hora           | tipo    | quantidade | artigo                              | utilizador   | destino_origem             |
+---------------------+---------+------------+-------------------------------------+--------------+----------------------------+
| 2026-12-12 03:10:00 | saida   |          5 | Cabo HDMI 2 m                       | Marta Costa  | Instalação Cliente X       |
| 2026-12-12 03:09:00 | entrada |          5 | Cabo HDMI 2 m                       | Marta Costa  | CaboNet                    |
| 2026-12-11 10:28:00 | saida   |          2 | Fechadura eletrónica                | Rui Almeida  | Hotel Sol Algarve          |
| 2026-12-11 10:25:00 | saida   |          2 | Patch panel 24 portas               | Ana Ferreira | Escritório Lagos           |
| 2026-12-11 10:24:00 | saida   |          4 | Access Point Wi-Fi 6                | Rui Almeida  | Escritório Lagos           |
| 2026-12-11 10:21:00 | saida   |          8 | Bateria 12V 7Ah                     | Rui Almeida  | Manutenção Faro            |
| 2026-12-11 10:19:00 | saida   |          5 | Central de alarme 8 zonas           | Tiago Lopes  | Loja Centro Comercial Faro |
| 2026-12-11 10:17:00 | saida   |          1 | Cabo de alimentação 2×0,75 100 m    | Ana Ferreira | Clínica Vida Algarve       |
| 2026-12-11 10:16:00 | saida   |          8 | Cabo HDMI 2 m                       | Rui Almeida  | Instalação Cliente X       |
| 2026-12-11 10:15:00 | saida   |          3 | Bobine cabo UTP Cat6 305 m          | Ana Ferreira | Escritório Lagos           |
| 2026-12-08 10:06:00 | entrada |          7 | Bobine cabo UTP Cat6 305 m          | Marta Costa  | CaboNet                    |
| 2026-12-06 12:34:00 | saida   |          1 | Cabo HDMI 2 m                       | Tiago Lopes  | Loja Centro Comercial Faro |
| 2026-12-06 09:25:00 | saida   |          1 | Cabo HDMI 2 m                       | Ana Ferreira | Clínica Vida Algarve       |
+---------------------+---------+------------+-------------------------------------+--------------+----------------------------+
```


### C2. Que funcionário registou mais saídas nos últimos 30 dias

```sql
select u.uti_nome as funcionario, count(*) as saidas, sum(s.sai_quantidade) as unidades
from saida s
join funcionario f on f.fun_id = s.sai_fun_id
join utilizador u  on u.uti_id = f.fun_uti_id
where s.sai_data >= date_sub(now(), interval 30 day)
group by f.fun_id, u.uti_nome
order by unidades desc;
```

Resultado:

```text
+------------------+--------+----------+
| funcionario      | saidas | unidades |
+------------------+--------+----------+
| Marta Costa      |      7 |       29 |
| Ana Ferreira     |      8 |       27 |
| Rui Almeida      |      4 |       22 |
| Tiago Lopes      |      5 |       14 |
| Alcides Sequeira |      2 |       10 |
| Vladmir Benoliel |      1 |        3 |
+------------------+--------+----------+
```


### C3. Para que clientes foi o material: unidades entregues por cliente (todos os clientes, mesmo sem saídas)

```sql
select u.uti_nome as cliente, count(s.sai_id) as saidas, coalesce(sum(s.sai_quantidade), 0) as unidades
from cliente c
join utilizador u on u.uti_id = c.cli_uti_id
left join saida s on s.sai_cli_id = c.cli_id
group by c.cli_id, u.uti_nome
order by unidades desc;
```

Resultado:

```text
+------------------------------+--------+----------+
| cliente                      | saidas | unidades |
+------------------------------+--------+----------+
| Instalação Cliente X         |     17 |       52 |
| Loja Centro Comercial Faro   |     13 |       51 |
| Manutenção Faro              |     14 |       49 |
| Escritório Lagos             |      9 |       40 |
| Hotel Sol Algarve            |     10 |       33 |
| Clínica Vida Algarve         |     12 |       29 |
| Escola Secundária de Tavira  |      0 |        0 |
+------------------------------+--------+----------+
```


### C4. Entradas de cada fornecedor: quantas entradas, unidades e data da última (inclui quem nunca forneceu)

```sql
select u.uti_nome as fornecedor, count(e.ent_id) as entradas,
       coalesce(sum(e.ent_quantidade), 0) as unidades, max(e.ent_data) as ultima_entrada
from fornecedor f
join utilizador u on u.uti_id = f.forn_uti_id
left join entrada e on e.ent_forn_id = f.forn_id
group by f.forn_id, u.uti_nome
order by unidades desc;
```

Resultado:

```text
+---------------------+----------+----------+---------------------+
| fornecedor          | entradas | unidades | ultima_entrada      |
+---------------------+----------+----------+---------------------+
| SecureTech          |       10 |      145 | 2026-11-30 11:00:00 |
| Nova Vision         |       13 |      139 | 2026-11-22 10:15:00 |
| CaboNet             |       10 |      128 | 2026-12-12 03:09:00 |
| NetPro              |        7 |       67 | 2026-11-20 09:30:00 |
| ElectroMax Portugal |        0 |        0 | NULL                |
+---------------------+----------+----------+---------------------+
```


### C5. Detalhe das entradas de um fornecedor: que artigos vieram, quando e quem registou

```sql
select e.ent_data, a.art_codigo, a.art_nome, e.ent_quantidade, uf.uti_nome as registado_por
from entrada e
join fornecedor f   on f.forn_id = e.ent_forn_id
join utilizador u   on u.uti_id = f.forn_uti_id
join artigo a       on a.art_id = e.ent_art_id
join funcionario fu on fu.fun_id = e.ent_fun_id
join utilizador uf  on uf.uti_id = fu.fun_uti_id
where u.uti_nome = 'CaboNet'
order by e.ent_data desc;
```

Resultado:

```text
+---------------------+-------------+-------------------------------------+----------------+--------------------+
| ent_data            | art_codigo  | art_nome                            | ent_quantidade | registado_por      |
+---------------------+-------------+-------------------------------------+----------------+--------------------+
| 2026-12-12 03:09:00 | ES-CAB-0107 | Cabo HDMI 2 m                       |              5 | Marta Costa        |
| 2026-12-08 10:06:00 | ES-CAB-0101 | Bobine cabo UTP Cat6 305 m          |              7 | Marta Costa        |
| 2026-12-02 14:30:00 | ES-CAB-0131 | Terminal de crimpagem (caixa)       |              5 | Vladmir Benoliel   |
| 2026-11-07 09:30:00 | ES-CAB-0112 | Cabo de alimentação 2×0,75 100 m    |              3 | Ana Ferreira       |
| 2026-10-28 09:00:00 | ES-CAM-0070 | Câmara Bullet 2MP (descontinuada)   |             12 | Dorivaldo Domingos |
| 2026-10-13 09:40:00 | ES-CAB-0101 | Bobine cabo UTP Cat6 305 m          |              4 | Sofia Rocha        |
| 2026-09-23 08:00:00 | ES-CAB-0126 | Conector RJ45 Cat6 (caixa 100)      |             12 | Dorivaldo Domingos |
| 2026-09-23 08:00:00 | ES-CAB-0107 | Cabo HDMI 2 m                       |             77 | Dorivaldo Domingos |
| 2026-09-23 08:00:00 | ES-CAB-0101 | Bobine cabo UTP Cat6 305 m          |              1 | Dorivaldo Domingos |
| 2026-09-23 08:00:00 | ES-CAB-0112 | Cabo de alimentação 2×0,75 100 m    |              2 | Dorivaldo Domingos |
+---------------------+-------------+-------------------------------------+----------------+--------------------+
```


### C6. Artigos sem qualquer saída nos últimos 30 dias (stock parado)

```sql
select v.codigo_qr, v.nome, v.stock_atual
from v_artigo v
where v.ativo = 1
  and not exists (select 1 from saida s
                  where s.sai_art_id = v.id and s.sai_data >= date_sub(now(), interval 30 day))
order by v.stock_atual desc;
```

Resultado:

```text
+-------------+--------------------------------------+-------------+
| codigo_qr   | nome                                 | stock_atual |
+-------------+--------------------------------------+-------------+
| ES-CAB-0130 | Fita isoladora 20 m                  |          50 |
| ES-AUT-0002 | Relé inteligente Wi-Fi               |          18 |
| ES-CAB-0126 | Conector RJ45 Cat6 (caixa 100)       |          12 |
| ES-SEN-0007 | Detetor de fumo ótico                |          11 |
| ES-AUT-0005 | Tomada inteligente                   |          10 |
| ES-ALM-0006 | Teclado de alarme                    |           8 |
| ES-CAM-0051 | Câmara IP Turret 8MP                 |           7 |
| ES-SEN-0021 | Sensor de temperatura e humidade IoT |           7 |
| ES-CAM-0042 | Câmara IP Dome 4MP                   |           6 |
| ES-RED-0004 | Router 5G                            |           6 |
| ES-CAB-0131 | Terminal de crimpagem (caixa)        |           5 |
| ES-SEN-0019 | Sensor de inundação                  |           5 |
| ES-SEN-0023 | Sirene interior 110 dB               |           4 |
| ES-CAM-0060 | Câmara PTZ 2MP 25x                   |           3 |
| ES-ENE-0001 | Painel solar 20 W                    |           0 |
+-------------+--------------------------------------+-------------+
```


### C7. Ficha dos funcionários (dados pessoais, cargo, perfil e estado da conta)

```sql
select id, nome, nif, email, telefone, morada, cargo, perfil, ativo from v_funcionario order by id;
```

Resultado:

```text
+----+--------------------+-----------+------------------------------------+----------+-----------------------------+-----------------------------------------+----------+-------+
| id | nome               | nif       | email                              | telefone | morada                      | cargo                                   | perfil   | ativo |
+----+--------------------+-----------+------------------------------------+----------+-----------------------------+-----------------------------------------+----------+-------+
|  1 | Dorivaldo Domingos | 213243547 | dorivaldo.domingos@electrosmart.pt | NULL     | Campus Empresarial, Algarve | Responsável de armazém                  | gestor   |     1 |
|  2 | Alcides Sequeira   | 223344559 | alcides.sequeira@electrosmart.pt   | NULL     | Campus Empresarial, Algarve | Operador de armazém                     | operador |     1 |
|  3 | Vladmir Benoliel   | 233445560 | vladmir.benoliel@electrosmart.pt   | NULL     | Campus Empresarial, Algarve | Operador de armazém                     | operador |     1 |
|  4 | Ana Ferreira       | 243546572 | ana.ferreira@electrosmart.pt       | NULL     | Campus Empresarial, Algarve | Técnica de instalação                   | operador |     1 |
|  5 | Marta Costa        | 253647584 | marta.costa@electrosmart.pt        | NULL     | Campus Empresarial, Algarve | Técnica de redes                        | operador |     1 |
|  6 | Rui Almeida        | 263748596 | rui.almeida@electrosmart.pt        | NULL     | Campus Empresarial, Algarve | Técnico de segurança                    | operador |     1 |
|  7 | Tiago Lopes        | 273849514 | tiago.lopes@electrosmart.pt        | NULL     | Campus Empresarial, Algarve | Operador de logística                   | operador |     1 |
|  8 | Sofia Rocha        | 296543210 | sofia.rocha@electrosmart.pt        | NULL     | Campus Empresarial, Algarve | Operadora de armazém (saiu da empresa)  | operador |     0 |
+----+--------------------+-----------+------------------------------------+----------+-----------------------------+-----------------------------------------+----------+-------+
```


### C8. Trabalho de cada funcionário: entradas e saídas que registou (inclui quem não registou nada)

```sql
select u.uti_nome as funcionario, f.fun_cargo as cargo,
       (select count(*) from entrada e where e.ent_fun_id = f.fun_id) as entradas,
       (select count(*) from saida s where s.sai_fun_id = f.fun_id) as saidas
from funcionario f
join utilizador u on u.uti_id = f.fun_uti_id
order by saidas desc, entradas desc;
```

Resultado:

```text
+--------------------+-----------------------------------------+----------+--------+
| funcionario        | cargo                                   | entradas | saidas |
+--------------------+-----------------------------------------+----------+--------+
| Ana Ferreira       | Técnica de instalação                   |        2 |     17 |
| Tiago Lopes        | Operador de logística                   |        2 |     16 |
| Marta Costa        | Técnica de redes                        |        7 |     13 |
| Rui Almeida        | Técnico de segurança                    |        2 |     12 |
| Vladmir Benoliel   | Operador de armazém                     |        1 |      9 |
| Alcides Sequeira   | Operador de armazém                     |        1 |      6 |
| Sofia Rocha        | Operadora de armazém (saiu da empresa)  |        1 |      2 |
| Dorivaldo Domingos | Responsável de armazém                  |       24 |      0 |
+--------------------+-----------------------------------------+----------+--------+
```


### C9. Utilizadores e o papel de cada um: todo cliente é utilizador, mas nem todo utilizador é cliente

```sql
select u.uti_nome as utilizador,
       case when f.fun_id is not null then 'funcionário'
            when c.cli_id is not null then 'cliente'
            when fo.forn_id is not null then 'fornecedor'
            else 'só contacto' end as papel
from utilizador u
left join funcionario f on f.fun_uti_id = u.uti_id
left join cliente c     on c.cli_uti_id = u.uti_id
left join fornecedor fo on fo.forn_uti_id = u.uti_id
order by papel, u.uti_nome;
```

Resultado:

```text
+------------------------------+--------------+
| utilizador                   | papel        |
+------------------------------+--------------+
| Clínica Vida Algarve         | cliente      |
| Escola Secundária de Tavira  | cliente      |
| Escritório Lagos             | cliente      |
| Hotel Sol Algarve            | cliente      |
| Instalação Cliente X         | cliente      |
| Loja Centro Comercial Faro   | cliente      |
| Manutenção Faro              | cliente      |
| CaboNet                      | fornecedor   |
| ElectroMax Portugal          | fornecedor   |
| NetPro                       | fornecedor   |
| Nova Vision                  | fornecedor   |
| SecureTech                   | fornecedor   |
| Alcides Sequeira             | funcionário  |
| Ana Ferreira                 | funcionário  |
| Dorivaldo Domingos           | funcionário  |
| Marta Costa                  | funcionário  |
| Rui Almeida                  | funcionário  |
| Sofia Rocha                  | funcionário  |
… (primeiras linhas)
```


### C10. Utilizadores que NÃO são clientes

```sql
select u.uti_nome
from utilizador u
where not exists (select 1 from cliente c where c.cli_uti_id = u.uti_id)
order by u.uti_nome;
```

Resultado:

```text
+---------------------+
| uti_nome            |
+---------------------+
| Alcides Sequeira    |
| Ana Ferreira        |
| CaboNet             |
| Dorivaldo Domingos  |
| ElectroMax Portugal |
| Marta Costa         |
| NetPro              |
| Nova Vision         |
| Paulo Mendes        |
| Rui Almeida         |
| SecureTech          |
| Sofia Rocha         |
| Tiago Lopes         |
| Vladmir Benoliel    |
+---------------------+
```


### D1. Artigos mais vendidos (o primeiro é o que teve mais unidades saídas)

```sql
select codigo_qr, artigo, unidades_vendidas, numero_saidas
from v_ranking_vendidos
limit 10;
```

Resultado:

```text
+-------------+------------------------------------+-------------------+---------------+
| codigo_qr   | artigo                             | unidades_vendidas | numero_saidas |
+-------------+------------------------------------+-------------------+---------------+
| ES-CAB-0107 | Cabo HDMI 2 m                      |                82 |            12 |
| ES-ALM-0003 | Central de alarme 8 zonas          |                34 |             9 |
| ES-ALM-0012 | Bateria 12V 7Ah                    |                32 |             9 |
| ES-RED-0013 | Access Point Wi-Fi 6               |                31 |             9 |
| ES-SEN-0011 | Sensor de porta magnético          |                19 |             8 |
| ES-CAM-0015 | Câmara IP Bullet 4MP               |                16 |             8 |
| ES-RED-0009 | Switch PoE 8 portas                |                14 |             7 |
| ES-AUT-0010 | Fechadura eletrónica               |                12 |             8 |
| ES-CAM-0070 | Câmara Bullet 2MP (descontinuada)  |                 7 |             1 |
| ES-CAB-0101 | Bobine cabo UTP Cat6 305 m         |                 4 |             2 |
+-------------+------------------------------------+-------------------+---------------+
```


### D2. Mais vendidos dentro de cada categoria

```sql
select categoria, codigo_qr, artigo, unidades_vendidas
from v_ranking_vendidos_categoria;
```

Resultado:

```text
+-------------+-------------+-------------------------------------+-------------------+
| categoria   | codigo_qr   | artigo                              | unidades_vendidas |
+-------------+-------------+-------------------------------------+-------------------+
| Alarmes     | ES-ALM-0003 | Central de alarme 8 zonas           |                34 |
| Alarmes     | ES-ALM-0012 | Bateria 12V 7Ah                     |                32 |
| Automação   | ES-AUT-0010 | Fechadura eletrónica                |                12 |
| Cabos       | ES-CAB-0107 | Cabo HDMI 2 m                       |                82 |
| Cabos       | ES-CAB-0101 | Bobine cabo UTP Cat6 305 m          |                 4 |
| Cabos       | ES-CAB-0112 | Cabo de alimentação 2×0,75 100 m    |                 1 |
| Câmaras     | ES-CAM-0015 | Câmara IP Bullet 4MP                |                16 |
| Câmaras     | ES-CAM-0070 | Câmara Bullet 2MP (descontinuada)   |                 7 |
| Redes       | ES-RED-0013 | Access Point Wi-Fi 6                |                31 |
| Redes       | ES-RED-0009 | Switch PoE 8 portas                 |                14 |
| Redes       | ES-RED-0017 | Patch panel 24 portas               |                 2 |
| Sensores    | ES-SEN-0011 | Sensor de porta magnético           |                19 |
+-------------+-------------+-------------------------------------+-------------------+
```


### E1. Consumo semanal de um artigo

```sql
select a.art_codigo, a.art_nome, cs.semana, cs.total_saidas
from v_consumo_semanal cs
join artigo a on a.art_id = cs.artigo_id
where a.art_codigo = 'ES-CAB-0107'
order by cs.semana;
```

Resultado:

```text
+-------------+---------------+--------+--------------+
| art_codigo  | art_nome      | semana | total_saidas |
+-------------+---------------+--------+--------------+
| ES-CAB-0107 | Cabo HDMI 2 m | 202641 |           10 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202642 |            4 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202643 |            9 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202644 |            5 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202645 |           10 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202646 |           11 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202647 |           10 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202648 |            8 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202649 |            2 |
| ES-CAB-0107 | Cabo HDMI 2 m | 202650 |           13 |
+-------------+---------------+--------+--------------+
```


### E2. Média e desvio padrão do consumo semanal (só artigos com 4 ou mais semanas de saídas)

```sql
select a.art_codigo, a.art_nome, count(*) as semanas_com_saidas,
       round(avg(cs.total_saidas), 2) as media_semanal,
       round(stddev_pop(cs.total_saidas), 2) as desvio_padrao,
       a.art_stock_minimo
from v_consumo_semanal cs
join artigo a on a.art_id = cs.artigo_id
group by a.art_id, a.art_codigo, a.art_nome, a.art_stock_minimo
having semanas_com_saidas >= 4
order by media_semanal desc;
```

Resultado:

```text
+-------------+----------------------------+--------------------+---------------+---------------+------------------+
| art_codigo  | art_nome                   | semanas_com_saidas | media_semanal | desvio_padrao | art_stock_minimo |
+-------------+----------------------------+--------------------+---------------+---------------+------------------+
| ES-CAB-0107 | Cabo HDMI 2 m              |                 10 |          8.20 |          3.28 |               10 |
| ES-ALM-0003 | Central de alarme 8 zonas  |                  9 |          3.78 |          0.92 |                5 |
| ES-ALM-0012 | Bateria 12V 7Ah            |                  9 |          3.56 |          1.71 |                6 |
| ES-RED-0013 | Access Point Wi-Fi 6       |                  9 |          3.44 |          1.17 |                4 |
| ES-SEN-0011 | Sensor de porta magnético  |                  8 |          2.38 |          0.99 |                5 |
| ES-RED-0009 | Switch PoE 8 portas        |                  7 |          2.00 |          0.76 |                3 |
| ES-CAM-0015 | Câmara IP Bullet 4MP       |                  8 |          2.00 |          0.71 |                4 |
| ES-AUT-0010 | Fechadura eletrónica       |                  8 |          1.50 |          0.50 |                2 |
+-------------+----------------------------+--------------------+---------------+---------------+------------------+
```


### F1. Cobertura de stock: quantas semanas o stock atual aguenta ao ritmo médio de saídas

```sql
create temporary table tmp_media_semanal as
select artigo_id, avg(total_saidas) as media_semanal
from v_consumo_semanal
group by artigo_id;

select v.codigo_qr, v.nome, v.stock_atual,
       round(t.media_semanal, 1) as saidas_por_semana,
       round(v.stock_atual / t.media_semanal, 1) as semanas_de_cobertura
from v_artigo v
join tmp_media_semanal t on t.artigo_id = v.id
where v.ativo = 1
order by semanas_de_cobertura, v.nome;

drop temporary table tmp_media_semanal;
```

Resultado:

```text
+-------------+-------------------------------------+-------------+-------------------+----------------------+
| codigo_qr   | nome                                | stock_atual | saidas_por_semana | semanas_de_cobertura |
+-------------+-------------------------------------+-------------+-------------------+----------------------+
| ES-CAB-0107 | Cabo HDMI 2 m                       |           0 |               8.2 |                  0.0 |
| ES-RED-0013 | Access Point Wi-Fi 6                |           2 |               3.4 |                  0.6 |
| ES-AUT-0010 | Fechadura eletrónica                |           1 |               1.5 |                  0.7 |
| ES-ALM-0003 | Central de alarme 8 zonas           |           3 |               3.8 |                  0.8 |
| ES-RED-0017 | Patch panel 24 portas               |           5 |               2.0 |                  2.5 |
| ES-RED-0009 | Switch PoE 8 portas                 |           7 |               2.0 |                  3.5 |
| ES-CAB-0101 | Bobine cabo UTP Cat6 305 m          |           8 |               2.0 |                  4.0 |
| ES-CAB-0112 | Cabo de alimentação 2×0,75 100 m    |           4 |               1.0 |                  4.0 |
| ES-ALM-0012 | Bateria 12V 7Ah                     |          15 |               3.6 |                  4.2 |
| ES-CAM-0015 | Câmara IP Bullet 4MP                |           9 |               2.0 |                  4.5 |
| ES-SEN-0011 | Sensor de porta magnético           |          14 |               2.4 |                  5.9 |
+-------------+-------------------------------------+-------------+-------------------+----------------------+
```


## 5.3 Tabelas temporárias

A pesquisa **F1** usa `create temporary table` para guardar um resultado intermédio (a média semanal de saídas) que depois se consulta e combina. A tabela existe só durante a ligação e apaga-se no fim com `DROP TEMPORARY TABLE`.

O MySQL **não permite que uma vista leia uma tabela temporária**. Por isso as vistas do capítulo 5.1 usam subconsultas (tabelas derivadas) e as tabelas temporárias ficam nas pesquisas.


# 6. Conclusão

A base de dados ficou com 10 tabelas no estilo das aulas, com `utilizador` como entidade geral (todo cliente é utilizador, mas nem todo utilizador é cliente), fornecedores e clientes como entidades externas, movimentos separados em `entrada` e `saida`, stock calculado por vistas simples e rankings dos mais vendidos. As regras de escrita (quantidade válida, stock suficiente, cliente ou fornecedor existente) são aplicadas pela API numa transação, o que torna a base de dados mais simples de explicar e manteve o contrato da aplicação igual. Os scripts .txt, o `create.sql`, o `populate.sql` e o `queries.sql` estão em `database/`.