-- =====================================================================
-- triggers de exclusão - banco de dados db_vibeEco_2026
--
-- objetivo:
--   centralizar a remoção dos registros dependentes antes da exclusão
--   de uma missão vinculada ao usuário ou de um usuário.
--
-- observação:
--   as exclusões são feitas explicitamente pelas triggers. não é
--   necessário configurar on delete cascade nas relações tratadas aqui.
-- =====================================================================

use db_vibeEco_2026;

 DELIMITER $
 CREATE TRIGGER tgrDeleteMissao
	before delete on tbl_missao
		for each row
			BEGIN
				DELETE FROM tbl_missao_categoria 	where id_missao = old.id; -- -> antigo ID que foi solicitado na tbl_post e que sirva como criterio de filtro para deletar nas demais tabelas
				DELETE FROM tbl_missao_etapa 		where id_missao = old.id;
            END$

delimiter $$

-- ---------------------------------------------------------------------
-- 1. exclusão dos vínculos de uma missão do usuário
--
-- quando um registro de tbl_usuario_missao for excluído, remove primeiro
-- os vínculos correspondentes na tabela intermediária. isso evita a
-- violação da fk_usuariomissao_usuariomissao_ofensiva.
-- ---------------------------------------------------------------------

drop trigger if exists trg_before_delete_usuario_missao$$

create trigger trg_before_delete_usuario_missao
before delete on tbl_usuario_missao
for each row
begin
    delete from tbl_usuario_missao_usuario_conteudo_educativo_ofensiva
    where id_usuario_missao = old.id;
end$$


-- ---------------------------------------------------------------------
-- 2. exclusão dos dados relacionados ao usuário
--
-- remove os registros dependentes antes da exclusão em tbl_usuario:
--   - comentários e curtidas feitos pelo usuário;
--   - notificações recebidas pelo usuário;
--   - vínculos entre missões e ofensivas do usuário;
--   - ofensivas do usuário;
--   - comentários, curtidas, categorias e anexos dos posts do usuário;
--   - posts publicados pelo usuário.
--
-- a ordem é importante: primeiro são removidos os registros das tabelas
-- dependentes e, por último, os registros principais.
-- ---------------------------------------------------------------------
delimiter $$
drop trigger if exists trg_before_delete_usuario$$

create trigger trg_before_delete_usuario
before delete on tbl_usuario
for each row
begin
    -- 1. tabela de junção: precisa sair antes de usuario_missao,
    --    usuario_conteudo_educativo e ofensiva
    delete from tbl_usuario_missao_usuario_conteudo_educativo_ofensiva
    where id_usuario_missao in (select id from tbl_usuario_missao where id_usuario = old.id)
       or id_usuario_conteudo_educativo in (select id from tbl_usuario_conteudo_educativo where id_usuario = old.id)
       or id_ofensiva in (select id from tbl_ofensiva where id_usuario = old.id);

    -- 2. tabelas de progresso/relacionamento do usuário
    delete from tbl_usuario_etapa             where id_usuario = old.id;
    delete from tbl_usuario_missao            where id_usuario = old.id;
    delete from tbl_usuario_conteudo_educativo where id_usuario = old.id;
    delete from tbl_usuario_premiacao         where id_usuario = old.id;
    delete from tbl_usuario_desafio           where id_usuario = old.id;
    delete from tbl_usuario_recompensa        where id_usuario = old.id;
    delete from tbl_usuario_conquista         where id_usuario = old.id;
    delete from tbl_usuario_grupo             where id_usuario = old.id;

    -- 3. ofensivas, notificações, comentários e curtidas do usuário
    delete from tbl_ofensiva        where id_usuario = old.id;
    delete from tbl_notificacao     where id_usuario = old.id;
    delete from tbl_post_comentario where id_usuario = old.id;
    delete from tbl_post_curtida    where id_usuario = old.id;

    -- 4. dependências dos posts do usuário (comentários e curtidas de outros,
    --    categorias e anexos)
    delete from tbl_post_comentario
    where id_post in (select id from tbl_post where id_usuario = old.id);

    delete from tbl_post_curtida
    where id_post in (select id from tbl_post where id_usuario = old.id);

    delete from tbl_post_categoria
    where id_post in (select id from tbl_post where id_usuario = old.id);

    delete from tbl_post_anexo
    where id_post in (select id from tbl_post where id_usuario = old.id);

    -- 5. por último, os posts
    delete from tbl_post where id_usuario = old.id;
end$$

delimiter ;
