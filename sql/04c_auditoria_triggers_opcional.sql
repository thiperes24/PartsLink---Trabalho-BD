-- =====================================================================
-- PartsLink - PARTE 04c (OPCIONAL): Auditoria automática por triggers
-- Requer: 01 a 03 e 04a.
-- ATENÇÃO 1: criar triggers exige o privilégio SUPER quando o servidor tem log
--            binário ligado (erro 1419). Em servidores sem esse privilégio
--            (ex.: faculdade), use as procedures do 04b no lugar.
-- ATENÇÃO 2: use o 04b OU o 04c, não os dois, senão cada alteração é registrada
--            duas vezes no audit_log.
-- Uso no app: antes de alterar dados, execute  SET @usuario_app = <id do usuário logado>;
-- Rode este arquivo inteiro (ele usa DELIMITER).
-- =====================================================================

-- ---------------------------------------------------------------------
-- Triggers (mudam o delimitador para o ; dentro do corpo funcionar)
-- ---------------------------------------------------------------------
DELIMITER $$

-- usuario (a senha nunca vai para o log)
CREATE TRIGGER trg_usuario_ai AFTER INSERT ON usuario FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('usuario', 'INSERT', NEW.id_usuario,
            JSON_OBJECT('nome', NEW.nome, 'email', NEW.email, 'id_perfil', NEW.id_perfil, 'ativo', NEW.ativo),
            @usuario_app, USER());
END$$

CREATE TRIGGER trg_usuario_au AFTER UPDATE ON usuario FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_antigos, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('usuario', 'UPDATE', NEW.id_usuario,
            JSON_OBJECT('nome', OLD.nome, 'email', OLD.email, 'id_perfil', OLD.id_perfil, 'ativo', OLD.ativo, 'deletado_em', OLD.deletado_em),
            JSON_OBJECT('nome', NEW.nome, 'email', NEW.email, 'id_perfil', NEW.id_perfil, 'ativo', NEW.ativo, 'deletado_em', NEW.deletado_em),
            @usuario_app, USER());
END$$

CREATE TRIGGER trg_usuario_ad AFTER DELETE ON usuario FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_antigos, id_usuario_app, usuario_banco)
    VALUES ('usuario', 'DELETE', OLD.id_usuario,
            JSON_OBJECT('nome', OLD.nome, 'email', OLD.email, 'id_perfil', OLD.id_perfil),
            @usuario_app, USER());
END$$

-- pedido
CREATE TRIGGER trg_pedido_ai AFTER INSERT ON pedido FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('pedido', 'INSERT', NEW.id_pedido,
            JSON_OBJECT('id_usuario', NEW.id_usuario, 'status', NEW.status, 'valor_total', NEW.valor_total),
            @usuario_app, USER());
END$$

CREATE TRIGGER trg_pedido_au AFTER UPDATE ON pedido FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_antigos, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('pedido', 'UPDATE', NEW.id_pedido,
            JSON_OBJECT('status', OLD.status, 'valor_total', OLD.valor_total),
            JSON_OBJECT('status', NEW.status, 'valor_total', NEW.valor_total),
            @usuario_app, USER());
END$$

-- pagamento
CREATE TRIGGER trg_pagamento_ai AFTER INSERT ON pagamento FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('pagamento', 'INSERT', NEW.id_pagamento,
            JSON_OBJECT('id_pedido', NEW.id_pedido, 'metodo', NEW.metodo, 'status', NEW.status, 'valor', NEW.valor),
            @usuario_app, USER());
END$$

CREATE TRIGGER trg_pagamento_au AFTER UPDATE ON pagamento FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_antigos, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('pagamento', 'UPDATE', NEW.id_pagamento,
            JSON_OBJECT('status', OLD.status, 'valor', OLD.valor),
            JSON_OBJECT('status', NEW.status, 'valor', NEW.valor),
            @usuario_app, USER());
END$$

-- oferta (preço e estoque)
CREATE TRIGGER trg_oferta_au AFTER UPDATE ON oferta FOR EACH ROW
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_antigos, dados_novos, id_usuario_app, usuario_banco)
    VALUES ('oferta', 'UPDATE', NEW.id_oferta,
            JSON_OBJECT('preco', OLD.preco, 'quantidade_estoque', OLD.quantidade_estoque, 'ativo', OLD.ativo),
            JSON_OBJECT('preco', NEW.preco, 'quantidade_estoque', NEW.quantidade_estoque, 'ativo', NEW.ativo),
            @usuario_app, USER());
END$$

DELIMITER ;
