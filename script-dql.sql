-- POUSADA | Consultas da base original e auditoria
SET NAMES utf8mb4;
USE pousada_etapa2;

-- 5 | Consultas demonstrativas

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
