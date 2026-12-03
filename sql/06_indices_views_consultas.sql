-- =====================================================================
-- PartsLink - PARTE 06: Índices, views e consultas de exemplo
-- Requer: 01 a 05
-- =====================================================================

-- ---------------------------------------------------------------------
-- Índices para acelerar as consultas mais usadas pelas telas
-- ---------------------------------------------------------------------
CREATE INDEX idx_oferta_peca        ON oferta (id_peca, ativo);
CREATE INDEX idx_peca_nome          ON peca (nome);
CREATE INDEX idx_pedido_usuario     ON pedido (id_usuario, status);
CREATE INDEX idx_cotacao_status     ON cotacao (status, id_peca);
CREATE INDEX idx_audit_tabela_data  ON audit_log (tabela, data_hora);
CREATE INDEX idx_acesso_usuario     ON log_acesso (id_usuario, data_hora);
CREATE INDEX idx_sol_status_prazo   ON solicitacao_titular (status, prazo_resposta);
CREATE INDEX idx_cons_usuario       ON consentimento (id_usuario, data_revogacao);

-- ---------------------------------------------------------------------
-- Views (consultas prontas que o app chama)
-- ---------------------------------------------------------------------

-- Tela "Resultados da busca" e "Detalhe da peça"
CREATE VIEW vw_ofertas_disponiveis AS
SELECT o.id_oferta, p.id_peca, p.nome AS peca, p.fabricante, c.nome AS categoria,
       v.nome_fantasia AS vendedor, v.nota_media, o.preco, o.condicao, o.quantidade_estoque
  FROM oferta o
  JOIN peca p            ON p.id_peca = o.id_peca
  JOIN categoria_peca c  ON c.id_categoria = p.id_categoria
  JOIN vendedor v        ON v.id_vendedor = o.id_vendedor
 WHERE o.ativo = TRUE AND p.ativo = TRUE AND v.aprovado = TRUE AND o.quantidade_estoque > 0;

-- Tela "Meus pedidos" (comprador) e "Pedidos recebidos" (vendedor)
CREATE VIEW vw_pedidos_detalhe AS
SELECT pe.id_pedido, pe.id_usuario AS id_comprador, pe.status, pe.criado_em,
       pi.id_item, pa.nome AS peca, pi.quantidade, pi.preco_unitario,
       (pi.quantidade * pi.preco_unitario) AS subtotal,
       o.id_vendedor
  FROM pedido pe
  JOIN pedido_item pi ON pi.id_pedido = pe.id_pedido
  JOIN oferta o       ON o.id_oferta = pi.id_oferta
  JOIN peca pa        ON pa.id_peca = o.id_peca;

-- Tela "Painel admin: solicitações LGPD" (mostra o que está perto de vencer)
CREATE VIEW vw_solicitacoes_pendentes AS
SELECT s.id_solicitacao, u.nome AS titular, s.tipo, s.status, s.data_solicitacao, s.prazo_resposta,
       DATEDIFF(s.prazo_resposta, CURDATE()) AS dias_restantes
  FROM solicitacao_titular s
  JOIN usuario u ON u.id_usuario = s.id_usuario
 WHERE s.status IN ('ABERTA','EM_ANALISE');

-- Tela "Painel admin: auditoria"
CREATE VIEW vw_auditoria_recente AS
SELECT a.id_log, a.data_hora, a.tabela, a.operacao, a.id_registro,
       a.dados_antigos, a.dados_novos, u.nome AS usuario_app
  FROM audit_log a
  LEFT JOIN usuario u ON u.id_usuario = a.id_usuario_app
 ORDER BY a.data_hora DESC;

-- ---------------------------------------------------------------------
-- Consultas de exemplo (SELECT, JOIN, WHERE, UPDATE, DELETE)
-- Servem como roteiro de demonstração; não alteram a estrutura.
-- ---------------------------------------------------------------------

-- 1) Peças compatíveis com o veículo de um usuário (JOIN + WHERE)
-- SELECT p.nome, p.fabricante
--   FROM veiculo_usuario vu
--   JOIN compatibilidade_peca_veiculo cp ON cp.id_modelo = vu.id_modelo
--   JOIN peca p ON p.id_peca = cp.id_peca
--  WHERE vu.id_usuario = 1;

-- 2) Ofertas de uma peça, da mais barata para a mais cara
-- SELECT vendedor, preco, condicao FROM vw_ofertas_disponiveis WHERE id_peca = 1 ORDER BY preco;

-- 3) Atualizar o status de um pedido (gera log em audit_log)
-- UPDATE pedido SET status = 'PAGO' WHERE id_pedido = 1;

-- 4) Exclusão lógica de um endereço
-- UPDATE endereco SET deletado_em = NOW() WHERE id_endereco = 1;

-- 5) Cancelar uma cotação que ainda não foi respondida
-- UPDATE cotacao SET status = 'CANCELADA' WHERE id_cotacao = 1 AND status = 'ABERTA';

-- 6) Remover uma resposta de cotação (DELETE)
-- DELETE FROM cotacao_resposta WHERE id_resposta = 1 AND aceita = FALSE;

-- 7) Atender direito de exclusão (LGPD)
-- CALL anonimizar_usuario(1);
