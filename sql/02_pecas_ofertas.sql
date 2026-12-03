-- =====================================================================
-- PartsLink - PARTE 02: Veículos, peças, vendedores e ofertas
-- Requer: 01_nucleo_usuarios.sql
-- =====================================================================

-- ---------------------------------------------------------------------
-- veiculo_modelo: catálogo de modelos de veículos
-- ---------------------------------------------------------------------
CREATE TABLE veiculo_modelo (
    id_modelo  INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador do modelo',
    marca      VARCHAR(50)   NOT NULL COMMENT 'Marca do veículo',
    modelo     VARCHAR(80)   NOT NULL COMMENT 'Modelo do veículo',
    ano        SMALLINT      NOT NULL COMMENT 'Ano do modelo',
    PRIMARY KEY (id_modelo),
    UNIQUE KEY uq_veiculo_modelo (marca, modelo, ano),
    CONSTRAINT ck_veiculo_ano CHECK (ano BETWEEN 1950 AND 2100)
) ENGINE=InnoDB COMMENT='Catálogo de modelos de veículos';

-- ---------------------------------------------------------------------
-- veiculo_usuario: veículos cadastrados pelo comprador
-- ---------------------------------------------------------------------
CREATE TABLE veiculo_usuario (
    id_veiculo_usuario INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do veículo do usuário',
    id_usuario         INT UNSIGNED NOT NULL COMMENT 'FK: dono do veículo',
    id_modelo          INT UNSIGNED NOT NULL COMMENT 'FK: modelo do veículo',
    apelido            VARCHAR(40)  NULL     COMMENT 'Apelido dado pelo usuário (ex.: Carro da família)',
    placa              VARCHAR(8)   NULL     COMMENT 'Placa (dado pessoal, opcional)',
    criado_em          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    deletado_em        DATETIME     NULL     COMMENT 'Exclusão lógica',
    PRIMARY KEY (id_veiculo_usuario),
    CONSTRAINT fk_vu_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario),
    CONSTRAINT fk_vu_modelo  FOREIGN KEY (id_modelo)  REFERENCES veiculo_modelo (id_modelo)
) ENGINE=InnoDB COMMENT='Veículos cadastrados pelos usuários';

-- ---------------------------------------------------------------------
-- categoria_peca: categorias (com subcategorias)
-- ---------------------------------------------------------------------
CREATE TABLE categoria_peca (
    id_categoria      INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador da categoria',
    id_categoria_pai  INT UNSIGNED NULL     COMMENT 'FK: categoria pai (NULL = categoria raiz)',
    nome              VARCHAR(80)  NOT NULL COMMENT 'Nome da categoria',
    PRIMARY KEY (id_categoria),
    UNIQUE KEY uq_categoria_nome (nome),
    CONSTRAINT fk_categoria_pai FOREIGN KEY (id_categoria_pai) REFERENCES categoria_peca (id_categoria)
) ENGINE=InnoDB COMMENT='Categorias de peças';

-- ---------------------------------------------------------------------
-- peca: catálogo de peças
-- ---------------------------------------------------------------------
CREATE TABLE peca (
    id_peca            INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador da peça',
    id_categoria       INT UNSIGNED NOT NULL COMMENT 'FK: categoria da peça',
    nome               VARCHAR(120) NOT NULL COMMENT 'Nome da peça',
    fabricante         VARCHAR(80)  NOT NULL COMMENT 'Fabricante da peça',
    codigo_fabricante  VARCHAR(50)  NOT NULL COMMENT 'Código da peça no fabricante',
    descricao          TEXT         NULL     COMMENT 'Descrição detalhada',
    ativo              BOOLEAN      NOT NULL DEFAULT TRUE COMMENT 'Peça ativa no catálogo',
    criado_em          DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    PRIMARY KEY (id_peca),
    UNIQUE KEY uq_peca_fabricante_codigo (fabricante, codigo_fabricante),
    CONSTRAINT fk_peca_categoria FOREIGN KEY (id_categoria) REFERENCES categoria_peca (id_categoria)
) ENGINE=InnoDB COMMENT='Catálogo de peças';

-- ---------------------------------------------------------------------
-- compatibilidade_peca_veiculo: quais peças servem em quais modelos (N:N)
-- ---------------------------------------------------------------------
CREATE TABLE compatibilidade_peca_veiculo (
    id_peca    INT UNSIGNED NOT NULL COMMENT 'FK: peça',
    id_modelo  INT UNSIGNED NOT NULL COMMENT 'FK: modelo de veículo compatível',
    PRIMARY KEY (id_peca, id_modelo),
    CONSTRAINT fk_comp_peca   FOREIGN KEY (id_peca)   REFERENCES peca (id_peca),
    CONSTRAINT fk_comp_modelo FOREIGN KEY (id_modelo) REFERENCES veiculo_modelo (id_modelo)
) ENGINE=InnoDB COMMENT='Compatibilidade entre peças e modelos de veículos';

-- ---------------------------------------------------------------------
-- vendedor: dados comerciais de um usuário com perfil VENDEDOR
-- ---------------------------------------------------------------------
CREATE TABLE vendedor (
    id_vendedor    INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador do vendedor',
    id_usuario     INT UNSIGNED  NOT NULL COMMENT 'FK: usuário responsável pela loja',
    razao_social   VARCHAR(150)  NOT NULL COMMENT 'Razão social',
    nome_fantasia  VARCHAR(100)  NOT NULL COMMENT 'Nome fantasia exibido aos compradores',
    cnpj           CHAR(14)      NOT NULL COMMENT 'CNPJ somente números',
    nota_media     DECIMAL(3,2)  NOT NULL DEFAULT 0.00 COMMENT 'Média das avaliações (0 a 5)',
    aprovado       BOOLEAN       NOT NULL DEFAULT FALSE COMMENT 'Cadastro aprovado pelo administrador',
    criado_em      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    PRIMARY KEY (id_vendedor),
    UNIQUE KEY uq_vendedor_usuario (id_usuario),
    UNIQUE KEY uq_vendedor_cnpj (cnpj),
    CONSTRAINT ck_vendedor_nota CHECK (nota_media BETWEEN 0 AND 5),
    CONSTRAINT fk_vendedor_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB COMMENT='Vendedores (lojas) cadastrados';

-- ---------------------------------------------------------------------
-- oferta: peça à venda por um vendedor (com preço e estoque)
-- ---------------------------------------------------------------------
CREATE TABLE oferta (
    id_oferta          INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador da oferta',
    id_vendedor        INT UNSIGNED  NOT NULL COMMENT 'FK: vendedor que anuncia',
    id_peca            INT UNSIGNED  NOT NULL COMMENT 'FK: peça anunciada',
    preco              DECIMAL(10,2) NOT NULL COMMENT 'Preço unitário em reais',
    quantidade_estoque INT UNSIGNED  NOT NULL DEFAULT 0 COMMENT 'Quantidade disponível em estoque',
    condicao           ENUM('NOVA','USADA','REMANUFATURADA') NOT NULL DEFAULT 'NOVA' COMMENT 'Condição da peça',
    ativo              BOOLEAN       NOT NULL DEFAULT TRUE COMMENT 'Oferta ativa',
    criado_em          DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    atualizado_em      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Data da última alteração',
    PRIMARY KEY (id_oferta),
    UNIQUE KEY uq_oferta (id_vendedor, id_peca, condicao),
    CONSTRAINT ck_oferta_preco CHECK (preco > 0),
    CONSTRAINT fk_oferta_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedor (id_vendedor),
    CONSTRAINT fk_oferta_peca     FOREIGN KEY (id_peca)     REFERENCES peca (id_peca)
) ENGINE=InnoDB COMMENT='Ofertas de peças por vendedor (preço e estoque)';
