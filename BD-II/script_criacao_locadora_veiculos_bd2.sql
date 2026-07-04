CREATE DATABASE locadora_veiculos;

CREATE TABLE IF NOT EXISTS bd2_cliente (
    id INT AUTOINCREMENT,
    nome VARCHAR(45) NOT NULL,
    endereco VARCHAR(255) NOT NULL,

    PRIMARY KEY (id)
);


CREATE TABLE IF NOT EXISTS bd2_locadora (
    id INT AUTOINCREMENT,
    cnpj VARCHAR(45) NOT NULL,
    razao_social VARCHAR(45) NOT NULL,
    endereco VARCHAR(255) NOT NULL,

    PRIMARY KEY (id),
    UNIQUE (cnpj)
);


CREATE TABLE IF NOT EXISTS bd2_marca (
    id INT AUTOINCREMENT,
    descricao STRING NOT NULL,

    PRIMARY KEY (id)
);


CREATE TABLE IF NOT EXISTS bd2_tipo_veiculo (
    id INT AUTOINCREMENT,
    descricao STRING NOT NULL,
    porte VARCHAR(45) NOT NULL,
    numero_passageiros INT NOT NULL,
    numero_portas INT NOT NULL,
    capacidade_carga NUMBER NOT NULL,
    tamanho VARCHAR(45),
    ar_condicionado BOOLEAN,
    direcao_hidraulica BOOLEAN,
    multimidia BOOLEAN,
    cambio_automatico BOOLEAN,

    PRIMARY KEY (id)
);


CREATE TABLE IF NOT EXISTS bd2_modelo (
    id INT AUTOINCREMENT,
    marca INT NOT NULL,
    descricao STRING NOT NULL,

    PRIMARY KEY (id),

    CONSTRAINT fk_modelo_marca
        FOREIGN KEY (marca)
            REFERENCES bd2_marca (id)
);


CREATE TABLE IF NOT EXISTS bd2_pessoa_fisica (
    cliente INT NOT NULL,
    cpf NUMBER NOT NULL,
    data_nascimento DATE NOT NULL,
    sexo VARCHAR(45) NOT NULL,

    PRIMARY KEY (cliente),
    UNIQUE (cpf),

    CONSTRAINT fk_pessoa_fisica_cliente
        FOREIGN KEY (cliente)
            REFERENCES bd2_cliente (id)
);


CREATE TABLE IF NOT EXISTS bd2_pessoa_juridica (
    cliente INT NOT NULL,
    cnpj NUMBER NOT NULL,
    inscricao_estadual VARCHAR(45) NOT NULL,

    PRIMARY KEY (cliente),
    UNIQUE (cnpj),

    CONSTRAINT fk_pessoa_juridica_cliente
        FOREIGN KEY (cliente)
            REFERENCES bd2_cliente (id)
);


CREATE TABLE IF NOT EXISTS bd2_telefone_cliente (
    id INT AUTOINCREMENT,
    cliente INT NOT NULL,
    telefone VARCHAR(45) NOT NULL,

    PRIMARY KEY (id),

    CONSTRAINT fk_telefone_cliente
        FOREIGN KEY (cliente)
            REFERENCES bd2_cliente (id)
);


CREATE TABLE IF NOT EXISTS bd2_telefone_locadora (
    id INT AUTOINCREMENT,
    locadora INT NOT NULL,
    telefone VARCHAR(45) NOT NULL,

    PRIMARY KEY (id),

    CONSTRAINT fk_telefone_locadora
        FOREIGN KEY (locadora)
            REFERENCES bd2_locadora (id)
);


CREATE TABLE IF NOT EXISTS bd2_reserva (
    id INT AUTOINCREMENT,
    cliente INT NOT NULL,
    tipo_veiculo INT NOT NULL,
    data_reserva DATE NOT NULL,
    data_retirada_veiculo DATE NOT NULL,
    status VARCHAR(45) NOT NULL,

    PRIMARY KEY (id),

    CONSTRAINT fk_reserva_cliente
        FOREIGN KEY (cliente)
            REFERENCES bd2_cliente (id),

    CONSTRAINT fk_reserva_tipo_veiculo
        FOREIGN KEY (tipo_veiculo)
            REFERENCES bd2_tipo_veiculo (id)
);


CREATE TABLE IF NOT EXISTS bd2_veiculo (
    id VARCHAR(45) NOT NULL,
    locadora INT NOT NULL,
    tipo_veiculo INT NOT NULL,
    modelo INT NOT NULL,
    placa VARCHAR(45) NOT NULL,
    status VARCHAR(45) NOT NULL,
    chassi NUMBER NOT NULL,
    numero_motor NUMBER NOT NULL,
    km_atual INT NOT NULL,
    cor VARCHAR(45) NOT NULL,

    PRIMARY KEY (id),
    UNIQUE (placa),

    CONSTRAINT fk_veiculo_locadora
        FOREIGN KEY (locadora)
            REFERENCES bd2_locadora (id),

    CONSTRAINT fk_veiculo_tipo
        FOREIGN KEY (tipo_veiculo)
            REFERENCES bd2_tipo_veiculo (id),

    CONSTRAINT fk_veiculo_modelo
        FOREIGN KEY (modelo)
            REFERENCES bd2_modelo (id)
);


CREATE TABLE IF NOT EXISTS bd2_aluguel (
    id INT AUTOINCREMENT,
    cliente INT NOT NULL,
    veiculo VARCHAR(45) NOT NULL,
    locadora_origem INT NOT NULL,
    locadora_destino INT NOT NULL,
    nome_motorista VARCHAR(45) NOT NULL,
    cnh_motorista NUMBER NOT NULL,
    validade_cnh DATE NOT NULL,
    valor FLOAT NOT NULL,
    km_rodado INT NOT NULL,
    data DATE NOT NULL,
    data_prevista_entrega DATE NOT NULL,
    data_entrega DATE,

    PRIMARY KEY (id),

    CONSTRAINT fk_aluguel_cliente
        FOREIGN KEY (cliente)
            REFERENCES bd2_cliente (id),

    CONSTRAINT fk_aluguel_veiculo
        FOREIGN KEY (veiculo)
            REFERENCES bd2_veiculo (id),

    CONSTRAINT fk_aluguel_locadora_origem
        FOREIGN KEY (locadora_origem)
            REFERENCES bd2_locadora (id),

    CONSTRAINT fk_aluguel_locadora_destino
        FOREIGN KEY (locadora_destino)
            REFERENCES bd2_locadora (id)
);