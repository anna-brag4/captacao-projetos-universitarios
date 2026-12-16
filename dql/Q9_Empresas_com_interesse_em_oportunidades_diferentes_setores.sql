-- Elabore uma consulta que retorne as empresas que demonstraram interesse em todas 
-- as oportunidades de prioridade alta de pelo menos um setor industrial no qual atuam.

-- A consulta deve apresentar o nome da empresa, o setor industrial e a 
-- quantidade de oportunidades de alta prioridade existentes 
-- nesse setor nas quais a empresa demonstrou interesse.

-- Não devem ser consideradas empresas que não 
-- tenham demonstrado interesse em nenhuma oportunidade de alta prioridade dos setores em que atuam.

SELECT
    emp.nome_empresa,
    op.setor_nome AS setor_industrial,
    COUNT(DISTINCT op.id_desafio) AS qtd_oportunidades_prioridade_alta
FROM
    (
        SELECT
            do.id_desafio,
            do.id_setor AS id_setor_industrial,
            si.nome AS setor_nome
        FROM
            desafio_oportunidade do
            INNER JOIN setor_industrial si
                ON si.id_setor = do.id_setor
        WHERE 
            prioridade = 'Alta'
    ) op
    INNER JOIN (
        SELECT
            e.cnpj,
            e.nome AS nome_empresa,
            es.id_setor
        FROM 
            empresa e
            INNER JOIN empresa_setor es
                ON es.cnpj = e.cnpj
    ) emp
        ON op.id_setor_industrial = emp.id_setor
    INNER JOIN empresa_desafio ed
        ON ed.id_desafio = op.id_desafio
        AND ed.cnpj = emp.cnpj
    INNER JOIN (
        SELECT
            do.id_setor,
            COUNT(DISTINCT do.id_desafio) AS qtd_total
        FROM
            desafio_oportunidade do
        WHERE 
            prioridade = 'Alta'
        GROUP BY 
            do.id_setor
    ) total
        ON total.id_setor = op.id_setor_industrial
GROUP BY
    emp.cnpj,
    emp.nome_empresa,
    op.id_setor_industrial,
    op.setor_nome,
    total.qtd_total
HAVING 
    COUNT(DISTINCT op.id_desafio) = total.qtd_total
ORDER BY qtd_oportunidades_prioridade_alta DESC, emp.nome_empresa;                 