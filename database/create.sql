set names utf8mb4;
-- ES Stock · create.sql (gerado a partir dos ficheiros .txt desta pasta, por ordem)
-- Estilo das aulas: uma tabela por script, prefixo curto em todas as colunas
-- (per_, uti_, fun_, cat_, loc_, art_, forn_, cli_, ent_, sai_), chaves estrangeiras no fim.

drop database if exists es_stock;
create database es_stock character set utf8mb4 collate utf8mb4_unicode_ci;
use es_stock;
-- 01 · PERFIL: o nível de acesso de um funcionário (operador ou gestor)
create table perfil (
					per_id int not null auto_increment,				# identificador (perfil)
					per_nome varchar(20) not null, 			# nome do perfil: operador ou gestor
					primary key (per_id)
);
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
-- 04 · CATEGORIA: família do material (Redes, Cabos, ...)
create table categoria (
					cat_id int not null auto_increment,				# identificador (categoria)
					cat_nome varchar(40) not null, 			# nome da categoria
					cat_prefixo char(3) not null, 			# 3 letras que entram no código do artigo (ES-CAB-0001)
					primary key (cat_id),
					unique (cat_prefixo)
);
-- 05 · LOCALIZACAO: onde o material está no armazém
create table localizacao (
					loc_id int not null auto_increment,				# identificador (localização)
					loc_zona varchar(30) not null, 			# zona do armazém (Armazém A, B, C)
					loc_prateleira varchar(30) not null, 	# prateleira dentro da zona
					primary key (loc_id)
);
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
-- 07 · FORNECEDOR: utilizador externo que fornece o material (entradas)
create table fornecedor (
					forn_id int not null auto_increment, 	# identificador (fornecedor)
					forn_uti_id int not null, 				# FK para o utilizador (nome, NIF, contactos)
					primary key (forn_id),
					unique (forn_uti_id)
);
-- 08 · CLIENTE: utilizador externo a quem o material é entregue (saídas)
create table cliente (
					cli_id int not null auto_increment, 	# identificador (cliente)
					cli_uti_id int not null, 				# FK para o utilizador (nome, NIF, contactos)
					primary key (cli_id),
					unique (cli_uti_id)
);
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
-- 12 · VISTAS. O stock atual calcula-se aqui (entradas menos saídas), não numa coluna.
-- A ordem conta: v_stock_atual -> v_artigo -> v_alerta; as outras são independentes.

-- Stock atual de cada artigo = total das entradas - total das saídas.
-- Os totais são calculados à parte (um por tabela) e juntados ao artigo com LEFT JOIN,
-- para um artigo sem entradas ou sem saídas aparecer na mesma (com 0).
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
create view v_alerta as
select id, codigo_qr, nome, categoria, localizacao, stock_atual, stock_minimo,
       stock_minimo - stock_atual as em_falta
from v_artigo
where ativo = 1 and stock_atual <= stock_minimo;

-- Todos os movimentos numa só lista (entradas e saídas). A coluna ordem desempata movimentos
-- do mesmo segundo: a entrada conta como mais recente que a saída. O tipo não é uma coluna guardada:
-- é escrito aqui conforme a tabela de onde o movimento vem.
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
create view v_consumo_semanal as
select sai_art_id as artigo_id,
       yearweek(sai_data, 3) as semana,
       cast(sum(sai_quantidade) as signed) as total_saidas
from saida
group by sai_art_id, yearweek(sai_data, 3);

-- Artigos mais vendidos: o primeiro é o que teve mais unidades saídas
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
