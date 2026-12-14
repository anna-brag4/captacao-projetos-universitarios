-- Elabore uma consulta que identifique as oportunidades industriais para as quais 
-- existem docentes compatíveis com todas as áreas de conhecimento exigidas pela oportunidade.

-- A consulta deve retornar a descrição da oportunidade, 
-- o setor industrial, a quantidade de áreas requeridas e os docentes que possuem expertise em todas essas áreas.

-- Não devem ser retornadas oportunidades para as quais exista pelo menos 
-- uma área de conhecimento requerida sem nenhum docente correspondente.

SELECT 
    descricao_oportunidade,
    setor_industrial,
    qtd_areas_requeridas,
    docente
FROM
    (
        SELECT
            op.descricao_oportunidade,
            op.setor_industrial,
            op.qtd_areas_requeridas,
            dc.docente AS docente 
        FROM
            (
                SELECT
                    do.id_desafio,
                    do.descricao AS descricao_oportunidade,
                    si.nome AS setor_industrial,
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
                    si.nome
            ) op
        INNER JOIN (
            SELECT
                da.id_desafio,
                d.nome AS docente,
                COUNT(DISTINCT da.id_area) AS qtd_areas_docente
            FROM
                docente d
                INNER JOIN docente_expertise de 
                    ON de.siape = d.siape
                INNER JOIN expertise_area ea 
                    ON ea.id_expertise = de.id_expertise
                INNER JOIN desafio_area da 
                    ON da.id_area = ea.id_area
            GROUP BY
                d.siape,
                da.id_desafio,
                d.nome
        ) dc
        ON op.id_desafio = dc.id_desafio
        AND op.qtd_areas_requeridas = dc.qtd_areas_docente
    ) t
    ORDER BY qtd_areas_requeridas DESC;
