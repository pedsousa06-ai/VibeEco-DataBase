-- ============================================================
-- Níveis do usuário (1 a 50) e avanço automático de nível pelo XP
-- Base: Documento_Progressao_Niveis_VibeEco (Gabriel Melo, 16/11/2026).
-- Os valores de xp_necessario são CUMULATIVOS (total de XP para entrar no nível).
--
-- O que faz:
--   1. cadastra/atualiza os 50 níveis em tbl_level_user (pode rodar mais de uma vez);
--   2. cria triggers em tbl_usuario: sempre que total_xp muda (ou o usuário é criado),
--      id_level passa a ser o maior nível cujo xp_necessario é <= total_xp;
--   3. recalcula o nível de todos os usuários que já existem.
-- Rode DEPOIS do Creates.sql (e do Inserts.sql). Use no cliente mysql ou abra no Workbench e execute tudo.
-- ============================================================
USE db_vibeEco_2026;

-- 1. Níveis: atualiza nome/XP dos que já existem (pelo numero_level) e insere os que faltam
UPDATE tbl_level_user l
INNER JOIN (
    SELECT 1 AS numero_level, 'Iniciante' AS nome, 0 AS xp_necessario UNION ALL
    SELECT 2 AS numero_level, 'Intermediário' AS nome, 500 AS xp_necessario UNION ALL
    SELECT 3 AS numero_level, 'Avançado' AS nome, 1200 AS xp_necessario UNION ALL
    SELECT 4 AS numero_level, 'Ecoaprendiz' AS nome, 2000 AS xp_necessario UNION ALL
    SELECT 5 AS numero_level, 'Semente Verde' AS nome, 2900 AS xp_necessario UNION ALL
    SELECT 6 AS numero_level, 'Guardião das Águas' AS nome, 3900 AS xp_necessario UNION ALL
    SELECT 7 AS numero_level, 'Protetor da Fauna' AS nome, 5000 AS xp_necessario UNION ALL
    SELECT 8 AS numero_level, 'Amigo da Flora' AS nome, 6200 AS xp_necessario UNION ALL
    SELECT 9 AS numero_level, 'Reciclador Nato' AS nome, 7500 AS xp_necessario UNION ALL
    SELECT 10 AS numero_level, 'Consciência Verde' AS nome, 8900 AS xp_necessario UNION ALL
    SELECT 11 AS numero_level, 'Agente Sustentável' AS nome, 10400 AS xp_necessario UNION ALL
    SELECT 12 AS numero_level, 'Cultivador do Bem' AS nome, 12000 AS xp_necessario UNION ALL
    SELECT 13 AS numero_level, 'Defensor da Natureza' AS nome, 13700 AS xp_necessario UNION ALL
    SELECT 14 AS numero_level, 'Ecoexplorador' AS nome, 15500 AS xp_necessario UNION ALL
    SELECT 15 AS numero_level, 'Guardião das Florestas' AS nome, 17400 AS xp_necessario UNION ALL
    SELECT 16 AS numero_level, 'Mestre da Reciclagem' AS nome, 19400 AS xp_necessario UNION ALL
    SELECT 17 AS numero_level, 'Protetor dos Oceanos' AS nome, 21500 AS xp_necessario UNION ALL
    SELECT 18 AS numero_level, 'Embaixador Verde' AS nome, 23700 AS xp_necessario UNION ALL
    SELECT 19 AS numero_level, 'Visionário Sustentável' AS nome, 26000 AS xp_necessario UNION ALL
    SELECT 20 AS numero_level, 'Herói do Planeta' AS nome, 28400 AS xp_necessario UNION ALL
    SELECT 21 AS numero_level, 'Guardião da Biodiversidade' AS nome, 30900 AS xp_necessario UNION ALL
    SELECT 22 AS numero_level, 'Especialista em Reuso' AS nome, 33500 AS xp_necessario UNION ALL
    SELECT 23 AS numero_level, 'Líder da Sustentabilidade' AS nome, 36200 AS xp_necessario UNION ALL
    SELECT 24 AS numero_level, 'Protetor dos Biomas' AS nome, 39000 AS xp_necessario UNION ALL
    SELECT 25 AS numero_level, 'Mestre da Economia Circular' AS nome, 41900 AS xp_necessario UNION ALL
    SELECT 26 AS numero_level, 'Defensor do Clima' AS nome, 44900 AS xp_necessario UNION ALL
    SELECT 27 AS numero_level, 'Guardião da Vida' AS nome, 48000 AS xp_necessario UNION ALL
    SELECT 28 AS numero_level, 'Ecoestrategista' AS nome, 51200 AS xp_necessario UNION ALL
    SELECT 29 AS numero_level, 'Sentinela Ambiental' AS nome, 54500 AS xp_necessario UNION ALL
    SELECT 30 AS numero_level, 'Campeão da Natureza' AS nome, 57900 AS xp_necessario UNION ALL
    SELECT 31 AS numero_level, 'Arquiteto Verde' AS nome, 61400 AS xp_necessario UNION ALL
    SELECT 32 AS numero_level, 'Guardião dos Ecossistemas' AS nome, 65000 AS xp_necessario UNION ALL
    SELECT 33 AS numero_level, 'Mestre da Energia Limpa' AS nome, 68700 AS xp_necessario UNION ALL
    SELECT 34 AS numero_level, 'Embaixador dos Biomas' AS nome, 72500 AS xp_necessario UNION ALL
    SELECT 35 AS numero_level, 'Protetor do Futuro' AS nome, 76400 AS xp_necessario UNION ALL
    SELECT 36 AS numero_level, 'Lenda Sustentável' AS nome, 80400 AS xp_necessario UNION ALL
    SELECT 37 AS numero_level, 'Guardião Planetário' AS nome, 84500 AS xp_necessario UNION ALL
    SELECT 38 AS numero_level, 'Mestre da Regeneração' AS nome, 88700 AS xp_necessario UNION ALL
    SELECT 39 AS numero_level, 'Ícone Ecológico' AS nome, 93000 AS xp_necessario UNION ALL
    SELECT 40 AS numero_level, 'Herói da Terra' AS nome, 97400 AS xp_necessario UNION ALL
    SELECT 41 AS numero_level, 'Guardião da Harmonia' AS nome, 101900 AS xp_necessario UNION ALL
    SELECT 42 AS numero_level, 'Lenda dos Oceanos' AS nome, 106500 AS xp_necessario UNION ALL
    SELECT 43 AS numero_level, 'Guardião das Gerações' AS nome, 111200 AS xp_necessario UNION ALL
    SELECT 44 AS numero_level, 'Mestre do Equilíbrio' AS nome, 116000 AS xp_necessario UNION ALL
    SELECT 45 AS numero_level, 'Protetor Supremo da Terra' AS nome, 120900 AS xp_necessario UNION ALL
    SELECT 46 AS numero_level, 'Ícone da Regeneração' AS nome, 125900 AS xp_necessario UNION ALL
    SELECT 47 AS numero_level, 'Guardião da Esperança' AS nome, 131000 AS xp_necessario UNION ALL
    SELECT 48 AS numero_level, 'Lenda Viva do Planeta' AS nome, 136200 AS xp_necessario UNION ALL
    SELECT 49 AS numero_level, 'Guardião do Planeta' AS nome, 141500 AS xp_necessario UNION ALL
    SELECT 50 AS numero_level, 'Lenda da Sustentabilidade' AS nome, 146900 AS xp_necessario
) n ON n.numero_level = l.numero_level
SET l.nome = n.nome, l.xp_necessario = n.xp_necessario
WHERE l.id > 0; -- o WHERE com a chave primária evita o erro 1175 (safe update mode do Workbench)

INSERT INTO tbl_level_user (nome, numero_level, xp_necessario)
SELECT n.nome, n.numero_level, n.xp_necessario
FROM (
    SELECT 1 AS numero_level, 'Iniciante' AS nome, 0 AS xp_necessario UNION ALL
    SELECT 2 AS numero_level, 'Intermediário' AS nome, 500 AS xp_necessario UNION ALL
    SELECT 3 AS numero_level, 'Avançado' AS nome, 1200 AS xp_necessario UNION ALL
    SELECT 4 AS numero_level, 'Ecoaprendiz' AS nome, 2000 AS xp_necessario UNION ALL
    SELECT 5 AS numero_level, 'Semente Verde' AS nome, 2900 AS xp_necessario UNION ALL
    SELECT 6 AS numero_level, 'Guardião das Águas' AS nome, 3900 AS xp_necessario UNION ALL
    SELECT 7 AS numero_level, 'Protetor da Fauna' AS nome, 5000 AS xp_necessario UNION ALL
    SELECT 8 AS numero_level, 'Amigo da Flora' AS nome, 6200 AS xp_necessario UNION ALL
    SELECT 9 AS numero_level, 'Reciclador Nato' AS nome, 7500 AS xp_necessario UNION ALL
    SELECT 10 AS numero_level, 'Consciência Verde' AS nome, 8900 AS xp_necessario UNION ALL
    SELECT 11 AS numero_level, 'Agente Sustentável' AS nome, 10400 AS xp_necessario UNION ALL
    SELECT 12 AS numero_level, 'Cultivador do Bem' AS nome, 12000 AS xp_necessario UNION ALL
    SELECT 13 AS numero_level, 'Defensor da Natureza' AS nome, 13700 AS xp_necessario UNION ALL
    SELECT 14 AS numero_level, 'Ecoexplorador' AS nome, 15500 AS xp_necessario UNION ALL
    SELECT 15 AS numero_level, 'Guardião das Florestas' AS nome, 17400 AS xp_necessario UNION ALL
    SELECT 16 AS numero_level, 'Mestre da Reciclagem' AS nome, 19400 AS xp_necessario UNION ALL
    SELECT 17 AS numero_level, 'Protetor dos Oceanos' AS nome, 21500 AS xp_necessario UNION ALL
    SELECT 18 AS numero_level, 'Embaixador Verde' AS nome, 23700 AS xp_necessario UNION ALL
    SELECT 19 AS numero_level, 'Visionário Sustentável' AS nome, 26000 AS xp_necessario UNION ALL
    SELECT 20 AS numero_level, 'Herói do Planeta' AS nome, 28400 AS xp_necessario UNION ALL
    SELECT 21 AS numero_level, 'Guardião da Biodiversidade' AS nome, 30900 AS xp_necessario UNION ALL
    SELECT 22 AS numero_level, 'Especialista em Reuso' AS nome, 33500 AS xp_necessario UNION ALL
    SELECT 23 AS numero_level, 'Líder da Sustentabilidade' AS nome, 36200 AS xp_necessario UNION ALL
    SELECT 24 AS numero_level, 'Protetor dos Biomas' AS nome, 39000 AS xp_necessario UNION ALL
    SELECT 25 AS numero_level, 'Mestre da Economia Circular' AS nome, 41900 AS xp_necessario UNION ALL
    SELECT 26 AS numero_level, 'Defensor do Clima' AS nome, 44900 AS xp_necessario UNION ALL
    SELECT 27 AS numero_level, 'Guardião da Vida' AS nome, 48000 AS xp_necessario UNION ALL
    SELECT 28 AS numero_level, 'Ecoestrategista' AS nome, 51200 AS xp_necessario UNION ALL
    SELECT 29 AS numero_level, 'Sentinela Ambiental' AS nome, 54500 AS xp_necessario UNION ALL
    SELECT 30 AS numero_level, 'Campeão da Natureza' AS nome, 57900 AS xp_necessario UNION ALL
    SELECT 31 AS numero_level, 'Arquiteto Verde' AS nome, 61400 AS xp_necessario UNION ALL
    SELECT 32 AS numero_level, 'Guardião dos Ecossistemas' AS nome, 65000 AS xp_necessario UNION ALL
    SELECT 33 AS numero_level, 'Mestre da Energia Limpa' AS nome, 68700 AS xp_necessario UNION ALL
    SELECT 34 AS numero_level, 'Embaixador dos Biomas' AS nome, 72500 AS xp_necessario UNION ALL
    SELECT 35 AS numero_level, 'Protetor do Futuro' AS nome, 76400 AS xp_necessario UNION ALL
    SELECT 36 AS numero_level, 'Lenda Sustentável' AS nome, 80400 AS xp_necessario UNION ALL
    SELECT 37 AS numero_level, 'Guardião Planetário' AS nome, 84500 AS xp_necessario UNION ALL
    SELECT 38 AS numero_level, 'Mestre da Regeneração' AS nome, 88700 AS xp_necessario UNION ALL
    SELECT 39 AS numero_level, 'Ícone Ecológico' AS nome, 93000 AS xp_necessario UNION ALL
    SELECT 40 AS numero_level, 'Herói da Terra' AS nome, 97400 AS xp_necessario UNION ALL
    SELECT 41 AS numero_level, 'Guardião da Harmonia' AS nome, 101900 AS xp_necessario UNION ALL
    SELECT 42 AS numero_level, 'Lenda dos Oceanos' AS nome, 106500 AS xp_necessario UNION ALL
    SELECT 43 AS numero_level, 'Guardião das Gerações' AS nome, 111200 AS xp_necessario UNION ALL
    SELECT 44 AS numero_level, 'Mestre do Equilíbrio' AS nome, 116000 AS xp_necessario UNION ALL
    SELECT 45 AS numero_level, 'Protetor Supremo da Terra' AS nome, 120900 AS xp_necessario UNION ALL
    SELECT 46 AS numero_level, 'Ícone da Regeneração' AS nome, 125900 AS xp_necessario UNION ALL
    SELECT 47 AS numero_level, 'Guardião da Esperança' AS nome, 131000 AS xp_necessario UNION ALL
    SELECT 48 AS numero_level, 'Lenda Viva do Planeta' AS nome, 136200 AS xp_necessario UNION ALL
    SELECT 49 AS numero_level, 'Guardião do Planeta' AS nome, 141500 AS xp_necessario UNION ALL
    SELECT 50 AS numero_level, 'Lenda da Sustentabilidade' AS nome, 146900 AS xp_necessario
) n
WHERE NOT EXISTS (SELECT 1 FROM tbl_level_user l WHERE l.numero_level = n.numero_level);

-- 2. Triggers: o nível acompanha o XP, não importa por onde o XP entrou (procedure, API ou script)
DROP TRIGGER IF EXISTS tgrUsuarioNivelInsert;
DROP TRIGGER IF EXISTS tgrUsuarioNivelUpdate;

DELIMITER $$
CREATE TRIGGER tgrUsuarioNivelInsert
BEFORE INSERT ON tbl_usuario
FOR EACH ROW
BEGIN
    SET NEW.id_level = (
        SELECT l.id FROM tbl_level_user l
        WHERE l.xp_necessario <= COALESCE(NEW.total_xp, 0)
        ORDER BY l.xp_necessario DESC, l.numero_level DESC
        LIMIT 1
    );
END$$

CREATE TRIGGER tgrUsuarioNivelUpdate
BEFORE UPDATE ON tbl_usuario
FOR EACH ROW
BEGIN
    IF NOT (NEW.total_xp <=> OLD.total_xp) OR NEW.id_level IS NULL THEN
        SET NEW.id_level = (
            SELECT l.id FROM tbl_level_user l
            WHERE l.xp_necessario <= COALESCE(NEW.total_xp, 0)
            ORDER BY l.xp_necessario DESC, l.numero_level DESC
            LIMIT 1
        );
    END IF;
END$$
DELIMITER ;

-- 3. Corrige quem já estava com o nível errado (total_xp = total_xp não dispara o trigger, por isso o UPDATE direto)
UPDATE tbl_usuario u
SET u.id_level = (
    SELECT l.id FROM tbl_level_user l
    WHERE l.xp_necessario <= COALESCE(u.total_xp, 0)
    ORDER BY l.xp_necessario DESC, l.numero_level DESC
    LIMIT 1
)
WHERE u.id > 0; -- idem: WHERE com a chave primária por causa do safe update mode
