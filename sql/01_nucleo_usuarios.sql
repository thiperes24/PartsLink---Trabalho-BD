-- =====================================================================
-- PartsLink (projeto acadêmico) - Banco de Dados - MySQL 8
-- PARTE 01: Banco, perfis, usuários e endereços
-- Dados 100% fictícios. Nenhum dado real é armazenado neste projeto.
-- Rode no banco/schema já selecionado (ver 00_criar_banco_opcional.sql).
-- =====================================================================

-- ---------------------------------------------------------------------
-- perfil: papéis do sistema (COMPRADOR, VENDEDOR, ADMIN)
-- ---------------------------------------------------------------------
CREATE TABLE perfil (
    id_perfil   TINYINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do perfil',
    nome        VARCHAR(30)      NOT NULL COMMENT 'Nome do perfil: COMPRADOR, VENDEDOR ou ADMIN',
    descricao   VARCHAR(150)     NULL     COMMENT 'Descrição das permissões do perfil',
    PRIMARY KEY (id_perfil),
    UNIQUE KEY uq_perfil_nome (nome)
) ENGINE=InnoDB COMMENT='Perfis de acesso do sistema';

-- ---------------------------------------------------------------------
-- usuario: pessoa que acessa o sistema (dados pessoais - LGPD)
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario       INT UNSIGNED     NOT NULL AUTO_INCREMENT COMMENT 'Identificador do usuário',
    id_perfil        TINYINT UNSIGNED NOT NULL COMMENT 'FK: perfil do usuário',
    nome             VARCHAR(120)     NOT NULL COMMENT 'Nome completo (dado pessoal)',
    email            VARCHAR(150)     NOT NULL COMMENT 'E-mail de login (dado pessoal, único)',
    senha_hash       VARCHAR(255)     NOT NULL COMMENT 'Hash da senha (nunca a senha em texto)',
    cpf_criptografado VARBINARY(255)  NULL     COMMENT 'CPF criptografado com AES (dado pessoal sensível)',
    telefone         VARCHAR(20)      NULL     COMMENT 'Telefone de contato (dado pessoal)',
    data_nascimento  DATE             NULL     COMMENT 'Data de nascimento (dado pessoal)',
    ativo            BOOLEAN          NOT NULL DEFAULT TRUE COMMENT 'Conta ativa (1) ou inativa (0)',
    anonimizado_em   DATETIME         NULL     COMMENT 'Data em que os dados foram anonimizados (LGPD)',
    criado_em        DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    atualizado_em    DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Data da última alteração',
    deletado_em      DATETIME         NULL     COMMENT 'Exclusão lógica: data da exclusão (NULL = registro ativo)',
    PRIMARY KEY (id_usuario),
    UNIQUE KEY uq_usuario_email (email),
    CONSTRAINT fk_usuario_perfil FOREIGN KEY (id_perfil) REFERENCES perfil (id_perfil)
) ENGINE=InnoDB COMMENT='Usuários do sistema (compradores, vendedores e administradores)';

-- ---------------------------------------------------------------------
-- endereco: endereços do usuário (dado pessoal)
-- ---------------------------------------------------------------------
CREATE TABLE endereco (
    id_endereco  INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'Identificador do endereço',
    id_usuario   INT UNSIGNED NOT NULL COMMENT 'FK: dono do endereço',
    cep          CHAR(8)      NOT NULL COMMENT 'CEP somente números',
    logradouro   VARCHAR(150) NOT NULL COMMENT 'Rua, avenida etc.',
    numero       VARCHAR(10)  NOT NULL COMMENT 'Número (ou S/N)',
    complemento  VARCHAR(60)  NULL     COMMENT 'Complemento',
    bairro       VARCHAR(80)  NOT NULL COMMENT 'Bairro',
    cidade       VARCHAR(80)  NOT NULL COMMENT 'Cidade',
    uf           CHAR(2)      NOT NULL COMMENT 'Sigla do estado',
    principal    BOOLEAN      NOT NULL DEFAULT FALSE COMMENT 'Endereço principal do usuário',
    criado_em    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Data de criação do registro',
    deletado_em  DATETIME     NULL     COMMENT 'Exclusão lógica',
    PRIMARY KEY (id_endereco),
    CONSTRAINT fk_endereco_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario)
) ENGINE=InnoDB COMMENT='Endereços dos usuários';
