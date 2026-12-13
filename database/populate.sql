-- ES Stock · populate.sql
-- Dados fictícios (empresas, pessoas e movimentos inventados). Executar depois do create.sql.
-- Palavra-passe de todos os funcionários de teste: EsStock2026!
-- As datas dos movimentos são relativas ao dia em que o script é executado (curdate).
-- Estilo das aulas: um insert por linha, primeiro as tabelas que ninguém referencia.
--
-- CONJUNTO DE TESTE: os dados incluem de propósito casos de todos os tipos, para se poder
-- responder a qualquer pergunta sobre a base de dados:
--   * utilizadores que não são clientes (funcionários, fornecedores e um simples contacto)
--   * um fornecedor sem entradas e um cliente sem saídas (left join / not exists)
--   * um funcionário inativo com histórico, e um artigo inativo com stock
--   * artigos sem stock, abaixo do mínimo, exatamente no mínimo e sem nenhum movimento
--   * artigos sem saídas há mais de 30 dias (stock parado) e artigos muito vendidos (rankings)
--   * uma categoria e uma localização sem artigos

set names utf8mb4;
use es_stock;

-- 1. perfil
insert into perfil (per_nome) values ('operador');
insert into perfil (per_nome) values ('gestor');

-- 2. utilizador (1 a 7 funcionários, 8 a 13 clientes, 14 a 17 fornecedores, 18 a 21 extras)
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Dorivaldo Domingos', '213243547', 'dorivaldo.domingos@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Alcides Sequeira', '223344559', 'alcides.sequeira@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Vladmir Benoliel', '233445560', 'vladmir.benoliel@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Ana Ferreira', '243546572', 'ana.ferreira@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Marta Costa', '253647584', 'marta.costa@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Rui Almeida', '263748596', 'rui.almeida@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Tiago Lopes', '273849514', 'tiago.lopes@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Instalação Cliente X', '571829317', 'obras@clientex.example', '289 000 101', 'Estrada da Penha 14, Faro', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Hotel Sol Algarve', '581921038', 'compras@hotelsolalgarve.example', '289 000 102', 'Avenida dos Descobrimentos 22, Albufeira', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Escritório Lagos', '591102110', 'geral@escritoriolagos.example', '289 000 103', 'Rua do Comércio 8, Lagos', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Manutenção Faro', '510111211', 'oficina@manutencaofaro.example', '289 000 104', 'Zona Industrial, Lote 5, Faro', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Loja Centro Comercial Faro', '511112211', 'loja@centrocomercialfaro.example', '289 000 105', 'Praça da Alagoa 3, Faro', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Clínica Vida Algarve', '512113211', 'administracao@clinicavida.example', '289 000 106', 'Rua das Flores 41, Portimão', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('CaboNet', '513114211', 'vendas@cabonet.example', '210 000 201', 'Parque Empresarial, Lote 9, Lisboa', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Nova Vision', '514115211', 'encomendas@novavision.example', '210 000 202', 'Rua do Porto 17, Porto', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('NetPro', '515116211', 'comercial@netpro.example', '210 000 203', 'Avenida da Liberdade 60, Aveiro', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('SecureTech', '516117211', 'pedidos@securetech.example', '210 000 204', 'Rua da Fábrica 2, Braga', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('ElectroMax Portugal', '517118211', 'vendas@electromax.example', '210 000 205', 'Rua da Indústria 5, Setúbal', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Escola Secundária de Tavira', '600119211', 'direcao@estavira.example', '281 000 301', 'Rua da Escola 1, Tavira', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Paulo Mendes', '287654321', 'paulo.mendes@contacto.example', '912 000 401', 'Rua do Mercado 9, Faro', 1);
insert into utilizador (uti_nome, uti_nif, uti_email, uti_telefone, uti_morada, uti_ativo) values ('Sofia Rocha', '296543210', 'sofia.rocha@electrosmart.pt', NULL, 'Campus Empresarial, Algarve', 0);

-- 3. funcionario (uti_id 1 a 7 e 21; perfil 2 = gestor, 1 = operador; hash bcrypt de EsStock2026!)
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Responsável de armazém', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 1, 2);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Operador de armazém', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 2, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Operador de armazém', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 3, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Técnica de instalação', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 4, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Técnica de redes', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 5, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Técnico de segurança', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 6, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Operador de logística', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 7, 1);
insert into funcionario (fun_cargo, fun_password, fun_uti_id, fun_per_id) values ('Operadora de armazém (saiu da empresa)', '$2a$10$/XoFvQ4Av8tEQ8W2n.N4XOyro8M5VH3XHQTQPVZXceK18QjHMCAam', 21, 1);

-- 4. categoria (Energia ainda não tem artigos)
insert into categoria (cat_nome, cat_prefixo) values ('Alarmes', 'ALM');
insert into categoria (cat_nome, cat_prefixo) values ('Automação', 'AUT');
insert into categoria (cat_nome, cat_prefixo) values ('Cabos', 'CAB');
insert into categoria (cat_nome, cat_prefixo) values ('Câmaras', 'CAM');
insert into categoria (cat_nome, cat_prefixo) values ('Redes', 'RED');
insert into categoria (cat_nome, cat_prefixo) values ('Sensores', 'SEN');
insert into categoria (cat_nome, cat_prefixo) values ('Energia', 'ENE');

-- 5. localizacao (Armazém C, Prat. 3 ainda está vazia)
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém A', 'Prat. 1');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém A', 'Prat. 2');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém A', 'Prat. 3');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém B', 'Prat. 1');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém B', 'Prat. 2');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém C', 'Prat. 1');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém C', 'Prat. 2');
insert into localizacao (loc_zona, loc_prateleira) values ('Armazém C', 'Prat. 3');

-- 6. fornecedor (uti_id 14 a 17 e 18; o 5.º fornecedor ainda não tem entradas)
insert into fornecedor (forn_uti_id) values (14);
insert into fornecedor (forn_uti_id) values (15);
insert into fornecedor (forn_uti_id) values (16);
insert into fornecedor (forn_uti_id) values (17);
insert into fornecedor (forn_uti_id) values (18);

-- 7. cliente (uti_id 8 a 13 e 19; o 7.º cliente ainda não tem saídas)
insert into cliente (cli_uti_id) values (8);
insert into cliente (cli_uti_id) values (9);
insert into cliente (cli_uti_id) values (10);
insert into cliente (cli_uti_id) values (11);
insert into cliente (cli_uti_id) values (12);
insert into cliente (cli_uti_id) values (13);
insert into cliente (cli_uti_id) values (19);

-- 8. artigo (o stock não é inserido: resulta das entradas e das saídas)
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0107', 'Cabo HDMI 2 m', 10, 3, 7);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-AUT-0010', 'Fechadura eletrónica', 2, 2, 4);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-RED-0013', 'Access Point Wi-Fi 6', 4, 5, 2);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-ALM-0003', 'Central de alarme 8 zonas', 5, 1, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-ALM-0012', 'Bateria 12V 7Ah', 6, 1, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-ALM-0006', 'Teclado de alarme', 3, 1, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0101', 'Bobine cabo UTP Cat6 305 m', 3, 3, 6);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0112', 'Cabo de alimentação 2×0,75 100 m', 2, 3, 6);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0126', 'Conector RJ45 Cat6 (caixa 100)', 4, 3, 7);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAM-0015', 'Câmara IP Bullet 4MP', 4, 4, 1);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAM-0042', 'Câmara IP Dome 4MP', 5, 4, 1);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAM-0051', 'Câmara IP Turret 8MP', 3, 4, 1);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAM-0060', 'Câmara PTZ 2MP 25x', 2, 4, 3);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-RED-0004', 'Router 5G', 2, 5, 2);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-RED-0009', 'Switch PoE 8 portas', 3, 5, 2);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-RED-0017', 'Patch panel 24 portas', 2, 5, 3);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-AUT-0002', 'Relé inteligente Wi-Fi', 6, 2, 4);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-AUT-0005', 'Tomada inteligente', 4, 2, 4);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-SEN-0007', 'Detetor de fumo ótico', 4, 6, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-SEN-0011', 'Sensor de porta magnético', 5, 6, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-SEN-0019', 'Sensor de inundação', 3, 6, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-SEN-0021', 'Sensor de temperatura e humidade IoT', 3, 6, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-SEN-0023', 'Sirene interior 110 dB', 2, 6, 5);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_ativo, art_cat_id, art_loc_id) values ('ES-CAM-0070', 'Câmara Bullet 2MP (descontinuada)', 2, 0, 4, 1);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0130', 'Fita isoladora 20 m', 10, 3, 7);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-CAB-0131', 'Terminal de crimpagem (caixa)', 5, 3, 7);
insert into artigo (art_codigo, art_nome, art_stock_minimo, art_cat_id, art_loc_id) values ('ES-ENE-0001', 'Painel solar 20 W', 0, 7, 2);

-- 9. entrada (36 do inventário e reposições, mais as dos artigos e do funcionário de teste)
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (77, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 1, 1, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (9, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 2, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (27, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 3, 3, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (32, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 4, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (27, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 5, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (8, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 6, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (1, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 7, 1, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (2, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 8, 1, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (12, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 9, 1, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (15, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 10, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (1, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 11, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (7, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 12, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (3, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 13, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (1, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 14, 3, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (16, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 15, 3, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (7, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 16, 3, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (12, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 17, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (10, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 18, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 19, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (33, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 20, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 21, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (7, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 22, 2, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (4, timestamp(date_sub(curdate(), interval 80 day), '08:00:00'), 23, 4, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 50 day), '09:30:00'), 14, 3, 7);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (10, timestamp(date_sub(curdate(), interval 45 day), '09:30:00'), 10, 2, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 40 day), '09:30:00'), 4, 4, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 38 day), '09:30:00'), 15, 3, 4);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (3, timestamp(date_sub(curdate(), interval 35 day), '09:30:00'), 8, 1, 4);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (6, timestamp(date_sub(curdate(), interval 33 day), '09:30:00'), 17, 2, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (4, timestamp(date_sub(curdate(), interval 30 day), '09:30:00'), 2, 2, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 28 day), '09:30:00'), 11, 2, 6);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (6, timestamp(date_sub(curdate(), interval 26 day), '09:30:00'), 19, 4, 7);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (6, timestamp(date_sub(curdate(), interval 22 day), '09:30:00'), 3, 3, 6);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (20, timestamp(date_sub(curdate(), interval 12 day), '11:00:00'), 5, 4, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (7, timestamp(date_sub(curdate(), interval 4 day), '10:06:00'), 7, 1, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 0 day), '03:09:00'), 1, 1, 5);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (12, timestamp(date_sub(curdate(), interval 45 day), '09:00:00'), 24, 1, 1);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (50, timestamp(date_sub(curdate(), interval 20 day), '10:15:00'), 25, 2, 2);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (5, timestamp(date_sub(curdate(), interval 10 day), '14:30:00'), 26, 1, 3);
insert into entrada (ent_quantidade, ent_data, ent_art_id, ent_forn_id, ent_fun_id) values (4, timestamp(date_sub(curdate(), interval 60 day), '09:40:00'), 7, 1, 8);

-- 10. saida (73 entregues aos clientes, mais as dos artigos e do funcionário de teste)
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 68 DAY), '11:49:00'), 20, 4, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 67 DAY), '08:06:00'), 10, 2, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '12:17:00'), 3, 4, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '13:03:00'), 4, 5, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '14:52:00'), 5, 2, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (10, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 65 DAY), '15:33:00'), 1, 3, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 64 DAY), '13:36:00'), 15, 1, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 64 DAY), '14:45:00'), 2, 1, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 60 DAY), '08:02:00'), 15, 5, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 59 DAY), '11:30:00'), 4, 2, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 58 DAY), '08:52:00'), 5, 1, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 58 DAY), '09:39:00'), 1, 2, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 58 DAY), '11:02:00'), 3, 4, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 58 DAY), '15:45:00'), 10, 1, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 57 DAY), '11:12:00'), 20, 5, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 54 DAY), '13:11:00'), 15, 4, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 54 DAY), '14:09:00'), 2, 2, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 54 DAY), '15:02:00'), 20, 1, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (9, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 53 DAY), '15:49:00'), 1, 5, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 52 DAY), '11:44:00'), 3, 6, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 52 DAY), '12:58:00'), 10, 4, 2);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 51 DAY), '14:41:00'), 5, 4, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 50 DAY), '13:00:00'), 4, 5, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 47 DAY), '08:48:00'), 1, 1, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 47 DAY), '16:39:00'), 15, 4, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 46 DAY), '08:36:00'), 20, 6, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 46 DAY), '12:54:00'), 3, 4, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 46 DAY), '13:03:00'), 2, 3, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 46 DAY), '15:43:00'), 5, 3, 2);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 44 DAY), '12:23:00'), 4, 5, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 43 DAY), '16:18:00'), 10, 2, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 40 DAY), '08:35:00'), 2, 1, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (10, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 40 DAY), '14:03:00'), 1, 3, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 40 DAY), '16:56:00'), 20, 4, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 39 DAY), '08:03:00'), 10, 1, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 38 DAY), '15:30:00'), 15, 2, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 37 DAY), '09:51:00'), 4, 4, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 37 DAY), '12:23:00'), 3, 4, 2);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 36 DAY), '12:55:00'), 5, 1, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 33 DAY), '09:15:00'), 10, 5, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 33 DAY), '13:41:00'), 15, 6, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 33 DAY), '16:55:00'), 5, 5, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 32 DAY), '14:52:00'), 20, 6, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 31 DAY), '12:17:00'), 4, 1, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 31 DAY), '13:53:00'), 3, 6, 2);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 30 DAY), '13:28:00'), 2, 6, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (11, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 29 DAY), '11:01:00'), 1, 5, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (10, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 26 DAY), '08:59:00'), 1, 2, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 24 DAY), '10:39:00'), 10, 6, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 24 DAY), '11:34:00'), 4, 1, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 23 DAY), '08:25:00'), 3, 6, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 23 DAY), '10:31:00'), 5, 4, 3);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 23 DAY), '10:41:00'), 2, 6, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 23 DAY), '12:58:00'), 15, 5, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 22 DAY), '13:30:00'), 20, 5, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 19 DAY), '11:10:00'), 10, 1, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 19 DAY), '16:14:00'), 2, 1, 2);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 18 DAY), '13:51:00'), 20, 6, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 17 DAY), '10:50:00'), 4, 3, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 17 DAY), '12:05:00'), 5, 1, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (8, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 16 DAY), '12:59:00'), 1, 4, 2);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 15 DAY), '15:17:00'), 3, 3, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 6 DAY), '09:25:00'), 1, 6, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 6 DAY), '12:34:00'), 1, 5, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (3, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:15:00'), 7, 3, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (8, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:16:00'), 1, 1, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:17:00'), 8, 6, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:19:00'), 4, 5, 7);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (8, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:21:00'), 5, 4, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (4, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:24:00'), 3, 3, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:25:00'), 16, 3, 4);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (2, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 1 DAY), '10:28:00'), 2, 2, 6);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (5, TIMESTAMP(DATE_SUB(CURDATE(), INTERVAL 0 DAY), '03:10:00'), 1, 1, 5);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (7, timestamp(date_sub(curdate(), interval 30 day), '11:00:00'), 24, 1, 8);
insert into saida (sai_quantidade, sai_data, sai_art_id, sai_cli_id, sai_fun_id) values (1, timestamp(date_sub(curdate(), interval 55 day), '15:20:00'), 7, 2, 8);

commit;
