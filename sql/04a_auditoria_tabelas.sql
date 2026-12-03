-- =====================================================================
-- PartsLink - PARTE 04a: Auditoria - tabelas (audit_log e log_acesso)
-- Requer: 01, 02 e 03
-- A gravação do histórico é feita pelas procedures (04b) OU pelas triggers (04c).
-- =====================================================================

-- ---------------------------------------------------------------------
-- audit_log: histórico de alterações nas tabelas críticas
-- ---------------------------------------------------------------------
CREATE TABLE audit_log (
    id_log         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do log',
    tabela         VARCHAR(64)     NOT NULL COMMENT 'Tabela alterada',
    operacao       ENUM('INSERT','UPDATE','DELETE') NOT NULL COMMENT 'Tipo da operação',
    id_registro    VARCHAR(50)     NOT NULL COMMENT 'Chave primária do registro alterado',
    dados_antigos  JSON            NULL     COMMENT 'Valores antes da alteração (sem senha)',
    dados_novos    JSON            NULL     COMMENT 'Valores depois da alteração (sem senha)',
    id_usuario_app INT UNSIGNED    NULL     COMMENT 'Usuário do app que fez a alteração (variável @usuario_app)',
    usuario_banco  VARCHAR(100)    NOT NULL COMMENT 'Usuário do MySQL que executou o comando',
    data_hora      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Momento da alteração',
    PRIMARY KEY (id_log)
) ENGINE=InnoDB COMMENT='Trilha de auditoria de alterações';

-- ---------------------------------------------------------------------
-- log_acesso: eventos de acesso e de consulta a dados pessoais
-- ---------------------------------------------------------------------
CREATE TABLE log_acesso (
    id_acesso   BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do evento',
    id_usuario  INT UNSIGNED    NULL     COMMENT 'FK: usuário (NULL se o e-mail não existe)',
    evento      ENUM('LOGIN_OK','LOGIN_FALHA','LOGOUT','CONSULTA_DADOS_PESSOAIS','EXPORTACAO_DADOS') NOT NULL COMMENT 'Tipo do evento',
    ip          VARCHAR(45)     NULL     COMMENT 'Endereço IP de origem',
    detalhes    VARCHAR(255)    NULL     COMMENT 'Informações adicionais',
    data_hora   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Momento do evento',
    PRIMARY KEY (id_acesso),
    CONSTRAINT fk_acesso_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB COMMENT='Registro de acessos ao sistema';
