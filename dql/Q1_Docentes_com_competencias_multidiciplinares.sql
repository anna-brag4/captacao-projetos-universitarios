
-- Elabore uma consulta que retorne o nome dos docentes que possuem expertises em pelo menos três áreas de 
-- conhecimento distintas e que tenham participado de projetos acadêmicos relacionados a pelo menos duas dessas áreas. 

-- A consulta deve apresentar o nome do docente, a quantidade de expertises distintas, a quantidade de projetos acadêmicos e a 
-- relação das áreas de conhecimento nas quais possui experiência. 

SELECT 
    d.nome AS docente,
    COUNT(DISTINCT de.id_expertise) AS qtd_expertises_distintas,
    COUNT(DISTINCT pd.id_projeto) AS qtd_projetos_academicos,
    GROUP_CONCAT(DISTINCT a.nome ORDER BY a.nome SEPARATOR ', ') AS areas_experiencia
FROM docente d
JOIN docente_expertise de ON de.siape = d.siape
JOIN expertise_area ea ON ea.id_expertise = de.id_expertise
JOIN area a ON a.id_area = ea.id_area
JOIN vw_portfolio_docente pd ON pd.siape = d.siape
JOIN projeto_area pa 
    ON pa.id_projeto = pd.id_projeto 
   AND pa.id_area = a.id_area
GROUP BY d.siape, d.nome
HAVING COUNT(DISTINCT a.id_area) >= 3
   AND COUNT(DISTINCT pa.id_area) >= 2
ORDER BY qtd_projetos_academicos DESC, d.nome;