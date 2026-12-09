-- ============================================================
-- VibeEco - DADOS COMPLETOS DE DEMONSTRAÇÃO
-- Feed, conteúdos educativos, missões e desafios, tudo ligado entre si.
--
-- COMO USAR
--   1) Banco base pronto (rodar_tudo.sql).
--   2) Rode antes perfil_demonstracao.sql (cria a Ana Beatriz e os 9 usuários do ranking,
--      que são os autores dos posts e dos comentários deste script).
--   3) Rode este arquivo:  mysql -u root -p --default-character-set=utf8mb4 < dados_completos.sql
--      (no Workbench: abra e execute o arquivo inteiro).
--
-- IDEMPOTENTE: pode ser rodado várias vezes; nada é duplicado.
-- NÃO apaga nada. As datas de missões, desafios e posts são relativas a HOJE,
-- então a demonstração sempre aparece "em andamento" e com posts recentes.
--
-- O QUE ENTRA
--   * 6 conteúdos educativos (texto, imagem, XP, tempo de leitura, categoria e 4 anexos)
--   * 5 missões com 3 a 5 etapas cada (a soma do XP das etapas = XP da missão), dica e categoria
--   * 4 desafios (2 individuais e 2 coletivos, com meta de participantes) e categoria
--   * 12 posts no feed com categoria, curtidas e 17 comentários
-- ============================================================
USE db_vibeEco_2026;

START TRANSACTION;

-- ============================================================
-- 1. DOMÍNIOS USADOS (categorias, dificuldades, tipos de desafio)
-- ============================================================
INSERT INTO tbl_categoria (nome)
SELECT x.nome FROM (
    SELECT 'Reciclagem' AS nome
    UNION ALL SELECT 'Sustentabilidade'
    UNION ALL SELECT 'Meio Ambiente'
    UNION ALL SELECT 'Água'
    UNION ALL SELECT 'Energia'
    UNION ALL SELECT 'Biodiversidade'
    UNION ALL SELECT 'Consumo Consciente'
    UNION ALL SELECT 'Educação Ambiental'
) x
WHERE NOT EXISTS (SELECT 1 FROM tbl_categoria c WHERE c.nome = x.nome);

INSERT INTO tbl_dificuldade (nome)
SELECT x.nome FROM (
    SELECT 'Fácil' AS nome UNION ALL SELECT 'Médio' UNION ALL SELECT 'Difícil'
) x
WHERE NOT EXISTS (SELECT 1 FROM tbl_dificuldade d WHERE d.nome = x.nome);

INSERT INTO tbl_tipo_desafio (nome)
SELECT x.nome FROM (
    SELECT 'Individual' AS nome UNION ALL SELECT 'Coletivo'
) x
WHERE NOT EXISTS (SELECT 1 FROM tbl_tipo_desafio t WHERE t.nome = x.nome);


-- ============================================================
-- 2. CONTEÚDOS EDUCATIVOS
-- ============================================================
INSERT INTO tbl_conteudo_educativo (nome, descricao, img, qtde_xp, duracao_leitura)
SELECT x.nome, x.descricao, x.img, x.qtde_xp, x.duracao_leitura
FROM (
    SELECT 'Pegada de carbono: quanto você emite por dia' AS nome,
           'Entenda o que é a pegada de carbono e como reduzir a sua.\n\nPegada de carbono é a soma dos gases de efeito estufa que emitimos pelo que consumimos: transporte, energia, alimentação e compras. Ela é medida em CO2 equivalente.\n\nO transporte individual, o consumo de energia e a produção de alimentos costumam pesar mais. Trocar o carro por transporte coletivo, bicicleta ou caminhada, apagar luzes e aparelhos que não estão em uso e preferir alimentos locais e de época já reduzem bastante as emissões.\n\nO primeiro passo é observar: anote por alguns dias como você se desloca, o que consome e o que descarta. Depois escolha um hábito para mudar de cada vez.' AS descricao,
           'https://loremflickr.com/800/500/carbon,city?lock=21' AS img, 85 AS qtde_xp, 7 AS duracao_leitura
    UNION ALL
    SELECT 'Lixo eletrônico: para onde vai o seu celular velho',
           'Saiba por que aparelhos eletrônicos não podem ir para o lixo comum e como descartá-los.\n\nCelulares, pilhas, baterias, carregadores e computadores contêm metais pesados e materiais que contaminam o solo e a água quando vão para o lixo comum. Ao mesmo tempo, guardam metais valiosos que podem ser reaproveitados.\n\nProcure pontos de coleta em lojas de eletrônicos, supermercados e prefeituras. Antes de descartar, apague seus dados e avalie se o aparelho pode ser consertado, doado ou vendido.\n\nSeparar o lixo eletrônico em uma caixa em casa facilita levar tudo de uma vez ao ponto de coleta.',
           'https://loremflickr.com/800/500/electronics,recycling?lock=22', 75, 6
    UNION ALL
    SELECT 'Moda sustentável: vestir bem sem pesar no planeta',
           'Descubra como a indústria da moda impacta o ambiente e quais escolhas fazem diferença.\n\nProduzir roupas consome muita água, energia e matéria-prima, e parte do que se produz acaba descartada rapidamente. A moda sustentável propõe comprar menos, escolher peças duráveis e dar nova vida ao que já existe.\n\nBrechós, troca de roupas entre amigos, customização e conserto são alternativas simples, que também cabem no bolso. Ao comprar, pense se vai usar a peça pelo menos 30 vezes e se combina com o que você já tem.\n\nCuide bem das roupas: lave com menos frequência, em água fria, e evite o secador sempre que puder.',
           'https://loremflickr.com/800/500/clothes,thrift?lock=23', 70, 6
    UNION ALL
    SELECT 'Alimentação sustentável no prato de todo dia',
           'Pequenas escolhas à mesa ajudam o planeta e a sua saúde.\n\nA produção de alimentos usa terra, água e energia, e parte do que é produzido vira desperdício. Preferir alimentos frescos, locais e de época, reduzir o consumo de carne e planejar as refeições diminuem o impacto.\n\nAproveite talos, cascas e folhas em receitas, congele sobras e armazene bem os alimentos para durarem mais. Uma refeição vegetariana por semana já é um ótimo começo.\n\nPlanejar a lista de compras evita comprar além do necessário e jogar comida fora.',
           'https://loremflickr.com/800/500/vegetables,market?lock=24', 80, 7
    UNION ALL
    SELECT 'Economia circular: o lixo que vira recurso',
           'Entenda um modelo em que nada se perde e tudo se transforma.\n\nNa economia linear, extraímos, produzimos, usamos e jogamos fora. Na economia circular, os produtos são pensados para durar, ser consertados, reutilizados e, por fim, reciclados, voltando como matéria-prima.\n\nExemplos: embalagens retornáveis, compartilhamento de ferramentas, restos de comida virando adubo e empresas que recebem produtos usados de volta.\n\nNo dia a dia, você participa quando conserta em vez de trocar, doa o que não usa e escolhe produtos feitos com material reciclado.',
           'https://loremflickr.com/800/500/circular,recycle?lock=25', 95, 8
    UNION ALL
    SELECT 'Hortas urbanas: plantando alimento na cidade',
           'Veja como transformar varandas, quintais e espaços comunitários em hortas.\n\nHortas urbanas aproximam as pessoas da origem do alimento, reduzem o transporte de produtos, aproveitam restos orgânicos como adubo e ainda ajudam polinizadores a voltar para a cidade.\n\nPara começar, escolha um local com pelo menos quatro horas de sol, use vasos ou caixotes com furos para drenagem e plante temperos de crescimento rápido, como cebolinha, hortelã e manjericão.\n\nRegue de manhã cedo ou no fim da tarde e use a água da chuva, quando possível.',
           'https://loremflickr.com/800/500/garden,urban?lock=26', 90, 7
) x
WHERE NOT EXISTS (SELECT 1 FROM tbl_conteudo_educativo c WHERE c.nome = x.nome);

-- Categoria de cada conteúdo
INSERT INTO tbl_conteudo_educativo_categoria (id_conteudo_educativo, id_categoria)
SELECT c.id, g.id
FROM (
    SELECT 'Pegada de carbono: quanto você emite por dia' AS conteudo, 'Meio Ambiente' AS categoria
    UNION ALL SELECT 'Lixo eletrônico: para onde vai o seu celular velho', 'Reciclagem'
    UNION ALL SELECT 'Moda sustentável: vestir bem sem pesar no planeta', 'Consumo Consciente'
    UNION ALL SELECT 'Alimentação sustentável no prato de todo dia', 'Sustentabilidade'
    UNION ALL SELECT 'Economia circular: o lixo que vira recurso', 'Educação Ambiental'
    UNION ALL SELECT 'Hortas urbanas: plantando alimento na cidade', 'Biodiversidade'
) x
JOIN tbl_conteudo_educativo c ON c.nome = x.conteudo
JOIN tbl_categoria g ON g.nome = x.categoria
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_conteudo_educativo_categoria r
    WHERE r.id_conteudo_educativo = c.id AND r.id_categoria = g.id
);

-- Anexos (links de apoio). Aparecem na tela de leitura do conteúdo.
INSERT INTO tbl_anexo (nome, endereco_url)
SELECT x.nome, x.url
FROM (
    SELECT 'Site do WWF-Brasil' AS nome, 'https://www.wwf.org.br' AS url
    UNION ALL SELECT 'Ministério do Meio Ambiente', 'https://www.gov.br/mma'
    UNION ALL SELECT 'ONU Meio Ambiente (UNEP)', 'https://www.unep.org'
) x
WHERE NOT EXISTS (SELECT 1 FROM tbl_anexo a WHERE a.nome = x.nome);

INSERT INTO tbl_conteudo_educativo_anexo (id_conteudo_educativo, id_anexo)
SELECT c.id, a.id
FROM (
    SELECT 'Pegada de carbono: quanto você emite por dia' AS conteudo, 'Site do WWF-Brasil' AS anexo
    UNION ALL SELECT 'Lixo eletrônico: para onde vai o seu celular velho', 'Ministério do Meio Ambiente'
    UNION ALL SELECT 'Economia circular: o lixo que vira recurso', 'ONU Meio Ambiente (UNEP)'
    UNION ALL SELECT 'Hortas urbanas: plantando alimento na cidade', 'Ministério do Meio Ambiente'
) x
JOIN tbl_conteudo_educativo c ON c.nome = x.conteudo
JOIN tbl_anexo a ON a.nome = x.anexo
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_conteudo_educativo_anexo r
    WHERE r.id_conteudo_educativo = c.id AND r.id_anexo = a.id
);


-- ============================================================
-- 3. MISSÕES (com dica, categoria e etapas)
-- ============================================================
INSERT INTO tbl_missao (nome, descricao, coins, total_xp_missao, data_inicio, data_termino, id_dificuldade, dica)
SELECT x.nome, x.descricao, x.coins, x.xp, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 90 DAY), d.id, x.dica
FROM (
    SELECT 'Banho de 5 minutos' AS nome,
           'Reduza o tempo do seu banho e economize litros de água todos os dias.' AS descricao,
           30 AS coins, 100 AS xp, 'Fácil' AS dificuldade,
           'Uma música de cerca de 4 minutos ajuda a controlar o tempo.' AS dica
    UNION ALL
    SELECT 'Segunda sem carne',
           'Prepare uma refeição vegetariana e descubra como comer bem com menos impacto.',
           50, 150, 'Médio',
           'Comece com receitas que você já conhece, como arroz, feijão e legumes.'
    UNION ALL
    SELECT 'Caça ao lixo eletrônico',
           'Encontre aparelhos parados em casa e leve ao descarte correto.',
           60, 200, 'Médio',
           'Procure pontos de coleta em lojas de eletrônicos e na prefeitura da sua cidade.'
    UNION ALL
    SELECT 'Luz que economiza',
           'Crie o hábito de usar a energia só quando ela é necessária.',
           40, 100, 'Fácil',
           'Deixe um lembrete perto do interruptor para não esquecer de apagar a luz.'
    UNION ALL
    SELECT 'Minha primeira composteira',
           'Transforme restos de comida em adubo e acompanhe o resultado por semanas.',
           90, 300, 'Difícil',
           'Misture sempre restos úmidos com folhas secas para evitar mau cheiro.'
) x
JOIN tbl_dificuldade d ON d.nome = x.dificuldade
WHERE NOT EXISTS (SELECT 1 FROM tbl_missao m WHERE m.nome = x.nome);

INSERT INTO tbl_missao_categoria (id_missao, id_categoria)
SELECT m.id, g.id
FROM (
    SELECT 'Banho de 5 minutos' AS missao, 'Água' AS categoria
    UNION ALL SELECT 'Segunda sem carne', 'Sustentabilidade'
    UNION ALL SELECT 'Caça ao lixo eletrônico', 'Reciclagem'
    UNION ALL SELECT 'Luz que economiza', 'Energia'
    UNION ALL SELECT 'Minha primeira composteira', 'Meio Ambiente'
) x
JOIN tbl_missao m ON m.nome = x.missao
JOIN tbl_categoria g ON g.nome = x.categoria
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_missao_categoria r WHERE r.id_missao = m.id AND r.id_categoria = g.id
);

INSERT INTO tbl_missao_etapa (id_missao, titulo, xp, ordem)
SELECT m.id, x.titulo, x.xp, x.ordem
FROM (
    SELECT 'Banho de 5 minutos' AS missao, 'Medir o tempo do seu banho de hoje' AS titulo, 20 AS xp, 1 AS ordem
    UNION ALL SELECT 'Banho de 5 minutos', 'Usar um timer de 5 minutos', 25, 2
    UNION ALL SELECT 'Banho de 5 minutos', 'Fechar o chuveiro ao se ensaboar', 25, 3
    UNION ALL SELECT 'Banho de 5 minutos', 'Repetir por 3 dias seguidos', 30, 4

    UNION ALL SELECT 'Segunda sem carne', 'Planejar as refeições do dia', 30, 1
    UNION ALL SELECT 'Segunda sem carne', 'Preparar um prato vegetariano', 50, 2
    UNION ALL SELECT 'Segunda sem carne', 'Registrar a receita no feed', 40, 3
    UNION ALL SELECT 'Segunda sem carne', 'Convidar alguém para experimentar', 30, 4

    UNION ALL SELECT 'Caça ao lixo eletrônico', 'Listar aparelhos parados em casa', 30, 1
    UNION ALL SELECT 'Caça ao lixo eletrônico', 'Separar o que não funciona mais', 40, 2
    UNION ALL SELECT 'Caça ao lixo eletrônico', 'Descobrir um ponto de coleta perto de você', 50, 3
    UNION ALL SELECT 'Caça ao lixo eletrônico', 'Levar os aparelhos ao ponto de coleta', 80, 4

    UNION ALL SELECT 'Luz que economiza', 'Contar as lâmpadas acesas sem necessidade', 20, 1
    UNION ALL SELECT 'Luz que economiza', 'Apagar a luz ao sair do cômodo por 3 dias', 40, 2
    UNION ALL SELECT 'Luz que economiza', 'Aproveitar a luz natural durante o dia', 40, 3

    UNION ALL SELECT 'Minha primeira composteira', 'Escolher o recipiente e o local', 40, 1
    UNION ALL SELECT 'Minha primeira composteira', 'Montar as camadas de matéria seca e úmida', 70, 2
    UNION ALL SELECT 'Minha primeira composteira', 'Adicionar os restos de comida por uma semana', 80, 3
    UNION ALL SELECT 'Minha primeira composteira', 'Revirar e acompanhar o composto', 60, 4
    UNION ALL SELECT 'Minha primeira composteira', 'Compartilhar o resultado no feed', 50, 5
) x
JOIN tbl_missao m ON m.nome = x.missao
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_missao_etapa e WHERE e.id_missao = m.id AND e.ordem = x.ordem
);


-- ============================================================
-- 4. DESAFIOS (individuais e coletivos)
--    Coletivo só paga a recompensa quando a meta de participantes termina.
-- ============================================================
INSERT INTO tbl_desafio (nome, descricao, super_coins, data_inicio, data_termino, id_dificuldade, id_tipo_desafio, meta_participantes)
SELECT x.nome, x.descricao, x.super_coins, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 60 DAY), d.id, t.id, x.meta
FROM (
    SELECT 'Semana da água' AS nome,
           'Durante 7 dias, reduza o consumo de água em casa: banho curto, torneira fechada e vazamentos consertados.' AS descricao,
           60 AS super_coins, 'Fácil' AS dificuldade, 'Individual' AS tipo, NULL AS meta
    UNION ALL
    SELECT 'Mês sem descartáveis',
           'Passe 30 dias sem copos, talheres, canudos e sacolas descartáveis, usando só itens reutilizáveis.',
           120, 'Difícil', 'Individual', NULL
    UNION ALL
    SELECT 'Mutirão de limpeza do bairro',
           'Reúna a turma para recolher e separar o lixo de uma praça ou rua do bairro. Vale quando 5 pessoas concluírem.',
           100, 'Médio', 'Coletivo', 5
    UNION ALL
    SELECT 'Escola mais verde',
           'Toda a turma cuida da escola: coleta seletiva, horta e campanha de economia de água. Vale quando 10 pessoas concluírem.',
           150, 'Médio', 'Coletivo', 10
) x
JOIN tbl_dificuldade d ON d.nome = x.dificuldade
JOIN tbl_tipo_desafio t ON t.nome = x.tipo
WHERE NOT EXISTS (SELECT 1 FROM tbl_desafio e WHERE e.nome = x.nome);

INSERT INTO tbl_desafio_categoria (id_desafio, id_categoria)
SELECT e.id, g.id
FROM (
    SELECT 'Semana da água' AS desafio, 'Água' AS categoria
    UNION ALL SELECT 'Mês sem descartáveis', 'Consumo Consciente'
    UNION ALL SELECT 'Mutirão de limpeza do bairro', 'Meio Ambiente'
    UNION ALL SELECT 'Escola mais verde', 'Educação Ambiental'
) x
JOIN tbl_desafio e ON e.nome = x.desafio
JOIN tbl_categoria g ON g.nome = x.categoria
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_desafio_categoria r WHERE r.id_desafio = e.id AND r.id_categoria = g.id
);


-- ============================================================
-- 5. FEED: posts, categorias, curtidas e comentários
--    Os autores vêm do perfil_demonstracao.sql (juntados pelo e-mail).
--    Se algum autor não existir, aquele post/comentário é apenas ignorado.
-- ============================================================
DROP TEMPORARY TABLE IF EXISTS tmp_feed;
CREATE TEMPORARY TABLE tmp_feed (
    ordem INT NOT NULL,
    email VARCHAR(255) NOT NULL,
    descricao TEXT NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    horas_atras INT NOT NULL
) DEFAULT CHARSET = utf8mb4;

INSERT INTO tmp_feed (ordem, email, descricao, categoria, horas_atras) VALUES
(1,  'ana.beatriz@vibeeco.com',      'Terminei a missão Banho de 5 minutos! Meu banho de 12 minutos virou 5 e o timer ajudou muito. 🚿💧', 'Água', 2),
(2,  'gabriel.ranking@vibeeco.com',  'Levei meus aparelhos velhos ao ponto de coleta de lixo eletrônico. Tinha celular, carregador e fone parados na gaveta! ♻️', 'Reciclagem', 5),
(3,  'mariana.ranking@vibeeco.com',  'Fiz meu primeiro prato da Segunda sem carne: moqueca de banana-da-terra. Ficou incrível, recomendo! 🌱', 'Sustentabilidade', 9),
(4,  'lucas.ranking@vibeeco.com',    'Apaguei as luzes que ficavam acesas à toa e já notei a diferença na conta de luz. Pequeno hábito, grande efeito. 💡', 'Energia', 14),
(5,  'isabela.ranking@vibeeco.com',  'Mutirão de limpeza no bairro neste sábado! Vamos juntos completar o desafio coletivo? 🌎', 'Meio Ambiente', 20),
(6,  'rafael.ranking@vibeeco.com',   'Estou no desafio Mês sem descartáveis: dia 5 e a garrafa reutilizável já virou parte da mochila. 🥤', 'Consumo Consciente', 26),
(7,  'beatriz.ranking@vibeeco.com',  'Plantei temperos na varanda: manjericão, cebolinha e hortelã. Hortas pequenas também ajudam a cidade! 🌿', 'Biodiversidade', 33),
(8,  'matheus.ranking@vibeeco.com',  'Montei minha composteira com baldes. Primeira semana de restos de frutas e folhas secas. Alguém tem dicas?', 'Reciclagem', 40),
(9,  'julia.ranking@vibeeco.com',    'Li o conteúdo sobre economia circular e mudou minha forma de ver o lixo: o que sobra de um processo pode virar recurso de outro.', 'Educação Ambiental', 52),
(10, 'pedro.ranking@vibeeco.com',    'Consertei a torneira que pingava aqui em casa. Um vazamento pequeno desperdiça muita água ao longo do mês!', 'Água', 60),
(11, 'ana.beatriz@vibeeco.com',      'Ranking da semana fechado! Obrigada a todo mundo que comenta e incentiva por aqui. Bora continuar! 🏆', 'Sustentabilidade', 75),
(12, 'gabriel.ranking@vibeeco.com',  'Descobri um brechó perto de casa e saí com duas camisas por um preço bem menor. Moda sustentável também cabe no bolso. 👕', 'Consumo Consciente', 90);

-- Posts (data relativa a agora)
INSERT INTO tbl_post (id_usuario, descricao, data_publicacao)
SELECT u.id, f.descricao, DATE_SUB(NOW(), INTERVAL f.horas_atras HOUR)
FROM tmp_feed f
JOIN tbl_usuario u ON u.email = f.email
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_post p WHERE p.id_usuario = u.id AND p.descricao = f.descricao
);

-- Categoria dos posts
INSERT INTO tbl_post_categoria (id_post, id_categoria)
SELECT p.id, g.id
FROM tmp_feed f
JOIN tbl_usuario u ON u.email = f.email
JOIN tbl_post p ON p.id_usuario = u.id AND p.descricao = f.descricao
JOIN tbl_categoria g ON g.nome = f.categoria
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_post_categoria r WHERE r.id_post = p.id AND r.id_categoria = g.id
);

-- Curtidas: todos os usuários do ranking e a Ana curtem a maior parte dos posts (menos os próprios)
INSERT INTO tbl_post_curtida (id_usuario, id_post, data_curtida)
SELECT u.id, p.id, DATE_ADD(p.data_publicacao, INTERVAL (MOD(p.id + u.id, 50) + 5) MINUTE)
FROM tmp_feed f
JOIN tbl_usuario ap ON ap.email = f.email
JOIN tbl_post p ON p.id_usuario = ap.id AND p.descricao = f.descricao
JOIN tbl_usuario u ON u.email LIKE '%@vibeeco.com' AND u.id <> p.id_usuario
WHERE MOD(p.id + u.id, 3) <> 0
  AND NOT EXISTS (
      SELECT 1 FROM tbl_post_curtida c WHERE c.id_usuario = u.id AND c.id_post = p.id
  );

-- Comentários
DROP TEMPORARY TABLE IF EXISTS tmp_comentarios;
CREATE TEMPORARY TABLE tmp_comentarios (
    ordem_post INT NOT NULL,
    email VARCHAR(255) NOT NULL,
    comentario TEXT NOT NULL,
    horas_atras INT NOT NULL
) DEFAULT CHARSET = utf8mb4;

INSERT INTO tmp_comentarios (ordem_post, email, comentario, horas_atras) VALUES
(1,  'gabriel.ranking@vibeeco.com',  'Que orgulho! Vou tentar o mesmo hoje.', 1),
(1,  'mariana.ranking@vibeeco.com',  'O timer é o segredo mesmo!', 1),
(2,  'ana.beatriz@vibeeco.com',      'Ótima atitude! Eu ainda preciso fazer isso.', 4),
(2,  'isabela.ranking@vibeeco.com',  'Também tenho um monte de cabo parado aqui.', 3),
(3,  'lucas.ranking@vibeeco.com',    'Preciso da receita!', 8),
(3,  'ana.beatriz@vibeeco.com',      'Parece delicioso 😍', 7),
(4,  'rafael.ranking@vibeeco.com',   'Verdade, a conta mostra rápido.', 12),
(5,  'ana.beatriz@vibeeco.com',      'Conta comigo, bora!', 18),
(5,  'matheus.ranking@vibeeco.com',  'Que horas começa?', 17),
(5,  'beatriz.ranking@vibeeco.com',  'Vou levar luvas e sacos!', 16),
(6,  'julia.ranking@vibeeco.com',    'Força! Eu fiz com a garrafa e a marmita.', 24),
(7,  'ana.beatriz@vibeeco.com',      'Linda horta!', 30),
(7,  'pedro.ranking@vibeeco.com',    'Hortelã é ótimo para chá.', 29),
(8,  'julia.ranking@vibeeco.com',    'Use bastante folha seca para não ficar com cheiro.', 38),
(8,  'ana.beatriz@vibeeco.com',      'Também quero montar a minha!', 37),
(11, 'gabriel.ranking@vibeeco.com',  'Parabéns pelo ranking!', 70),
(12, 'isabela.ranking@vibeeco.com',  'Qual brechó? Quero conhecer!', 85);

INSERT INTO tbl_post_comentario (id_usuario, id_post, comentario, data_comentario)
SELECT cu.id, p.id, c.comentario, DATE_SUB(NOW(), INTERVAL c.horas_atras HOUR)
FROM tmp_comentarios c
JOIN tmp_feed f ON f.ordem = c.ordem_post
JOIN tbl_usuario au ON au.email = f.email
JOIN tbl_post p ON p.id_usuario = au.id AND p.descricao = f.descricao
JOIN tbl_usuario cu ON cu.email = c.email
WHERE NOT EXISTS (
    SELECT 1 FROM tbl_post_comentario x
    WHERE x.id_usuario = cu.id AND x.id_post = p.id AND x.comentario = c.comentario
);

DROP TEMPORARY TABLE IF EXISTS tmp_comentarios;
DROP TEMPORARY TABLE IF EXISTS tmp_feed;

COMMIT;


-- ============================================================
-- 6. CONFERÊNCIA (devem aparecer valores maiores que zero)
-- ============================================================
SELECT 'conteúdos educativos' AS item, COUNT(*) AS total FROM tbl_conteudo_educativo
UNION ALL SELECT 'missões', COUNT(*) FROM tbl_missao
UNION ALL SELECT 'etapas de missão', COUNT(*) FROM tbl_missao_etapa
UNION ALL SELECT 'desafios', COUNT(*) FROM tbl_desafio
UNION ALL SELECT 'posts no feed', COUNT(*) FROM tbl_post
UNION ALL SELECT 'curtidas', COUNT(*) FROM tbl_post_curtida
UNION ALL SELECT 'comentários', COUNT(*) FROM tbl_post_comentario;

-- XP das etapas x XP da missão (as duas colunas devem ser iguais nas missões deste script)
SELECT m.nome AS missao, m.total_xp_missao AS xp_missao, SUM(e.xp) AS xp_etapas, COUNT(e.id) AS etapas
FROM tbl_missao m
JOIN tbl_missao_etapa e ON e.id_missao = m.id
WHERE m.nome IN ('Banho de 5 minutos', 'Segunda sem carne', 'Caça ao lixo eletrônico', 'Luz que economiza', 'Minha primeira composteira')
GROUP BY m.id, m.nome, m.total_xp_missao;
