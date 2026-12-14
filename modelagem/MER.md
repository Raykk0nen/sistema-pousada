# Modelo Entidade-Relacionamento da pousada

## 1. Entidades

| Entidade | Definição |
| --- | --- |
| Cliente | Pessoa que solicita uma cotação ou assume a titularidade de uma reserva. |
| Telefone do cliente | Número associado ao cadastro de um cliente, com preferência de SMS. |
| E-mail do cliente | Endereço eletrônico cadastrado para uma finalidade de contato. |
| Funcionário | Integrante da equipe que pode registrar reservas. |
| Reserva | Solicitação de estadia com período previsto e situação de atendimento. |
| Categoria | Classe de acomodação que define a capacidade e o preço da diária. |
| Quarto | Unidade física identificada pelo número e acompanhada pela equipe de limpeza. |
| Hospedagem | Estadia efetiva iniciada no check-in, com quarto e conta próprios. |
| Acompanhante | Pessoa que divide a estadia com o titular. |
| Produto ou serviço | Item do catálogo, como uma água mineral ou um passeio de jangada. |
| Consumo | Lançamento de uma quantidade de um item na conta da hospedagem. |
| Pagamento | Valor recebido para quitar parte ou a totalidade da conta. |

## 2. Relacionamentos e Cardinalidades

Cada par indica o mínimo e o máximo de participações da entidade ao seu lado. N significa muitas ocorrências possíveis.

| Relacionamento | Explicação |
| --- | --- |
| `[Cliente] (0,N) <informa> (1,1) [Telefone do cliente]` | Um cliente pode informar vários números ou nenhum. Cada registro de contato pertence a um cliente, mesmo que outra pessoa use o mesmo número. |
| `[Cliente] (0,N) <cadastra> (1,1) [E-mail do cliente]` | Um cliente pode cadastrar vários endereços ou nenhum. Cada registro identifica um titular. |
| `[Cliente] (0,N) <faz> (1,1) [Reserva]` | Um cliente pode apenas pedir uma cotação ou reservar várias vezes. Cada reserva tem um titular. |
| `[Funcionário] (0,N) <registra> (1,1) [Reserva]` | Um funcionário pode não atender reservas ou registrar várias. Cada reserva identifica um responsável. |
| `[Reserva] (0,1) <gera> (1,1) [Hospedagem]` | Antes da chegada, a reserva ainda não gerou estadia. Cada hospedagem exige uma reserva exclusiva. |
| `[Categoria] (0,N) <classifica> (1,1) [Quarto]` | Uma categoria pode ser criada antes dos quartos e agrupar vários deles. Cada quarto pertence a uma categoria. |
| `[Quarto] (0,N) <recebe> (1,1) [Hospedagem]` | Um quarto pode nunca ter sido ocupado ou receber várias estadias em datas distintas. Cada estadia utiliza um quarto. |
| `[Hospedagem] (0,N) <inclui> (1,1) [Acompanhante]` | O titular pode viajar sozinho ou acompanhado. Cada registro de acompanhante vale para uma estadia. |
| `[Hospedagem] (0,N) <acumula> (1,1) [Consumo]` | Uma conta pode ter vários lançamentos ou nenhum. Cada consumo entra em uma única conta. |
| `[Produto ou serviço] (0,N) <aparece em> (1,1) [Consumo]` | Um item pode nunca ter sido vendido ou aparecer em vários lançamentos. Cada lançamento identifica um item. |
| `[Hospedagem] (0,N) <recebe> (1,1) [Pagamento]` | A conta pode aguardar pagamento ou ser paga em parcelas. Cada pagamento abate uma única conta. |

## 3. Sugestão de Atributos

As chaves primárias (PK) aparecem em negrito. FK indica uma referência a outra entidade.

| Entidade | Identificador (PK) | Demais atributos |
| --- | --- | --- |
| Cliente | **cpf** | nome, cidade, data_nascimento |
| Telefone do cliente | **cpf_cliente** (FK) + **telefone** | tipo, recebe_sms |
| E-mail do cliente | **cpf_cliente** (FK) + **email** | finalidade, verificado |
| Funcionário | **cpf_funcionario** | nome, cargo, ativo |
| Reserva | **cod_reserva** | data_reserva, data_prevista_in, data_prevista_out, status, cpf_cliente (FK), cpf_funcionario (FK) |
| Categoria | **cod_categoria** | nome_categoria, preco_diaria, capacidade |
| Quarto | **num_quarto** | andar, status_limpeza, em_vistoria, cod_categoria (FK) |
| Hospedagem | **cod_hospedagem** | checkin, checkout, valor_diarias, valor_total, cod_reserva (FK única), num_quarto (FK) |
| Acompanhante | **cod_acompanhante** | nome, documento, cod_hospedagem (FK) |
| Produto ou serviço | **cod_item** | nome_item, tipo, preco_unitario, data_revisao |
| Consumo | **cod_consumo** | data_hora, quantidade, valor_subtotal, cod_hospedagem (FK), cod_item (FK) |
| Pagamento | **cod_pagamento** | datahora, valor, forma_pagamento, cod_hospedagem (FK) |

- **Multivalorados.** Telefones e e-mails do cliente ficam em tabelas próprias. Cada chave composta reúne o CPF e o contato.
- **Compostos.** O período previsto da reserva se divide em data de entrada e data de saída.
- **Derivados.** O subtotal registra a quantidade multiplicada pelo preço da época. O total armazenado reúne diárias e consumos. A consulta de fechamento calcula o saldo ao subtrair os pagamentos do total.

## 4. Diagrama Entidade e Relacionamento (DER)

```mermaid
erDiagram
    CLIENTE ||--o{ CLIENTE_TELEFONE : informa
    CLIENTE ||--o{ CLIENTE_EMAIL : cadastra
    CLIENTE ||--o{ RESERVA : faz
    FUNCIONARIO ||--o{ RESERVA : registra
    RESERVA ||--o| HOSPEDAGEM : gera
    CATEGORIA ||--o{ QUARTO : classifica
    QUARTO ||--o{ HOSPEDAGEM : recebe
    HOSPEDAGEM ||--o{ ACOMPANHANTE : inclui
    HOSPEDAGEM ||--o{ CONSUMO : acumula
    PRODUTO_SERVICO ||--o{ CONSUMO : "aparece em"
    HOSPEDAGEM ||--o{ PAGAMENTO : recebe
```
