-- Elabore uma consulta que retorne os docentes que possuem compatibilidade registrada com 
-- oportunidades industriais e que tenham participado de pelo menos um projeto acadêmico cuja 
-- área de conhecimento esteja entre as áreas exigidas por essas oportunidades. 

-- A consulta deve apresentar o docente, a oportunidade, o grau de aderência registrado e os 
-- títulos dos projetos acadêmicos relacionados. 

-- Considere que um mesmo docente pode possuir vários projetos e estar associado a várias 
-- oportunidades. Evite a repetição de registros idênticos


SELECT 
    d.nome AS docente,
    do_op.titulo AS oportunidade,
    dd.grau_aderencia,
    GROUP_CONCAT(DISTINCT p.titulo ORDER BY p.titulo SEPARATOR ' | ') AS projetos_relacionados
FROM docente_desafio dd
JOIN docente d ON d.siape = dd.siape
JOIN desafio_oportunidade do_op ON do_op.id_desafio = dd.id_desafio
JOIN desafio_area da ON da.id_desafio = do_op.id_desafio
JOIN vw_portfolio_docente pd ON pd.siape = d.siape
JOIN projeto p ON p.id_projeto = pd.id_projeto
JOIN projeto_area pa 
    ON pa.id_projeto = p.id_projeto 
   AND pa.id_area = da.id_area
GROUP BY d.siape, d.nome, do_op.id_desafio, do_op.titulo, dd.grau_aderencia
ORDER BY dd.grau_aderencia DESC, d.nome, do_op.titulo;