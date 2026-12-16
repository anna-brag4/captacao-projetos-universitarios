-- Elabore uma consulta que identifique as oportunidades industriais para 
-- as quais existe pelo menos um docente compatível 
-- que tenha participado de projetos acadêmicos anteriores relacionados a 
-- todas as áreas de conhecimento exigidas pela oportunidade.

-- A consulta deve apresentar a oportunidade, o docente, a quantidade de áreas exigidas 
-- e a quantidade de áreas para as quais o docente possui experiência comprovada em projetos anteriores.

-- A experiência deve ser comprovada pela participação 
-- do docente em projetos acadêmicos, não sendo suficiente possuir apenas a expertise cadastrada.

SELECT
    op.oportunidade,
    d.nome AS docente,
    op.qtd_areas_exigidas,
    pro.qtd_areas_experiencia
FROM
    (
        SELECT
            do.id_desafio,
            do.titulo AS oportunidade,
            do.data_identificacao,
            COUNT(DISTINCT da.id_area) AS qtd_areas_exigidas
        FROM
            desafio_oportunidade do
            INNER JOIN desafio_area da
                ON do.id_desafio = da.id_desafio
        GROUP BY
            do.id_desafio,
            do.titulo,
            do.data_identificacao
    ) op
    INNER JOIN (
        SELECT
            da.id_desafio,
            pa.id_projeto,
            COUNT(DISTINCT pa.id_area) AS qtd_areas_experiencia
        FROM
            desafio_area da
            INNER JOIN projeto_area pa
                ON da.id_area = pa.id_area
            GROUP BY 
                da.id_desafio,
                pa.id_projeto
    ) pro
        ON op.id_desafio = pro.id_desafio
        AND pro.qtd_areas_experiencia = op.qtd_areas_exigidas
    INNER JOIN projeto p
        ON pro.id_projeto = p.id_projeto
    INNER JOIN (
        SELECT
            id_projeto,
            siape_coordenador AS siape
        FROM projeto

        UNION

        SELECT
            id_projeto,
            siape
        FROM docente_projeto
    ) participantes
        ON participantes.id_projeto = p.id_projeto
    INNER JOIN docente d
        ON d.siape = participantes.siape 
WHERE
    LAST_DAY(
        STR_TO_DATE(
            CONCAT('01/', TRIM(SUBSTRING_INDEX(p.periodo, 'a', -1))),
            '%d/%m/%Y'
        )
    ) < op.data_identificacao
ORDER BY qtd_areas_exigidas DESC, docente;
