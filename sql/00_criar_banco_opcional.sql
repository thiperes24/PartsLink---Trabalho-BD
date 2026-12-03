-- =====================================================================
-- PartsLink - PARTE 00 (OPCIONAL): criar o banco de dados
-- Rode este arquivo apenas se você tiver permissão para criar bancos.
-- Se você já tem um banco/schema selecionado (ex.: no servidor da faculdade),
-- pule este arquivo e rode os demais direto nele.
-- Os arquivos 01 a 06 NÃO têm CREATE DATABASE nem USE: eles rodam no banco ativo.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS partslink
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE partslink;
