-- =====================================================================
-- PartsLink - PARTE 03: Cotações, pedidos, pagamentos e avaliações
-- Requer: 01 e 02
-- =====================================================================

-- ---------------------------------------------------------------------
-- cotacao: comprador pede preço de uma peça aos vendedores
-- ---------------------------------------------------------------------
CREATE TABLE cotacao (
    id_cotacao          INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador da cotação',
    id_usuario          INT UNSIGNED NOT NULL COMMENT 'FK: comprador que solicitou',
    id_peca             INT UNSIGNED NOT NULL COMMENT 'FK: peça cotada',
    id_veiculo_usuario  INT UNSIGNED NULL     COMMENT 'FK: veículo para o qual a peça é necessária',
    quantidade          INT UNSIGNED NOT NULL DEFAULT 1 COMMENT 'Quantidade desejada',
    observacao          VARCHAR(255) NULL     COMMENT 'Observações do comprador',
    status              ENUM('ABERTA','RESPONDIDA','ENCERRADA','CANCELADA') NOT NULL DEFAULT 'ABERTA' COMMENT 'Situação da cotação',
    criado_em           DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    PRIMARY KEY (id_cotacao),
    CONSTRAINT ck_cotacao_qtd CHECK (quantidade > 0),
    CONSTRAINT fk_cotacao_usuario FOREIGN KEY (id_usuario)         REFERENCES usuario (id_usuario),
    CONSTRAINT fk_cotacao_peca    FOREIGN KEY (id_peca)            REFERENCES peca (id_peca),
    CONSTRAINT fk_cotacao_veiculo FOREIGN KEY (id_veiculo_usuario) REFERENCES veiculo_usuario (id_veiculo_usuario)
) ENGINE=InnoDB COMMENT='Solicitações de cotação dos compradores';

-- ---------------------------------------------------------------------
-- cotacao_resposta: resposta de um vendedor a uma cotação
-- ---------------------------------------------------------------------
CREATE TABLE cotacao_resposta (
    id_resposta         INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador da resposta',
    id_cotacao          INT UNSIGNED  NOT NULL COMMENT 'FK: cotação respondida',
    id_vendedor         INT UNSIGNED  NOT NULL COMMENT 'FK: vendedor que respondeu',
    preco_ofertado      DECIMAL(10,2) NOT NULL COMMENT 'Preço unitário proposto',
    prazo_entrega_dias  SMALLINT UNSIGNED NOT NULL COMMENT 'Prazo de entrega em dias',
    mensagem            VARCHAR(255)  NULL     COMMENT 'Mensagem ao comprador',
    aceita              BOOLEAN       NOT NULL DEFAULT FALSE COMMENT 'Resposta aceita pelo comprador',
    criado_em           DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    PRIMARY KEY (id_resposta),
    UNIQUE KEY uq_resposta (id_cotacao, id_vendedor),
    CONSTRAINT ck_resposta_preco CHECK (preco_ofertado > 0),
    CONSTRAINT fk_resposta_cotacao  FOREIGN KEY (id_cotacao)  REFERENCES cotacao (id_cotacao),
    CONSTRAINT fk_resposta_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedor (id_vendedor)
) ENGINE=InnoDB COMMENT='Respostas dos vendedores às cotações';

-- ---------------------------------------------------------------------
-- pedido: compra realizada pelo comprador
-- ---------------------------------------------------------------------
CREATE TABLE pedido (
    id_pedido            INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador do pedido',
    id_usuario           INT UNSIGNED  NOT NULL COMMENT 'FK: comprador',
    id_endereco_entrega  INT UNSIGNED  NOT NULL COMMENT 'FK: endereço de entrega',
    status               ENUM('PENDENTE','PAGO','ENVIADO','ENTREGUE','CANCELADO') NOT NULL DEFAULT 'PENDENTE' COMMENT 'Situação do pedido',
    valor_total          DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Soma dos itens em reais',
    criado_em            DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do pedido',
    atualizado_em        DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Data da última alteração',
    PRIMARY KEY (id_pedido),
    CONSTRAINT ck_pedido_total CHECK (valor_total >= 0),
    CONSTRAINT fk_pedido_usuario  FOREIGN KEY (id_usuario)          REFERENCES usuario (id_usuario),
    CONSTRAINT fk_pedido_endereco FOREIGN KEY (id_endereco_entrega) REFERENCES endereco (id_endereco)
) ENGINE=InnoDB COMMENT='Pedidos de compra';

-- ---------------------------------------------------------------------
-- pedido_item: itens do pedido (cada item vem de uma oferta)
-- ---------------------------------------------------------------------
CREATE TABLE pedido_item (
    id_item         INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador do item',
    id_pedido       INT UNSIGNED  NOT NULL COMMENT 'FK: pedido',
    id_oferta       INT UNSIGNED  NOT NULL COMMENT 'FK: oferta comprada',
    quantidade      INT UNSIGNED  NOT NULL COMMENT 'Quantidade comprada',
    preco_unitario  DECIMAL(10,2) NOT NULL COMMENT 'Preço unitário no momento da compra',
    PRIMARY KEY (id_item),
    CONSTRAINT ck_item_qtd   CHECK (quantidade > 0),
    CONSTRAINT ck_item_preco CHECK (preco_unitario > 0),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido),
    CONSTRAINT fk_item_oferta FOREIGN KEY (id_oferta) REFERENCES oferta (id_oferta)
) ENGINE=InnoDB COMMENT='Itens dos pedidos';

-- ---------------------------------------------------------------------
-- pagamento: pagamento SIMULADO (não guarda dados de cartão)
-- ---------------------------------------------------------------------
CREATE TABLE pagamento (
    id_pagamento  INT UNSIGNED  NOT NULL AUTO_INCREMENT COMMENT 'Identificador do pagamento',
    id_pedido     INT UNSIGNED  NOT NULL COMMENT 'FK: pedido pago',
    metodo        ENUM('PIX','CARTAO','BOLETO') NOT NULL COMMENT 'Forma de pagamento (simulada)',
    status        ENUM('PENDENTE','APROVADO','RECUSADO','ESTORNADO') NOT NULL DEFAULT 'PENDENTE' COMMENT 'Situação do pagamento',
    valor         DECIMAL(12,2) NOT NULL COMMENT 'Valor pago em reais',
    pago_em       DATETIME      NULL     COMMENT 'Data da aprovação',
    criado_em     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    PRIMARY KEY (id_pagamento),
    CONSTRAINT ck_pagamento_valor CHECK (valor > 0),
    CONSTRAINT fk_pagamento_pedido FOREIGN KEY (id_pedido) REFERENCES pedido (id_pedido)
) ENGINE=InnoDB COMMENT='Pagamentos simulados dos pedidos';

-- ---------------------------------------------------------------------
-- avaliacao: o comprador avalia o vendedor após receber um item
-- ---------------------------------------------------------------------
CREATE TABLE avaliacao (
    id_avaliacao  INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador da avaliação',
    id_item       INT UNSIGNED NOT NULL COMMENT 'FK: item do pedido avaliado (uma avaliação por item)',
    id_usuario    INT UNSIGNED NOT NULL COMMENT 'FK: comprador que avaliou',
    id_vendedor   INT UNSIGNED NOT NULL COMMENT 'FK: vendedor avaliado',
    nota          TINYINT UNSIGNED NOT NULL COMMENT 'Nota de 1 a 5',
    comentario    VARCHAR(300) NULL     COMMENT 'Comentário opcional',
    criado_em     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    PRIMARY KEY (id_avaliacao),
    UNIQUE KEY uq_avaliacao_item (id_item),
    CONSTRAINT ck_avaliacao_nota CHECK (nota BETWEEN 1 AND 5),
    CONSTRAINT fk_aval_item     FOREIGN KEY (id_item)     REFERENCES pedido_item (id_item),
    CONSTRAINT fk_aval_usuario  FOREIGN KEY (id_usuario)  REFERENCES usuario (id_usuario),
    CONSTRAINT fk_aval_vendedor FOREIGN KEY (id_vendedor) REFERENCES vendedor (id_vendedor)
) ENGINE=InnoDB COMMENT='Avaliações de vendedores pelos compradores';
