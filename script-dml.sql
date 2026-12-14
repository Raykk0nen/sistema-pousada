-- POUSADA | Posição em 19/05/2026, às 12h. Dados fictícios.
-- 2 | Execute até o primeiro COMMIT. Depois consulte script-dql.sql.
SET NAMES utf8mb4;
USE pousada_etapa2;

START TRANSACTION;

-- Cenário 1 — Preparação para a temporada
-- A gerente organiza a equipe, define oito faixas de diária e abre o catálogo.
INSERT INTO funcionario (cpf_funcionario, nome, cargo) VALUES
    ('00000000901', 'Joana Luz', 'Recepcionista'),
    ('00000000902', 'Caio Mar', 'Supervisor de recepção'),
    ('00000000903', 'Lia Alves', 'Gerente'),
    ('00000000904', 'Rui Paz', 'Recepcionista'),
    ('00000000905', 'Ana Rosa', 'Camareira');
-- Atividade 2 | Povoamento estratégico 1:N de categoria e quarto
-- A gerência define oito categorias. A suíte panorâmica está em projeto,
-- por isso já tem tarifa, mas ainda não tem quarto disponível.
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (10, 'Jardim', 180.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (20, 'Varanda', 240.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (30, 'Vista mar', 300.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (40, 'Família', 350.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (50, 'Chalé', 420.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (60, 'Casal', 220.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (70, 'Standard', 150.00);
INSERT INTO categoria (cod_categoria, nome_categoria, preco_diaria) VALUES (80, 'Suíte panorâmica', 520.00);

-- A equipe cadastra dois quartos em cada uma das seis primeiras categorias
-- e quatro na Standard para atender à demanda por hospedagem econômica.
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (101, 1, 'Limpo', 10);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (102, 1, 'Limpo', 10);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (201, 2, 'Em limpeza', 20);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (103, 1, 'Limpo', 20);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (202, 2, 'Limpo', 30);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (104, 1, 'Limpo', 30);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (301, 3, 'Limpo', 40);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (401, 4, 'Limpo', 40);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (302, 3, 'Limpo', 50);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (402, 4, 'Limpo', 50);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (403, 4, 'Limpo', 60);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (404, 4, 'Limpo', 60);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (405, 4, 'Limpo', 70);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (406, 4, 'Limpo', 70);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (407, 4, 'Limpo', 70);
INSERT INTO quarto (num_quarto, andar, status_limpeza, cod_categoria) VALUES (408, 4, 'Limpo', 70);

INSERT INTO produto_servico (cod_item, nome_item, tipo, preco_unitario) VALUES
    (31, 'Água mineral', 'Frigobar', 7.00),
    (32, 'Passeio de jangada', 'Serviço', 80.00),
    (33, 'Suco de caju', 'Frigobar', 5.00),
    (34, 'Café extra', 'Serviço', 15.00),
    (35, 'Refrigerante', 'Frigobar', 6.00);

-- Cenário 2 — Cadastro dos hóspedes
-- A recepção registra os contatos. Fábio pediu uma cotação, mas ainda não reservou.
INSERT INTO cliente (cpf, nome) VALUES
    ('00000000101', 'Iara Melo'),
    ('00000000102', 'Bento Melo'),
    ('00000000103', 'Cecília Reis'),
    ('00000000104', 'Davi Lima'),
    ('00000000105', 'Elisa Cruz'),
    ('00000000106', 'Fábio Dias');

-- Iara tem dois telefones e dois e-mails. Um telefone é compartilhado com Bento.
INSERT INTO cliente_telefone (cpf_cliente, telefone) VALUES
    ('00000000101', '85 3000-0101'),
    ('00000000101', '85 90000-0101'),
    ('00000000102', '85 3000-0101'),
    ('00000000103', '84 90000-0103'),
    ('00000000104', '84 90000-0104'),
    ('00000000105', '84 90000-0105');
INSERT INTO cliente_email (cpf_cliente, email) VALUES
    ('00000000101', 'iara@example.org'),
    ('00000000101', 'iara.viagens@example.org'),
    ('00000000102', 'bento@example.org'),
    ('00000000103', 'cecilia@example.org'),
    ('00000000104', 'davi@example.org'),
    ('00000000105', 'elisa@example.org');

-- Cenário 3 — Reservas de abril e maio
-- Dois check-outs ainda não foram refletidos na agenda. No dia 17/05,
-- a equipe simulou três reservas de treinamento sem abrir hospedagem.
-- Iara tem duas reservas. A reserva 7104 ainda aguarda o check-in.
INSERT INTO reserva
    (cod_reserva, data_reserva, data_prevista_in, data_prevista_out,
     status, cpf_cliente, cpf_funcionario) VALUES
    (7101, '2026-04-25', '2026-05-08', '2026-05-11', 'Concluída',  '00000000101', '00000000901'),
    (7102, '2026-05-02', '2026-05-12', '2026-05-14', 'Concluída',  '00000000102', '00000000902'),
    (7103, '2026-05-13', '2026-05-18', '2026-05-20', 'Em curso',   '00000000101', '00000000902'),
    (7104, '2026-05-16', '2026-05-22', '2026-05-24', 'Confirmada', '00000000103', '00000000901'),
    (7105, '2026-05-01', '2026-05-10', '2026-05-12', 'Em curso', '00000000104', '00000000904'),
    (7106, '2026-05-05', '2026-05-14', '2026-05-15', 'Em curso', '00000000105', '00000000904'),
    (7107, '2026-05-17', '2026-06-01', '2026-06-02', 'Teste', '00000000101', '00000000904'),
    (7108, '2026-05-17', '2026-06-02', '2026-06-03', 'Teste', '00000000102', '00000000904'),
    (7109, '2026-05-17', '2026-06-03', '2026-06-04', 'Teste', '00000000103', '00000000904');

-- Cenário 4 — Check-in e identificação dos acompanhantes

-- 5101 soma 720,00 em diárias e 99,50 em consumo. 5102 soma 360,00.
-- 5103 segue aberta, com uma diária de 180,00 e consumo de 7,00.
INSERT INTO hospedagem
    (cod_hospedagem, checkin, checkout, valor_diarias, valor_total, cod_reserva, num_quarto) VALUES
    (5101, '2026-05-08 14:10:00', '2026-05-11 10:00:00', 720.00, 819.50, 7101, 201),
    (5102, '2026-05-12 15:00:00', '2026-05-14 11:20:00', 360.00, 360.00, 7102, 101),
    (5103, '2026-05-18 14:30:00', NULL,                  180.00, 187.00, 7103, 102),
    (5104, '2026-05-10 14:00:00', '2026-05-12 10:00:00', 600.00, 610.00, 7105, 202),
    (5105, '2026-05-14 14:00:00', '2026-05-15 10:00:00', 350.00, 365.00, 7106, 301);
INSERT INTO acompanhante (cod_acompanhante, nome, documento, cod_hospedagem) VALUES
    (61, 'Eva Melo',  'DOC-DEMO-61', 5101),
    (62, 'Noé Melo',  'DOC-DEMO-62', 5101),
    (63, 'Nina Lima', 'DOC-DEMO-63', 5104),
    (64, 'Alan Cruz', 'DOC-DEMO-64', 5105),
    (65, 'Lara Cruz', 'DOC-DEMO-65', 5105);

-- Cenário 5 — Consumo e fechamento das contas
-- Davi pediu dois sucos e Elisa um café extra. Ambos quitaram a conta na saída.

-- A água custava 6,50 na primeira estadia e custa 7,00 no lançamento 8104.
INSERT INTO consumo
    (cod_consumo, data_hora, quantidade, valor_subtotal, cod_hospedagem, cod_item) VALUES
    (8101, '2026-05-09 08:10:00', 2, 13.00, 5101, 31),
    (8102, '2026-05-09 11:30:00', 1, 80.00, 5101, 32),
    (8103, '2026-05-09 17:40:00', 1,  6.50, 5101, 31),
    (8104, '2026-05-19 09:00:00', 1,  7.00, 5103, 31),
    (8105, '2026-05-11 15:00:00', 2, 10.00, 5104, 33),
    (8106, '2026-05-15 08:00:00', 1, 15.00, 5105, 34);
INSERT INTO pagamento
    (cod_pagamento, datahora, valor, forma_pagamento, cod_hospedagem) VALUES
    (91, '2026-05-08 14:20:00', 300.00, 'Pix',      5101),
    (92, '2026-05-11 09:55:00', 519.50, 'Crédito',  5101),
    (93, '2026-05-14 11:15:00', 360.00, 'Débito',   5102),
    (94, '2026-05-12 09:55:00', 610.00, 'Pix', 5104),
    (95, '2026-05-15 09:55:00', 365.00, 'Crédito', 5105);
COMMIT;

-- 4 | ETAPA 2 — Execute somente após conferir 3A e 3B no script-dql.sql.
SET NAMES utf8mb4;
USE pousada_etapa2;

START TRANSACTION;

-- Cenário 6 — Auditoria e Atualização Cadastral/Operacional
-- Em 19/05, a recepção confere os check-outs de Davi e Elisa e encerra as reservas.
UPDATE reserva SET status = 'Concluída' WHERE cod_reserva = 7105 AND status = 'Em curso';
UPDATE reserva SET status = 'Concluída' WHERE cod_reserva = 7106 AND status = 'Em curso';

-- A governança bloqueia para vistoria os três quartos livres e limpos selecionados.
UPDATE quarto SET em_vistoria = 1 WHERE num_quarto = 202 AND em_vistoria = 0;
UPDATE quarto SET em_vistoria = 1 WHERE num_quarto = 301 AND em_vistoria = 0;
UPDATE quarto SET em_vistoria = 1 WHERE num_quarto = 302 AND em_vistoria = 0;

-- Ao meio-dia, a gerência aprova a nova tabela do frigobar. Os lançamentos
-- anteriores mantêm seus subtotais, inclusive a água lançada às 9h.
UPDATE produto_servico SET preco_unitario = 7.50, data_revisao = '2026-05-19'
WHERE cod_item = 31 AND data_revisao IS NULL;
UPDATE produto_servico SET preco_unitario = 6.00, data_revisao = '2026-05-19'
WHERE cod_item = 33 AND data_revisao IS NULL;
UPDATE produto_servico SET preco_unitario = 7.00, data_revisao = '2026-05-19'
WHERE cod_item = 35 AND data_revisao IS NULL;

-- Cenário 7 — Expurgo de Registros Inválidos
-- Apenas simulações de 17/05 sem hospedagem. A FK continua ativa.
DELETE FROM reserva
WHERE cod_reserva = 7107 AND status = 'Teste' AND data_reserva = '2026-05-17'
  AND NOT EXISTS (SELECT 1 FROM hospedagem AS h WHERE h.cod_reserva = reserva.cod_reserva);
DELETE FROM reserva
WHERE cod_reserva = 7108 AND status = 'Teste' AND data_reserva = '2026-05-17'
  AND NOT EXISTS (SELECT 1 FROM hospedagem AS h WHERE h.cod_reserva = reserva.cod_reserva);
DELETE FROM reserva
WHERE cod_reserva = 7109 AND status = 'Teste' AND data_reserva = '2026-05-17'
  AND NOT EXISTS (SELECT 1 FROM hospedagem AS h WHERE h.cod_reserva = reserva.cod_reserva);
COMMIT;
