# Sistema de gerenciamento de pousada

**Projeto escolar da disciplina de Banco de Dados do IFRN.** O projeto usa MySQL e dados fictícios para acompanhar uma estadia desde a reserva até o fechamento da conta.

[Modelo Entidade-Relacionamento e diagrama](modelagem/MER.md)

## Minimundo

Uma pousada recebe reservas por telefone e e-mail. A recepção anota as datas previstas, a equipe de limpeza acompanha a situação dos quartos e os atendentes registram consumos e pagamentos. Quando essas informações ficam separadas, a recepção pode cobrar um item pelo preço errado ou deixar uma reserva em aberto depois da saída do hóspede.

O banco reúne esses registros por hospedagem. Na estadia 5101, por exemplo, Iara pagou R$ 300,00 na chegada e R$ 519,50 na saída. Para conferir a conta, a recepção soma R$ 720,00 de diárias e R$ 99,50 de consumo e desconta os dois pagamentos. O saldo final é zero.

## Processos e regras de negócio

1. **Cadastro e reserva.** O CPF identifica o cliente. Ele pode informar vários telefones e e-mails e pedir uma cotação sem reservar. Cada reserva tem um titular, um funcionário responsável e datas previstas de entrada e saída.
2. **Check-in.** A recepção confere a capacidade da categoria, a ocupação, a limpeza e a vistoria antes de atribuir um quarto. Uma reserva gera no máximo uma hospedagem. Os acompanhantes ficam vinculados a ela.
3. **Consumo.** Cada lançamento registra um produto ou serviço, a quantidade, o horário e o subtotal cobrado. Reajustes no catálogo preservam os valores dos consumos anteriores.
4. **Check-out.** Uma hospedagem aceita vários pagamentos. A recepção confere o saldo, registra a saída e encerra a reserva. Enquanto a estadia está aberta, a saída permanece sem data.
5. **Auditoria e gestão.** A equipe investiga divergências antes de alterar dados e exclui somente reservas de treinamento sem hospedagem. A gerência consulta as contas encerradas, os clientes que ainda não fizeram check-in e o faturamento por categoria.

## Como executar no MySQL 8.0

Use uma conexão em que o esquema `pousada_etapa2` ainda não exista. Execute os blocos na ordem abaixo para observar os dados antes e depois da auditoria.

| Ordem | Arquivo | Trecho |
| --- | --- | --- |
| 1 | [script-ddl.sql](script-ddl.sql) | Execute o arquivo completo para criar e atualizar a estrutura. |
| 2 | [script-dml.sql](script-dml.sql) | Execute até o primeiro `COMMIT`, incluindo os cenários 1 a 5. |
| 3 | [script-dql.sql](script-dql.sql) | Execute do início até o fim da investigação 3B. Confira os identificadores e as dependências. |
| 4 | [script-dml.sql](script-dml.sql) | Execute o bloco 4, dos cenários 6 e 7 até o último `COMMIT`. |
| 5 | [script-dql.sql](script-dql.sql) | Execute os relatórios 3.1 a 3.3 no bloco 5. |

Na base de exemplo, as quatro hospedagens encerradas somam **R$ 2.154,50**. A estadia 5103 continua aberta e fica fora desse faturamento.
