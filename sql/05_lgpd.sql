-- =====================================================================
-- PartsLink - PARTE 05: LGPD (consentimentos, direitos do titular,
-- bases legais, anonimização e perfis de acesso)
-- Requer: 01 a 04
-- =====================================================================

-- ---------------------------------------------------------------------
-- termo_versao: versões dos termos e políticas aceitos pelos usuários
-- ---------------------------------------------------------------------
CREATE TABLE termo_versao (
    id_termo       INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador da versão do termo',
    tipo           ENUM('TERMOS_USO','POLITICA_PRIVACIDADE','MARKETING') NOT NULL COMMENT 'Tipo do documento',
    versao         VARCHAR(10)  NOT NULL COMMENT 'Número da versão (ex.: 1.0)',
    texto          TEXT         NOT NULL COMMENT 'Texto completo da versão',
    vigente_desde  DATE         NOT NULL COMMENT 'Data de início da vigência',
    PRIMARY KEY (id_termo),
    UNIQUE KEY uq_termo (tipo, versao)
) ENGINE=InnoDB COMMENT='Versões dos termos de uso e políticas de privacidade';

-- ---------------------------------------------------------------------
-- consentimento: aceite (ou revogação) do titular por finalidade
-- ---------------------------------------------------------------------
CREATE TABLE consentimento (
    id_consentimento INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do consentimento',
    id_usuario       INT UNSIGNED NOT NULL COMMENT 'FK: titular dos dados',
    id_termo         INT UNSIGNED NOT NULL COMMENT 'FK: versão do termo aceita',
    finalidade       VARCHAR(150) NOT NULL COMMENT 'Finalidade do tratamento consentido',
    aceito           BOOLEAN      NOT NULL COMMENT 'Aceitou (1) ou recusou (0)',
    data_aceite      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data da decisão',
    data_revogacao   DATETIME     NULL     COMMENT 'Data em que o titular revogou o consentimento',
    ip               VARCHAR(45)  NULL     COMMENT 'IP de origem do aceite (prova do consentimento)',
    PRIMARY KEY (id_consentimento),
    CONSTRAINT fk_cons_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario),
    CONSTRAINT fk_cons_termo   FOREIGN KEY (id_termo)   REFERENCES termo_versao (id_termo)
) ENGINE=InnoDB COMMENT='Consentimentos dos titulares (LGPD art. 8)';

-- ---------------------------------------------------------------------
-- solicitacao_titular: pedidos de direitos do titular (LGPD art. 18)
-- ---------------------------------------------------------------------
CREATE TABLE solicitacao_titular (
    id_solicitacao    INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador da solicitação',
    id_usuario        INT UNSIGNED NOT NULL COMMENT 'FK: titular que solicitou',
    tipo              ENUM('ACESSO','CORRECAO','EXCLUSAO','PORTABILIDADE','REVOGACAO_CONSENTIMENTO') NOT NULL COMMENT 'Direito exercido',
    status            ENUM('ABERTA','EM_ANALISE','CONCLUIDA','NEGADA') NOT NULL DEFAULT 'ABERTA' COMMENT 'Situação da solicitação',
    descricao         VARCHAR(300) NULL     COMMENT 'Detalhes informados pelo titular',
    data_solicitacao  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data do pedido',
    prazo_resposta    DATE         NOT NULL COMMENT 'Prazo limite para resposta',
    data_conclusao    DATETIME     NULL     COMMENT 'Data em que foi atendida ou negada',
    id_admin          INT UNSIGNED NULL     COMMENT 'FK: administrador responsável',
    resposta          VARCHAR(300) NULL     COMMENT 'Resposta dada ao titular',
    PRIMARY KEY (id_solicitacao),
    CONSTRAINT fk_sol_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario),
    CONSTRAINT fk_sol_admin   FOREIGN KEY (id_admin)   REFERENCES usuario (id_usuario)
) ENGINE=InnoDB COMMENT='Solicitações de direitos dos titulares (LGPD art. 18)';

-- ---------------------------------------------------------------------
-- base_legal_tratamento: registro das operações de tratamento (ROPA)
-- ---------------------------------------------------------------------
CREATE TABLE base_legal_tratamento (
    id_base              INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do registro',
    tabela_origem        VARCHAR(64)  NOT NULL COMMENT 'Tabela onde o dado fica armazenado',
    dado_pessoal         VARCHAR(100) NOT NULL COMMENT 'Dado pessoal tratado',
    finalidade           VARCHAR(200) NOT NULL COMMENT 'Para que o dado é usado',
    base_legal           ENUM('CONSENTIMENTO','CONTRATO','OBRIGACAO_LEGAL','LEGITIMO_INTERESSE') NOT NULL COMMENT 'Base legal (LGPD art. 7)',
    prazo_retencao_meses SMALLINT UNSIGNED NOT NULL COMMENT 'Tempo de guarda em meses',
    PRIMARY KEY (id_base),
    UNIQUE KEY uq_base (tabela_origem, dado_pessoal, finalidade)
) ENGINE=InnoDB COMMENT='Mapa de dados pessoais, finalidades e bases legais';

-- ---------------------------------------------------------------------
-- Procedure: anonimiza os dados pessoais de um usuário (direito de exclusão)
-- Os pedidos continuam existindo (obrigação legal/fiscal), sem identificar a pessoa.
-- Uso: CALL anonimizar_usuario(1);
-- ---------------------------------------------------------------------
DELIMITER $$

CREATE PROCEDURE anonimizar_usuario(IN p_id_usuario INT UNSIGNED)
BEGIN
    UPDATE usuario
       SET nome = 'USUARIO ANONIMIZADO',
           email = CONCAT('anonimo_', id_usuario, '@anonimizado.invalid'),
           senha_hash = '',
           cpf_criptografado = NULL,
           telefone = NULL,
           data_nascimento = NULL,
           ativo = FALSE,
           anonimizado_em = NOW(),
           deletado_em = NOW()
     WHERE id_usuario = p_id_usuario
       AND anonimizado_em IS NULL;

    UPDATE endereco
       SET cep = '00000000', logradouro = 'ANONIMIZADO', numero = 'S/N',
           complemento = NULL, bairro = 'ANONIMIZADO', deletado_em = NOW()
     WHERE id_usuario = p_id_usuario;

    UPDATE veiculo_usuario
       SET placa = NULL, apelido = NULL, deletado_em = NOW()
     WHERE id_usuario = p_id_usuario;

    UPDATE consentimento
       SET data_revogacao = NOW()
     WHERE id_usuario = p_id_usuario AND data_revogacao IS NULL;

    UPDATE solicitacao_titular
       SET status = 'CONCLUIDA', data_conclusao = NOW(),
           resposta = 'Dados pessoais anonimizados.'
     WHERE id_usuario = p_id_usuario AND tipo = 'EXCLUSAO' AND status IN ('ABERTA','EM_ANALISE');
END$$

DELIMITER ;

-- ---------------------------------------------------------------------
-- Perfis de acesso no MySQL (privilégio mínimo) - EXECUÇÃO OPCIONAL
-- Exige privilégios de administrador (CREATE ROLE, GRANT). Em servidores de aluno
-- (ex.: faculdade) dá erro 1227; por isso está comentado. Descomente se for administrador.
-- ---------------------------------------------------------------------
-- CREATE ROLE IF NOT EXISTS 'role_app_comprador', 'role_app_vendedor', 'role_admin_lgpd', 'role_auditor';

-- GRANT SELECT ON partslink.peca                         TO 'role_app_comprador', 'role_app_vendedor';
-- GRANT SELECT ON partslink.oferta                       TO 'role_app_comprador', 'role_app_vendedor';
-- GRANT SELECT, INSERT ON partslink.cotacao              TO 'role_app_comprador';
-- GRANT SELECT, INSERT, UPDATE ON partslink.pedido       TO 'role_app_comprador';
-- GRANT SELECT, INSERT ON partslink.pedido_item          TO 'role_app_comprador';
-- GRANT SELECT, INSERT, UPDATE ON partslink.oferta       TO 'role_app_vendedor';
-- GRANT SELECT, INSERT ON partslink.cotacao_resposta     TO 'role_app_vendedor';
-- GRANT SELECT, INSERT, UPDATE ON partslink.consentimento        TO 'role_admin_lgpd';
-- GRANT SELECT, UPDATE ON partslink.solicitacao_titular          TO 'role_admin_lgpd';
-- GRANT EXECUTE ON PROCEDURE partslink.anonimizar_usuario        TO 'role_admin_lgpd';
-- GRANT SELECT ON partslink.audit_log                    TO 'role_auditor';
-- GRANT SELECT ON partslink.log_acesso                   TO 'role_auditor';
