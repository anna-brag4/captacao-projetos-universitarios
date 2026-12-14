-- Elabore uma consulta que identifique todas as oportunidades industriais que ainda 
-- não possuem nenhum docente registrado como compatível.

-- Entretanto, considere apenas as oportunidades que exigem pelo menos duas áreas de conhecimento 
-- e para as quais existe pelo menos um docente no departamento com expertise em alguma das áreas exigidas.

-- A consulta deve apresentar a descrição da oportunidade, 
-- o setor industrial, sua prioridade e a quantidade de áreas de conhecimento requeridas.

SELECT
    op.descricao_oportunidade,
    op.setor_industrial,
    op.prioridade,
    op.qtd_areas_requeridas
FROM
    (
        SELECT
            do.id_desafio,
            do.descricao AS descricao_oportunidade,
            si.nome AS setor_industrial,
            do.prioridade,
            COUNT(DISTINCT da.id_area) AS qtd_areas_requeridas
        FROM 
            desafio_oportunidade do
            INNER JOIN setor_industrial si 
                ON si.id_setor = do.id_setor
            INNER JOIN desafio_area da 
                ON da.id_desafio = do.id_desafio
        GROUP BY
            do.id_desafio,
            do.descricao,
            si.nome,
            do.prioridade
        HAVING
            COUNT(DISTINCT da.id_area) >= 2
    ) op
WHERE 
    NOT EXISTS (
        SELECT 1
        FROM docente_desafio dd
        WHERE dd.id_desafio = op.id_desafio
    )
    AND EXISTS (
        SELECT 1
        FROM docente d
        INNER JOIN docente_expertise de 
            ON de.siape = d.siape
        INNER JOIN expertise_area ea
            ON ea.id_expertise = de.id_expertise
        INNER JOIN desafio_area da
            ON da.id_area = ea.id_area  
        WHERE da.id_desafio = op.id_desafio
    );