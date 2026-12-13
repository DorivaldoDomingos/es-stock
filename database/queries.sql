-- ES Stock · queries.sql
-- Pesquisas relevantes sobre o modelo. Cada uma pode ser executada à parte.
-- Secções: A) stock e alertas · B) pesquisas da app · C) movimentos, clientes e fornecedores ·
-- D) rankings · E) consumo semanal · F) tabelas temporárias · G) escrita (insert).
set names utf8mb4;
use es_stock;

-- A) STOCK E ALERTAS ----------------------------------------------------

-- A1. Stock atual de todos os artigos (entradas menos saídas)
select art_codigo, art_nome, total_entradas, total_saidas, stock_atual
from v_stock_atual
order by stock_atual;

-- A2. Artigos em alerta (sem stock ou no mínimo), do mais crítico para o menos crítico
select codigo_qr, nome, categoria, localizacao, stock_atual, stock_minimo, em_falta
from v_alerta
order by em_falta desc, nome;

-- A3. Número de artigos e unidades em stock por categoria (left join: categorias vazias aparecem com 0)
select c.cat_nome as categoria, count(v.id) as artigos, coalesce(sum(v.stock_atual), 0) as unidades_em_stock
from categoria c
left join v_artigo v on v.categoria_id = c.cat_id and v.ativo = 1
group by c.cat_id, c.cat_nome
order by unidades_em_stock desc;

-- B) PESQUISAS DA APLICAÇÃO -----------------------------------------------

-- B1. Ficha de um artigo a partir do código lido no QR Code
select * from v_artigo where codigo_qr = 'ES-CAB-0107';

-- B2. Pesquisa de artigos por texto e categoria (ecrã Artigos)
select codigo_qr, nome, categoria, stock_atual
from v_artigo
where ativo = 1 and categoria = 'Redes' and (nome like '%switch%' or codigo_qr like '%switch%');

-- C) MOVIMENTOS, FUNCIONÁRIOS, CLIENTES E FORNECEDORES ------------------------------------

-- C1. Histórico dos últimos 7 dias, mais recente primeiro (ecrã Histórico)
select data_hora, tipo, quantidade, artigo, utilizador, destino_origem
from v_movimento
where data_hora >= date_sub(now(), interval 7 day)
order by data_hora desc, id desc;

-- C2. Que funcionário registou mais saídas nos últimos 30 dias
select u.uti_nome as funcionario, count(*) as saidas, sum(s.sai_quantidade) as unidades
from saida s
join funcionario f on f.fun_id = s.sai_fun_id
join utilizador u  on u.uti_id = f.fun_uti_id
where s.sai_data >= date_sub(now(), interval 30 day)
group by f.fun_id, u.uti_nome
order by unidades desc;

-- C3. Para que clientes foi o material: unidades entregues por cliente (todos os clientes, mesmo sem saídas)
select u.uti_nome as cliente, count(s.sai_id) as saidas, coalesce(sum(s.sai_quantidade), 0) as unidades
from cliente c
join utilizador u on u.uti_id = c.cli_uti_id
left join saida s on s.sai_cli_id = c.cli_id
group by c.cli_id, u.uti_nome
order by unidades desc;

-- C4. Entradas de cada fornecedor: quantas entradas, unidades e data da última (inclui quem nunca forneceu)
select u.uti_nome as fornecedor, count(e.ent_id) as entradas,
       coalesce(sum(e.ent_quantidade), 0) as unidades, max(e.ent_data) as ultima_entrada
from fornecedor f
join utilizador u on u.uti_id = f.forn_uti_id
left join entrada e on e.ent_forn_id = f.forn_id
group by f.forn_id, u.uti_nome
order by unidades desc;

-- C5. Detalhe das entradas de um fornecedor: que artigos vieram, quando e quem registou
select e.ent_data, a.art_codigo, a.art_nome, e.ent_quantidade, uf.uti_nome as registado_por
from entrada e
join fornecedor f   on f.forn_id = e.ent_forn_id
join utilizador u   on u.uti_id = f.forn_uti_id
join artigo a       on a.art_id = e.ent_art_id
join funcionario fu on fu.fun_id = e.ent_fun_id
join utilizador uf  on uf.uti_id = fu.fun_uti_id
where u.uti_nome = 'CaboNet'
order by e.ent_data desc;

-- C6. Artigos sem qualquer saída nos últimos 30 dias (stock parado)
select v.codigo_qr, v.nome, v.stock_atual
from v_artigo v
where v.ativo = 1
  and not exists (select 1 from saida s
                  where s.sai_art_id = v.id and s.sai_data >= date_sub(now(), interval 30 day))
order by v.stock_atual desc;

-- C7. Ficha dos funcionários (dados pessoais, cargo, perfil e estado da conta)
select id, nome, nif, email, telefone, morada, cargo, perfil, ativo from v_funcionario order by id;

-- C8. Trabalho de cada funcionário: entradas e saídas que registou (inclui quem não registou nada)
select u.uti_nome as funcionario, f.fun_cargo as cargo,
       (select count(*) from entrada e where e.ent_fun_id = f.fun_id) as entradas,
       (select count(*) from saida s where s.sai_fun_id = f.fun_id) as saidas
from funcionario f
join utilizador u on u.uti_id = f.fun_uti_id
order by saidas desc, entradas desc;

-- C9. Utilizadores e o papel de cada um: todo cliente é utilizador, mas nem todo utilizador é cliente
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

-- C10. Utilizadores que NÃO são clientes
select u.uti_nome
from utilizador u
where not exists (select 1 from cliente c where c.cli_uti_id = u.uti_id)
order by u.uti_nome;

-- D) RANKINGS -----------------------------------------------------------------

-- D1. Artigos mais vendidos (o primeiro é o que teve mais unidades saídas)
select codigo_qr, artigo, unidades_vendidas, numero_saidas
from v_ranking_vendidos
limit 10;

-- D2. Mais vendidos dentro de cada categoria
select categoria, codigo_qr, artigo, unidades_vendidas
from v_ranking_vendidos_categoria;

-- E) CONSUMO SEMANAL (base da estatística / Monte Carlo) ---------------------------

-- E1. Consumo semanal de um artigo
select a.art_codigo, a.art_nome, cs.semana, cs.total_saidas
from v_consumo_semanal cs
join artigo a on a.art_id = cs.artigo_id
where a.art_codigo = 'ES-CAB-0107'
order by cs.semana;

-- E2. Média e desvio padrão do consumo semanal (só artigos com 4 ou mais semanas de saídas)
select a.art_codigo, a.art_nome, count(*) as semanas_com_saidas,
       round(avg(cs.total_saidas), 2) as media_semanal,
       round(stddev_pop(cs.total_saidas), 2) as desvio_padrao,
       a.art_stock_minimo
from v_consumo_semanal cs
join artigo a on a.art_id = cs.artigo_id
group by a.art_id, a.art_codigo, a.art_nome, a.art_stock_minimo
having semanas_com_saidas >= 4
order by media_semanal desc;

-- F) TABELAS TEMPORÁRIAS --------------------------------------------------------
-- Guardam um resultado intermédio que depois se consulta. Existem só durante a ligação.

-- F1. Cobertura de stock: quantas semanas o stock atual aguenta ao ritmo médio de saídas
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

-- G) ESCRITA ------------------------------------------------------------------------
-- A API faz isto dentro de uma transação, depois de confirmar que há stock suficiente.

-- G1. Registar uma saída para um cliente
-- insert into saida (sai_quantidade, sai_art_id, sai_cli_id, sai_fun_id)
-- values (3, (select art_id from artigo where art_codigo = 'ES-SEN-0023'), 2, 1);

-- G2. Registar uma entrada vinda de um fornecedor
-- insert into entrada (ent_quantidade, ent_art_id, ent_forn_id, ent_fun_id)
-- values (20, (select art_id from artigo where art_codigo = 'ES-CAB-0107'), 1, 1);
