-- =====================================================================
-- PartsLink - PARTE 04b (ALTERNATIVA): Auditoria por procedures
-- Use quando o servidor NÃO permite criar triggers (erro 1419: sem SUPER e com
-- log binário ligado, comum em servidores de faculdade).
-- Requer: 01, 02, 03 e as duas tabelas do 04 (audit_log e log_acesso).
-- Em vez de o banco registrar sozinho (trigger), o app chama estas procedures,
-- que fazem a alteração E gravam o histórico na mesma operação.
-- =====================================================================

DELIMITER $$

-- Registra uma linha em audit_log (uso interno das outras procedures)
CREATE PROCEDURE sp_audit_registrar(
    IN p_tabela VARCHAR(64), IN p_operacao VARCHAR(10), IN p_id_registro VARCHAR(50),
    IN p_antigos JSON, IN p_novos JSON, IN p_id_usuario_app INT UNSIGNED)
BEGIN
    INSERT INTO audit_log (tabela, operacao, id_registro, dados_antigos, dados_novos, id_usuario_app, usuario_banco)
    VALUES (p_tabela, p_operacao, p_id_registro, p_antigos, p_novos, p_id_usuario_app, USER());
END$$

-- Altera o status de um pedido e audita
CREATE PROCEDURE sp_pedido_atualizar_status(
    IN p_id_pedido INT UNSIGNED, IN p_novo_status VARCHAR(20), IN p_id_usuario_app INT UNSIGNED)
BEGIN
    DECLARE v_antigo VARCHAR(20);
    SELECT status INTO v_antigo FROM pedido WHERE id_pedido = p_id_pedido;
    UPDATE pedido SET status = p_novo_status WHERE id_pedido = p_id_pedido;
    CALL sp_audit_registrar('pedido', 'UPDATE', p_id_pedido,
        JSON_OBJECT('status', v_antigo), JSON_OBJECT('status', p_novo_status), p_id_usuario_app);
END$$

-- Altera preço e estoque de uma oferta e audita
CREATE PROCEDURE sp_oferta_atualizar(
    IN p_id_oferta INT UNSIGNED, IN p_preco DECIMAL(10,2), IN p_estoque INT UNSIGNED, IN p_id_usuario_app INT UNSIGNED)
BEGIN
    DECLARE v_preco DECIMAL(10,2);
    DECLARE v_estoque INT UNSIGNED;
    SELECT preco, quantidade_estoque INTO v_preco, v_estoque FROM oferta WHERE id_oferta = p_id_oferta;
    UPDATE oferta SET preco = p_preco, quantidade_estoque = p_estoque WHERE id_oferta = p_id_oferta;
    CALL sp_audit_registrar('oferta', 'UPDATE', p_id_oferta,
        JSON_OBJECT('preco', v_preco, 'quantidade_estoque', v_estoque),
        JSON_OBJECT('preco', p_preco, 'quantidade_estoque', p_estoque), p_id_usuario_app);
END$$

-- Altera dados do usuário e audita (a senha nunca vai para o log)
CREATE PROCEDURE sp_usuario_atualizar(
    IN p_id_usuario INT UNSIGNED, IN p_nome VARCHAR(120), IN p_telefone VARCHAR(20), IN p_id_usuario_app INT UNSIGNED)
BEGIN
    DECLARE v_nome VARCHAR(120);
    DECLARE v_telefone VARCHAR(20);
    SELECT nome, telefone INTO v_nome, v_telefone FROM usuario WHERE id_usuario = p_id_usuario;
    UPDATE usuario SET nome = p_nome, telefone = p_telefone WHERE id_usuario = p_id_usuario;
    CALL sp_audit_registrar('usuario', 'UPDATE', p_id_usuario,
        JSON_OBJECT('nome', v_nome, 'telefone', v_telefone),
        JSON_OBJECT('nome', p_nome, 'telefone', p_telefone), p_id_usuario_app);
END$$

DELIMITER ;

-- Exemplo de uso:
-- CALL sp_pedido_atualizar_status(1, 'PAGO', 1);
-- SELECT * FROM audit_log;
