-- POUSADA | Normalização 1FN, 2FN e 3FN
-- Baseado nas 12 tabelas e 11 relacionamentos do diagrama Pousada.mwb.
-- 1 | Execute uma vez em um esquema novo. Se ele já existir, pare aqui.
SET NAMES utf8mb4;
CREATE DATABASE pousada_etapa2
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE pousada_etapa2;

-- 1 | Pessoas e contatos
-- CPF identifica o cliente. VARCHAR conserva zeros à esquerda.
-- PRIMARY KEY impede chaves repetidas. NOT NULL exige preenchimento.
CREATE TABLE cliente (
    cpf  VARCHAR(11)  NOT NULL,
    nome VARCHAR(150) NOT NULL,
    cidade VARCHAR(80),
    data_nascimento DATE,
    PRIMARY KEY (cpf)
) ENGINE=InnoDB;

-- 1FN | Cada telefone ocupa uma linha. Um cliente pode ter vários contatos.
-- A chave composta impede repetir o mesmo telefone para o mesmo CPF.
-- FOREIGN KEY exige que o CPF exista em cliente.
CREATE TABLE cliente_telefone (
    cpf_cliente VARCHAR(11) NOT NULL,
    telefone    VARCHAR(20) NOT NULL,
    tipo VARCHAR(20) NOT NULL DEFAULT 'Pessoal',
    recebe_sms BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (cpf_cliente, telefone),
    CONSTRAINT fk_cliente_telefone_cliente
        FOREIGN KEY (cpf_cliente) REFERENCES cliente (cpf)
) ENGINE=InnoDB;

-- 2FN | Evita dependência de apenas parte de uma chave composta.
-- O nome depende só do CPF e fica em cliente. Nas tabelas de contatos,
-- todos os campos pertencem à chave. Cada e-mail ocupa uma linha (1FN).
CREATE TABLE cliente_email (
    cpf_cliente VARCHAR(11)  NOT NULL,
    email       VARCHAR(254) NOT NULL,
    finalidade VARCHAR(30) NOT NULL DEFAULT 'Reservas',
    verificado BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (cpf_cliente, email),
    CONSTRAINT fk_cliente_email_cliente
        FOREIGN KEY (cpf_cliente) REFERENCES cliente (cpf)
) ENGINE=InnoDB;

-- Guarda o nome e o cargo do funcionário responsável pela reserva.
CREATE TABLE funcionario (
    cpf_funcionario VARCHAR(11)  NOT NULL,
    nome            VARCHAR(150) NOT NULL,
    cargo           VARCHAR(80)  NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (cpf_funcionario)
) ENGINE=InnoDB;

-- 2 | Quartos, categorias e catálogo de consumo
-- AUTO_INCREMENT gera códigos. DECIMAL(10,2) guarda valores com duas casas.
-- A categoria define a tarifa diária dos quartos.
CREATE TABLE categoria (
    cod_categoria  INT           NOT NULL AUTO_INCREMENT,
    nome_categoria VARCHAR(100)  NOT NULL,
    preco_diaria   DECIMAL(10,2) NOT NULL,
    capacidade INT NOT NULL DEFAULT 3 CHECK (capacidade > 0),
    PRIMARY KEY (cod_categoria)
) ENGINE=InnoDB;

-- 3FN | A tarifa depende da categoria e fica em categoria.
-- Isso evita repetir o preço em todos os quartos da mesma categoria.
-- INDEX facilita buscas pela chave estrangeira.
CREATE TABLE quarto (
    num_quarto     INT         NOT NULL,
    andar          INT         NOT NULL,
    status_limpeza VARCHAR(40) NOT NULL,
    cod_categoria  INT         NOT NULL,
    PRIMARY KEY (num_quarto),
    INDEX fk_quarto_categoria (cod_categoria),
    CONSTRAINT fk_quarto_categoria
        FOREIGN KEY (cod_categoria) REFERENCES categoria (cod_categoria)
) ENGINE=InnoDB;

-- Catálogo de produtos e serviços com seus preços atuais.
CREATE TABLE produto_servico (
    cod_item       INT           NOT NULL AUTO_INCREMENT,
    nome_item      VARCHAR(150)  NOT NULL,
    tipo           VARCHAR(50)   NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (cod_item)
) ENGINE=InnoDB;

-- 3 | Da reserva ao check-out
-- Registra as datas previstas, o cliente e o atendente. DATE guarda a data.
-- 3FN | O nome do titular fica em cliente e é consultado pelo CPF.
CREATE TABLE reserva (
    cod_reserva       INT         NOT NULL AUTO_INCREMENT,
    data_reserva      DATE        NOT NULL,
    data_prevista_in  DATE        NOT NULL,
    data_prevista_out DATE        NOT NULL,
    status            VARCHAR(40) NOT NULL,
    cpf_cliente       VARCHAR(11) NOT NULL,
    cpf_funcionario   VARCHAR(11) NOT NULL,
    PRIMARY KEY (cod_reserva),
    INDEX fk_reserva_cliente (cpf_cliente),
    INDEX fk_reserva_funcionario (cpf_funcionario),
    CONSTRAINT fk_reserva_cliente
        FOREIGN KEY (cpf_cliente) REFERENCES cliente (cpf),
    CONSTRAINT fk_reserva_funcionario
        FOREIGN KEY (cpf_funcionario) REFERENCES funcionario (cpf_funcionario)
) ENGINE=InnoDB;

-- DATETIME guarda data e hora. checkout fica NULL enquanto a estadia está aberta.
-- UNIQUE permite no máximo uma hospedagem por reserva.
-- Neste caso, valor_diarias acumula diárias e valor_total inclui os consumos.
CREATE TABLE hospedagem (
    cod_hospedagem INT           NOT NULL AUTO_INCREMENT,
    checkin        DATETIME      NOT NULL,
    checkout       DATETIME      NULL DEFAULT NULL,
    valor_diarias  DECIMAL(10,2) NOT NULL,
    valor_total    DECIMAL(10,2) NOT NULL,
    cod_reserva    INT           NOT NULL,
    num_quarto     INT           NOT NULL,
    PRIMARY KEY (cod_hospedagem),
    UNIQUE INDEX uq_hospedagem_reserva (cod_reserva),
    INDEX fk_hospedagem_quarto (num_quarto),
    CONSTRAINT fk_hospedagem_reserva
        FOREIGN KEY (cod_reserva) REFERENCES reserva (cod_reserva),
    CONSTRAINT fk_hospedagem_quarto
        FOREIGN KEY (num_quarto) REFERENCES quarto (num_quarto)
) ENGINE=InnoDB;

-- Cada acompanhante ocupa uma linha vinculada à hospedagem.
CREATE TABLE acompanhante (
    cod_acompanhante INT          NOT NULL AUTO_INCREMENT,
    nome             VARCHAR(150) NOT NULL,
    documento        VARCHAR(30)  NOT NULL,
    cod_hospedagem   INT          NOT NULL,
    PRIMARY KEY (cod_acompanhante),
    INDEX fk_acompanhante_hospedagem (cod_hospedagem),
    CONSTRAINT fk_acompanhante_hospedagem
        FOREIGN KEY (cod_hospedagem) REFERENCES hospedagem (cod_hospedagem)
) ENGINE=InnoDB;

-- cod_consumo identifica cada lançamento. Uma estadia pode repetir o mesmo item.
-- valor_subtotal guarda o valor cobrado na ocasião.
CREATE TABLE consumo (
    cod_consumo    INT           NOT NULL AUTO_INCREMENT,
    data_hora      DATETIME      NOT NULL,
    quantidade     INT           NOT NULL,
    valor_subtotal DECIMAL(10,2) NOT NULL,
    cod_hospedagem INT           NOT NULL,
    cod_item       INT           NOT NULL,
    PRIMARY KEY (cod_consumo),
    INDEX fk_consumo_hospedagem (cod_hospedagem),
    INDEX fk_consumo_produto_servico (cod_item),
    CONSTRAINT fk_consumo_hospedagem
        FOREIGN KEY (cod_hospedagem) REFERENCES hospedagem (cod_hospedagem),
    CONSTRAINT fk_consumo_produto_servico
        FOREIGN KEY (cod_item) REFERENCES produto_servico (cod_item)
) ENGINE=InnoDB;

-- Uma hospedagem pode receber vários pagamentos, inclusive de formas diferentes.
CREATE TABLE pagamento (
    cod_pagamento   INT           NOT NULL AUTO_INCREMENT,
    datahora        DATETIME      NOT NULL,
    valor           DECIMAL(10,2) NOT NULL,
    forma_pagamento VARCHAR(50)   NOT NULL,
    cod_hospedagem  INT           NOT NULL,
    PRIMARY KEY (cod_pagamento),
    INDEX fk_pagamento_hospedagem (cod_hospedagem),
    CONSTRAINT fk_pagamento_hospedagem
        FOREIGN KEY (cod_hospedagem) REFERENCES hospedagem (cod_hospedagem)
) ENGINE=InnoDB;

-- ETAPA 1 | Evolução da estrutura
-- A governança precisa bloquear para vistoria os quartos dos andares superiores
-- sem perder a informação de limpeza. Os quartos existentes começam liberados.
ALTER TABLE quarto
    ADD COLUMN em_vistoria BOOLEAN NOT NULL DEFAULT FALSE
    CHECK (em_vistoria IN (0, 1));

-- O financeiro precisa saber quando cada preço foi revisto. NULL indica
-- ausência de revisão registrada, inclusive para itens anteriores à mudança.
ALTER TABLE produto_servico
    ADD COLUMN data_revisao DATE NULL DEFAULT NULL;

-- A pousada passará a descrever os serviços com duração e roteiro.
-- Ampliar de 150 para 220 caracteres preserva os nomes atuais.
ALTER TABLE produto_servico
    MODIFY COLUMN nome_item VARCHAR(220) NOT NULL;
