CREATE TABLE empresa (
    nome_emp VARCHAR(100) NOT NULL,
    endereco VARCHAR(200) NOT NULL,

    CONSTRAINT pk_empresa
        PRIMARY KEY (nome_emp)
);


CREATE TABLE telefone_empresa (
    nome_emp VARCHAR(100) NOT NULL,
    telefone VARCHAR(20) NOT NULL,

    CONSTRAINT pk_telefone_empresa
        PRIMARY KEY (nome_emp, telefone),

    CONSTRAINT fk_telefone_empresa_empresa
        FOREIGN KEY (nome_emp)
        REFERENCES empresa (nome_emp)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT ck_telefone_empresa
        CHECK (telefone ~ '^[0-9()+ -]{8,20}$')
);


CREATE TABLE funcionario (
    cpf         CHAR(11) NOT NULL,
    nome        VARCHAR(150) NOT NULL,
    endereco    VARCHAR(200) NOT NULL,
    tel_contato VARCHAR(20) NOT NULL,
    tipo        VARCHAR(50) NOT NULL,
    salario_tot NUMERIC(12, 2) NOT NULL,

    CONSTRAINT pk_funcionario
        PRIMARY KEY (cpf),

    CONSTRAINT ck_funcionario_cpf
        CHECK (cpf ~ '^[0-9]{11}$'),

    CONSTRAINT ck_funcionario_tipo
    CHECK (
        tipo IN ('MOTORISTA','OPERADOR','ADMINISTRATIVO')
    ),

    CONSTRAINT ck_funcionario_salario
    CHECK (salario_tot >= 0),

    CONSTRAINT ck_funcionario_tel
        CHECK (tel_contato ~ '^[0-9()+ -]{8,20}$')
);


CREATE TABLE emprega (
    nome_emp    VARCHAR(100) NOT NULL,
    cpf_func    CHAR(11) NOT NULL,
    tel_empresa VARCHAR(20) NOT NULL,
    pagamento   NUMERIC(12, 2) NOT NULL,
    horario_ini TIME NOT NULL,
    horario_fim TIME NOT NULL,

    CONSTRAINT pk_emprega
        PRIMARY KEY (nome_emp, cpf_func),

    CONSTRAINT fk_emprega_empresa
        FOREIGN KEY (nome_emp)
        REFERENCES empresa (nome_emp)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_emprega_funcionario
        FOREIGN KEY (cpf_func)
        REFERENCES funcionario (cpf)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_emprega_telefone_empresa
        FOREIGN KEY (nome_emp, tel_empresa)
        REFERENCES telefone_empresa (nome_emp, telefone)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT ck_emprega_pagamento
        CHECK (pagamento >= 0),

    CONSTRAINT ck_emprega_horarios
        CHECK (horario_ini < horario_fim)
);



CREATE TABLE cliente (
    cod_cliente INTEGER GENERATED ALWAYS AS IDENTITY,
    nome        VARCHAR(150) NOT NULL,
    cpf         CHAR(11) NOT NULL,
    rg          VARCHAR(20) NOT NULL,
    endereco    VARCHAR(200) NOT NULL,

    CONSTRAINT pk_cliente
        PRIMARY KEY (cod_cliente),

    CONSTRAINT uq_cliente_cpf
        UNIQUE (cpf),

    CONSTRAINT uq_cliente_rg
        UNIQUE (rg),

    CONSTRAINT ck_cliente_cpf
        CHECK (cpf ~ '^[0-9]{11}$')
);


CREATE TABLE telefone_cliente (
    cod_cliente INTEGER NOT NULL,
    telefone    VARCHAR(20) NOT NULL,

    CONSTRAINT pk_telefone_cliente
        PRIMARY KEY (cod_cliente, telefone),

    CONSTRAINT fk_telefone_cliente_cliente
        FOREIGN KEY (cod_cliente)
        REFERENCES cliente (cod_cliente)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT ck_telefone_cliente
        CHECK (telefone ~ '^[0-9()+ -]{8,20}$')
);


CREATE TABLE servico (
    nome VARCHAR(100) NOT NULL,

    CONSTRAINT pk_servico
        PRIMARY KEY (nome)
);


CREATE TABLE transporte (
    nome_servico VARCHAR(100) NOT NULL,
    prec_acres   NUMERIC(8, 2) NOT NULL,
    limite       NUMERIC(12, 2) NOT NULL,

    CONSTRAINT pk_transporte
        PRIMARY KEY (nome_servico),

    CONSTRAINT fk_transporte_servico
        FOREIGN KEY (nome_servico)
        REFERENCES servico (nome)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT ck_transporte_acrescimo
        CHECK (prec_acres >= 0),

    CONSTRAINT ck_transporte_limite
        CHECK (limite > 0)
);


CREATE TABLE guindaste (
    nome_servico VARCHAR(100) NOT NULL,
    base         NUMERIC(10, 2) NOT NULL,
    altura       NUMERIC(10, 2) NOT NULL,
    prec_acres   NUMERIC(8, 2) NOT NULL,
    limite       NUMERIC(10, 2) NOT NULL,

    CONSTRAINT pk_guindaste
        PRIMARY KEY (nome_servico),

    CONSTRAINT fk_guindaste_servico
        FOREIGN KEY (nome_servico)
        REFERENCES servico (nome)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT ck_guindaste_base
        CHECK (base > 0),

    CONSTRAINT ck_guindaste_altura
        CHECK (altura > 0),

    CONSTRAINT ck_guindaste_acrescimo
        CHECK (prec_acres >= 0),

    CONSTRAINT ck_guindaste_limite
        CHECK (limite > 0),

    CONSTRAINT ck_guindaste_limite_altura
        CHECK (limite <= altura)
);

CREATE TABLE cidade (
    nome VARCHAR(100) NOT NULL,
    uf   CHAR(2) NOT NULL,

    CONSTRAINT pk_cidade
        PRIMARY KEY (nome, uf),

    CONSTRAINT ck_cidade_uf
        CHECK (
            uf = UPPER(uf)
            AND uf ~ '^[A-Z]{2}$'
        )
);



CREATE TABLE oferece (
    nome_emp     VARCHAR(100) NOT NULL,
    nome_servico VARCHAR(100) NOT NULL,
    nome_cidade  VARCHAR(100) NOT NULL,
    uf           CHAR(2) NOT NULL,
    preco_hora   NUMERIC(12, 2) NOT NULL,

    CONSTRAINT pk_oferece
        PRIMARY KEY (
            nome_emp,
            nome_servico,
            nome_cidade,
            uf
        ),

    CONSTRAINT fk_oferece_empresa
        FOREIGN KEY (nome_emp)
        REFERENCES empresa (nome_emp)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_oferece_servico
        FOREIGN KEY (nome_servico)
        REFERENCES servico (nome)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_oferece_cidade
        FOREIGN KEY (nome_cidade, uf)
        REFERENCES cidade (nome, uf)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT ck_oferece_preco_hora
        CHECK (preco_hora >= 0)
);


CREATE TABLE pedido (
    cod_pedido  INTEGER GENERATED ALWAYS AS IDENTITY,
    data_sol    DATE NOT NULL DEFAULT CURRENT_DATE,
    data_res    DATE,
    status      VARCHAR(30) NOT NULL DEFAULT 'PENDENTE',
    preco_tot   NUMERIC(12, 2) NOT NULL DEFAULT 0,
    cod_cliente INTEGER NOT NULL,
    nome_emp    VARCHAR(100) NOT NULL,

    CONSTRAINT pk_pedido
        PRIMARY KEY (cod_pedido),

    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (cod_cliente)
        REFERENCES cliente (cod_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_pedido_empresa
        FOREIGN KEY (nome_emp)
        REFERENCES empresa (nome_emp)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT ck_pedido_preco_total
        CHECK (preco_tot >= 0),

    CONSTRAINT ck_pedido_datas
        CHECK (
            data_res IS NULL
            OR data_res >= data_sol
        ),

    CONSTRAINT ck_pedido_status
        CHECK (
            status IN (
                'PENDENTE',
                'ACEITO',
                'REJEITADO',
                'CANCELADO',
                'CONCLUIDO'
            )
        ),

    CONSTRAINT ck_pedido_resolucao
        CHECK (
            (
                status = 'PENDENTE'
                AND data_res IS NULL
            )
            OR
            (
                status <> 'PENDENTE'
                AND data_res IS NOT NULL
            )
        )
);


CREATE TABLE compoe (
    cod_pedido        INTEGER NOT NULL,
    nome_servico      VARCHAR(100) NOT NULL,

    nome_cidade       VARCHAR(100) NOT NULL,
    uf                CHAR(2) NOT NULL,

    data_real         DATE,
    tempo_exec        INTERVAL,

    end_part          VARCHAR(200),
    end_che           VARCHAR(200),

    peso_carga        NUMERIC(12, 2),
    altura_utilizada  NUMERIC(10, 2),

    preco             NUMERIC(12, 2) NOT NULL DEFAULT 0,

    CONSTRAINT pk_compoe
        PRIMARY KEY (cod_pedido, nome_servico),

    CONSTRAINT fk_compoe_pedido
        FOREIGN KEY (cod_pedido)
        REFERENCES pedido (cod_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_compoe_servico
        FOREIGN KEY (nome_servico)
        REFERENCES servico (nome)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_compoe_cidade
        FOREIGN KEY (nome_cidade, uf)
        REFERENCES cidade (nome, uf)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT ck_compoe_uf
        CHECK (
            uf = UPPER(uf)
            AND uf ~ '^[A-Z]{2}$'
        ),

    CONSTRAINT ck_compoe_tempo
        CHECK (
            tempo_exec IS NULL
            OR tempo_exec > INTERVAL '0 seconds'
        ),

    CONSTRAINT ck_compoe_peso
        CHECK (
            peso_carga IS NULL
            OR peso_carga >= 0
        ),

    CONSTRAINT ck_compoe_altura
        CHECK (
            altura_utilizada IS NULL
            OR altura_utilizada >= 0
        ),

    CONSTRAINT ck_compoe_preco
        CHECK (preco >= 0)
);



CREATE TABLE trabalha_em (
    cpf_func   CHAR(11) NOT NULL,
    cod_pedido INTEGER NOT NULL,

    CONSTRAINT pk_trabalha_em
        PRIMARY KEY (cpf_func, cod_pedido),

    CONSTRAINT fk_trabalha_em_funcionario
        FOREIGN KEY (cpf_func)
        REFERENCES funcionario (cpf)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_trabalha_em_pedido
        FOREIGN KEY (cod_pedido)
        REFERENCES pedido (cod_pedido)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);