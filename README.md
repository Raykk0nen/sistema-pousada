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

## Evolução do Projeto

A tabela organiza as atividades na ordem do curso. Os links mostram os arquivos e as versões publicadas no GitHub.

| Atividade | O que foi desenvolvido | Onde conferir |
| --- | --- | --- |
| 1 · Modelagem de dados | Descrição do minimundo, 12 entidades, 11 relacionamentos, cardinalidades, atributos e diagrama. | [Modelo conceitual](modelagem/MER.md) · [Commit da modelagem](https://github.com/Raykk0nen/sistema-pousada/commit/2f4c03a3f1b1e81a49ce4db0e4de7e5d86bfe757) |
| 2 · Povoamento estratégico 1:N | Oito categorias e 16 quartos cadastrados com um `INSERT` por registro. Quatro consultas mostram os preços, os quartos Standard, a distribuição e a categoria sem quartos. | [Cenário 1 do DML](script-dml.sql) · [Consultas A a D do DQL](script-dql.sql) |
| 3 · Implementação SQL | Criação das tabelas com chaves e restrições. Os cenários 1 a 5 acompanham a preparação da pousada, os cadastros, as reservas, as estadias e o fechamento das contas. | [Estrutura](script-ddl.sql) · [Base inicial](https://github.com/Raykk0nen/sistema-pousada/commit/306bbb602d354a822811b78ad6dee854921daef3) |
| 4 · Manutenção e relatórios | Alterações estruturais, investigação de oito registros, exclusão de três reservas de teste e três relatórios gerenciais. | [Auditoria e resultados](script-dql.sql) · [Commit da manutenção](https://github.com/Raykk0nen/sistema-pousada/commit/cf5414585a148d99b556e3066422a761ced4be04) |

### Conferência da atividade 2

Cada quarto pertence a uma única categoria. A pousada pode cadastrar uma categoria antes de disponibilizar o primeiro quarto. Por isso, a consulta C usa `LEFT JOIN` e conta os números de quarto com `COUNT(q.num_quarto)`. Assim, a Suíte panorâmica aparece com zero.

| Categorias em ordem de código | Quartos por categoria | Total |
| --- | ---: | ---: |
| 10 a 60 · Jardim, Varanda, Vista mar, Família, Chalé e Casal | 2 | 12 |
| 70 · Standard | 4 | 4 |
| 80 · Suíte panorâmica | 0 | 0 |
| **8 categorias** | | **16** |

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
