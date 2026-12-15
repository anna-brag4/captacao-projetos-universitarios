-- Elabore uma consulta que retorne as empresas que atuam em pelo menos dois setores 
-- industriais diferentes e que possuam interesse em oportunidades pertencentes a setores nos 
-- quais existam desafios que exijam três ou mais áreas de conhecimento distintas. 

-- A consulta deve apresentar o nome da empresa, a quantidade de setores em que atua e as 
-- oportunidades nas quais demonstrou interesse. 

-- Considere que a empresa pode atuar em diversos setores e demonstrar interesse em várias 
-- oportunidades. 


SELECT 
    e.nome AS empresa,
    em.qtd_setores,
    GROUP_CONCAT(DISTINCT do_op.titulo ORDER BY do_op.titulo SEPARATOR ' | ') AS oportunidades_interesse
FROM empresa e
JOIN ( -- Filtra apenas empresas que atuam em 2 ou mais setores distintos e traz essa contagem
    SELECT 
        cnpj,
        COUNT(DISTINCT id_setor) AS qtd_setores
    FROM empresa_setor
    GROUP BY cnpj
    HAVING COUNT(DISTINCT id_setor) >= 2
) em ON em.cnpj = e.cnpj
JOIN empresa_desafio ed ON ed.cnpj = e.cnpj
JOIN desafio_oportunidade do_op ON do_op.id_desafio = ed.id_desafio
WHERE do_op.id_setor IN ( -- Mantém apenas oportunidades pertencentes a setores que possuam pelo menos um desafio
-- exigindo 3 ou mais áreas de conhecimento distintas
    SELECT DISTINCT do_sub.id_setor
    FROM desafio_oportunidade do_sub
    JOIN desafio_area da ON da.id_desafio = do_sub.id_desafio
    GROUP BY do_sub.id_desafio, do_sub.id_setor
    HAVING COUNT(DISTINCT da.id_area) >= 3
)
GROUP BY e.cnpj, e.nome, em.qtd_setores
ORDER BY em.qtd_setores DESC, e.nome;