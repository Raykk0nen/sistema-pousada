-- POUSADA | Consultas da base original e auditoria
SET NAMES utf8mb4;
USE pousada_etapa2;

-- Atividade 2 | Conferência do relacionamento 1:N entre categoria e quarto
-- A. Quais categorias foram cadastradas e quanto custa a diária?
SELECT cod_categoria, nome_categoria, preco_diaria
FROM categoria
ORDER BY cod_categoria;
-- Resultado encontrado:
-- +---------------+--------------------+--------------+
-- | cod_categoria | nome_categoria     | preco_diaria |
-- +---------------+--------------------+--------------+
-- |            10 | Jardim             |       180.00 |
-- |            20 | Varanda            |       240.00 |
-- |            30 | Vista mar          |       300.00 |
-- |            40 | Família            |       350.00 |
-- |            50 | Chalé              |       420.00 |
-- |            60 | Casal              |       220.00 |
-- |            70 | Standard           |       150.00 |
-- |            80 | Suíte panorâmica   |       520.00 |
-- +---------------+--------------------+--------------+

-- B. Quais quartos pertencem à categoria Standard?
SELECT q.num_quarto, q.andar, c.nome_categoria
FROM quarto AS q
INNER JOIN categoria AS c ON c.cod_categoria = q.cod_categoria
WHERE c.nome_categoria = 'Standard'
ORDER BY q.num_quarto;
-- Resultado encontrado:
-- +------------+-------+----------------+
-- | num_quarto | andar | nome_categoria |
-- +------------+-------+----------------+
-- |        405 |     4 | Standard       |
-- |        406 |     4 | Standard       |
-- |        407 |     4 | Standard       |
-- |        408 |     4 | Standard       |
-- +------------+-------+----------------+

-- C. Quantos quartos existem em cada categoria, incluindo as que ainda não têm nenhum?
-- COUNT ignora o número de quarto nulo que o LEFT JOIN traz para a categoria vazia.
SELECT c.cod_categoria, c.nome_categoria, COUNT(q.num_quarto) AS quartos
FROM categoria AS c
LEFT JOIN quarto AS q ON q.cod_categoria = c.cod_categoria
GROUP BY c.cod_categoria, c.nome_categoria
ORDER BY c.cod_categoria;
-- Resultado encontrado:
-- +---------------+--------------------+---------+
-- | cod_categoria | nome_categoria     | quartos |
-- +---------------+--------------------+---------+
-- |            10 | Jardim             |       2 |
-- |            20 | Varanda            |       2 |
-- |            30 | Vista mar          |       2 |
-- |            40 | Família            |       2 |
-- |            50 | Chalé              |       2 |
-- |            60 | Casal              |       2 |
-- |            70 | Standard           |       4 |
-- |            80 | Suíte panorâmica   |       0 |
-- +---------------+--------------------+---------+

-- D. Qual categoria ainda aguarda o primeiro quarto?
SELECT c.cod_categoria, c.nome_categoria
FROM categoria AS c
LEFT JOIN quarto AS q ON q.cod_categoria = c.cod_categoria
WHERE q.num_quarto IS NULL
ORDER BY c.cod_categoria;
-- Resultado encontrado:
-- +---------------+--------------------+
-- | cod_categoria | nome_categoria     |
-- +---------------+--------------------+
-- |            80 | Suíte panorâmica   |
-- +---------------+--------------------+

-- Consultas demonstrativas

-- Consulta 1 | Contatos de Iara (1FN)
-- WHERE filtra o CPF. UNION ALL reúne os quatro contatos, um por linha.
SELECT 'Telefone' AS canal, t.telefone AS contato
FROM cliente_telefone AS t
WHERE t.cpf_cliente = '00000000101'
UNION ALL
SELECT 'E-mail' AS canal, e.email AS contato
FROM cliente_email AS e
WHERE e.cpf_cliente = '00000000101'
ORDER BY canal, contato;

-- Consulta 2 | Clientes que usam o mesmo telefone (2FN)
-- JOIN busca o nome em cliente pelo CPF. Retorna Iara e Bento.
SELECT t.telefone, t.cpf_cliente, c.nome
FROM cliente_telefone AS t
JOIN cliente AS c ON c.cpf = t.cpf_cliente
WHERE t.telefone = '85 3000-0101'
ORDER BY t.cpf_cliente;

-- Consulta 3 | Reservas, titulares e quartos (3FN)
-- Os nomes vêm dos cadastros. LEFT JOIN inclui reservas sem hospedagem.
-- tarifa_atual mostra o preço vigente da categoria.
SELECT r.cod_reserva, r.data_prevista_in, r.status, c.nome AS titular,
       f.nome AS atendente, h.cod_hospedagem, q.num_quarto,
       cat.nome_categoria, cat.preco_diaria AS tarifa_atual
FROM reserva AS r
JOIN cliente AS c ON c.cpf = r.cpf_cliente
JOIN funcionario AS f ON f.cpf_funcionario = r.cpf_funcionario
LEFT JOIN hospedagem AS h ON h.cod_reserva = r.cod_reserva
LEFT JOIN quarto AS q ON q.num_quarto = h.num_quarto
LEFT JOIN categoria AS cat ON cat.cod_categoria = q.cod_categoria
ORDER BY r.data_prevista_in, r.cod_reserva;

-- Consulta 4 | Acompanhantes da hospedagem 5101
-- Retorna a titular Iara e seus acompanhantes Eva e Noé.
SELECT h.cod_hospedagem, c.nome AS titular, a.nome AS acompanhante, a.documento
FROM hospedagem AS h
JOIN reserva AS r ON r.cod_reserva = h.cod_reserva
JOIN cliente AS c ON c.cpf = r.cpf_cliente
JOIN acompanhante AS a ON a.cod_hospedagem = h.cod_hospedagem
WHERE h.cod_hospedagem = 5101
ORDER BY a.cod_acompanhante;

-- Consulta 5 | Extrato da hospedagem 5101
-- Compara o preço cobrado com o atual. NULLIF evita divisão por zero.
SELECT co.cod_consumo, co.data_hora, ps.nome_item, co.quantidade,
       ROUND(co.valor_subtotal / NULLIF(co.quantidade, 0), 2) AS unitario_efetivo,
       ps.preco_unitario AS unitario_atual, co.valor_subtotal
FROM consumo AS co
JOIN produto_servico AS ps ON ps.cod_item = co.cod_item
WHERE co.cod_hospedagem = 5101
ORDER BY co.data_hora, co.cod_consumo;

-- Consulta 6 | Fechamento da conta de cada hospedagem
-- GROUP BY agrupa por estadia. SUM e COUNT somam e contam antes da junção,
-- evitando duplicar valores. COALESCE usa zero quando não há lançamentos.
-- As diferenças devem ser zero. Apenas 5103 tem saldo em aberto, de 187,00.
SELECT h.cod_hospedagem, h.checkout, h.valor_diarias,
       COALESCE(co.lancamentos, 0) AS lancamentos_consumo,
       COALESCE(co.total, 0.00) AS consumos,
       h.valor_total AS total_registrado,
       h.valor_diarias + COALESCE(co.total, 0.00) AS total_calculado,
       h.valor_total - (h.valor_diarias + COALESCE(co.total, 0.00)) AS diferenca,
       COALESCE(pg.parcelas, 0) AS parcelas_pagas,
       COALESCE(pg.total, 0.00) AS total_pago,
       h.valor_total - COALESCE(pg.total, 0.00) AS saldo
FROM hospedagem AS h
LEFT JOIN (
    SELECT cod_hospedagem, COUNT(*) AS lancamentos, SUM(valor_subtotal) AS total
    FROM consumo
    GROUP BY cod_hospedagem
) AS co ON co.cod_hospedagem = h.cod_hospedagem
LEFT JOIN (
    SELECT cod_hospedagem, COUNT(*) AS parcelas, SUM(valor) AS total
    FROM pagamento
    GROUP BY cod_hospedagem
) AS pg ON pg.cod_hospedagem = h.cod_hospedagem
ORDER BY h.cod_hospedagem;

-- ETAPA 2 | Execute 3A e 3B antes do bloco 4. Pare antes dos relatórios.
-- INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- 3A | Quais reservas continuam em curso apesar do check-out registrado?
SELECT r.cod_reserva, r.status, h.checkout
FROM reserva AS r
INNER JOIN hospedagem AS h ON h.cod_reserva = r.cod_reserva
WHERE r.status = 'Em curso' AND h.checkout IS NOT NULL
ORDER BY r.cod_reserva;
-- Resultado encontrado:
-- +-------------+----------+---------------------+
-- | cod_reserva | status   | checkout            |
-- +-------------+----------+---------------------+
-- |        7105 | Em curso | 2026-05-12 10:00:00 |
-- |        7106 | Em curso | 2026-05-15 10:00:00 |
-- +-------------+----------+---------------------+

-- Quais quartos limpos do 2º e 3º andares estão livres para a vistoria de hoje?
SELECT q.num_quarto, q.andar, q.status_limpeza, q.em_vistoria
FROM quarto AS q
LEFT JOIN hospedagem AS h ON h.num_quarto = q.num_quarto AND h.checkout IS NULL
WHERE q.andar IN (2, 3) AND q.status_limpeza = 'Limpo'
  AND q.em_vistoria = 0 AND h.cod_hospedagem IS NULL
ORDER BY q.num_quarto;
-- Resultado encontrado:
-- +------------+-------+----------------+-------------+
-- | num_quarto | andar | status_limpeza | em_vistoria |
-- +------------+-------+----------------+-------------+
-- |        202 |     2 | Limpo          |           0 |
-- |        301 |     3 | Limpo          |           0 |
-- |        302 |     3 | Limpo          |           0 |
-- +------------+-------+----------------+-------------+

-- Quais bebidas do frigobar ainda não passaram pela revisão de preços?
SELECT cod_item, nome_item, preco_unitario, data_revisao
FROM produto_servico
WHERE tipo = 'Frigobar' AND data_revisao IS NULL
ORDER BY cod_item;
-- Resultado encontrado:
-- +----------+---------------+----------------+--------------+
-- | cod_item | nome_item     | preco_unitario | data_revisao |
-- +----------+---------------+----------------+--------------+
-- |       31 | Água mineral  |           7.00 | NULL         |
-- |       33 | Suco de caju  |           5.00 | NULL         |
-- |       35 | Refrigerante  |           6.00 | NULL         |
-- +----------+---------------+----------------+--------------+

-- INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- 3B | Quais reservas de treinamento ficaram no sistema? Alguma gerou hospedagem?
-- A única FK que referencia reserva está em hospedagem.
SELECT r.cod_reserva, r.data_reserva, r.status, h.cod_hospedagem
FROM reserva AS r
LEFT JOIN hospedagem AS h ON h.cod_reserva = r.cod_reserva
WHERE r.status = 'Teste' AND r.data_reserva = '2026-05-17'
ORDER BY r.cod_reserva;
-- Resultado encontrado:
-- +-------------+--------------+--------+----------------+
-- | cod_reserva | data_reserva | status | cod_hospedagem |
-- +-------------+--------------+--------+----------------+
-- |        7107 | 2026-05-17   | Teste  |           NULL |
-- |        7108 | 2026-05-17   | Teste  |           NULL |
-- |        7109 | 2026-05-17   | Teste  |           NULL |
-- +-------------+--------------+--------+----------------+
-- Os três valores NULL confirmam que não há hospedagens filhas.
-- Se houvesse vínculo, seria preciso verificar primeiro pagamentos, consumos
-- e acompanhantes, depois a hospedagem e, por último, a reserva.
-- Aqui basta remover as três reservas de teste. Prossiga no bloco 4 do DML.

-- 5 | ETAPA 3 — Relatórios gerenciais após o saneamento
-- 3.1 | Quais estadias foram encerradas, quem se hospedou e quanto ficou na conta?
-- A saída mais recente vem primeiro. Em caso de empate, priorizamos a maior conta.
SELECT DATE(h.checkout) AS saida, c.nome AS titular, r.cod_reserva,
       q.num_quarto, cat.nome_categoria AS categoria, h.valor_total AS conta
FROM hospedagem AS h
INNER JOIN reserva AS r ON r.cod_reserva = h.cod_reserva
INNER JOIN cliente AS c ON c.cpf = r.cpf_cliente
INNER JOIN quarto AS q ON q.num_quarto = h.num_quarto
INNER JOIN categoria AS cat ON cat.cod_categoria = q.cod_categoria
WHERE h.checkout IS NOT NULL AND r.status = 'Concluída'
ORDER BY saida DESC, conta DESC;
-- Resultado encontrado:
-- +------------+------------+-------------+------------+-----------+--------+
-- | saida      | titular    | cod_reserva | num_quarto | categoria | conta  |
-- +------------+------------+-------------+------------+-----------+--------+
-- | 2026-05-15 | Elisa Cruz |        7106 |        301 | Família   | 365.00 |
-- | 2026-05-14 | Bento Melo |        7102 |        101 | Jardim    | 360.00 |
-- | 2026-05-12 | Davi Lima  |        7105 |        202 | Vista mar | 610.00 |
-- | 2026-05-11 | Iara Melo  |        7101 |        201 | Varanda   | 819.50 |
-- +------------+------------+-------------+------------+-----------+--------+

-- 3.2 | Quais clientes nunca fizeram check-in, mesmo que já tenham reservado?
-- NOT EXISTS exclui quem tem uma reserva futura e outra já utilizada.
SELECT c.nome, c.cpf, COUNT(r.cod_reserva) AS reservas,
       MAX(r.data_prevista_in) AS ultima_entrada_prevista
FROM cliente AS c
LEFT JOIN reserva AS r ON r.cpf_cliente = c.cpf
LEFT JOIN hospedagem AS h ON h.cod_reserva = r.cod_reserva
WHERE h.cod_hospedagem IS NULL
  AND NOT EXISTS (
      SELECT 1 FROM reserva AS anterior
      INNER JOIN hospedagem AS realizada ON realizada.cod_reserva = anterior.cod_reserva
      WHERE anterior.cpf_cliente = c.cpf
  )
GROUP BY c.cpf, c.nome
ORDER BY c.nome ASC;
-- Resultado encontrado:
-- +---------------+-------------+----------+-------------------------+
-- | nome          | cpf         | reservas | ultima_entrada_prevista |
-- +---------------+-------------+----------+-------------------------+
-- | Cecília Reis  | 00000000103 |        1 | 2026-05-22              |
-- | Fábio Dias    | 00000000106 |        0 | NULL                    |
-- +---------------+-------------+----------+-------------------------+

-- 3.3 | Quais categorias geraram maior faturamento em estadias encerradas?
-- A conta inclui diárias e consumo. Cada estadia participa uma única vez.
SELECT cat.nome_categoria AS categoria, COUNT(*) AS estadias,
       SUM(h.valor_total) AS faturamento, ROUND(AVG(h.valor_total), 2) AS ticket_medio
FROM categoria AS cat
INNER JOIN quarto AS q ON q.cod_categoria = cat.cod_categoria
INNER JOIN hospedagem AS h ON h.num_quarto = q.num_quarto
WHERE h.checkout IS NOT NULL
GROUP BY cat.cod_categoria, cat.nome_categoria
ORDER BY faturamento DESC, categoria ASC;
-- Resultado encontrado:
-- +-----------+----------+-------------+--------------+
-- | categoria | estadias | faturamento | ticket_medio |
-- +-----------+----------+-------------+--------------+
-- | Varanda   |        1 |      819.50 |       819.50 |
-- | Vista mar |        1 |      610.00 |       610.00 |
-- | Família   |        1 |      365.00 |       365.00 |
-- | Jardim    |        1 |      360.00 |       360.00 |
-- +-----------+----------+-------------+--------------+
