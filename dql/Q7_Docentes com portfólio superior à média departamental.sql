SELECT 
    d.nome AS nome_docente,
	(SELECT COUNT(*) 
        FROM docente_projeto AS dp 
        WHERE dp.siape = d.siape) + 
        (SELECT COUNT(*) 
            FROM projeto AS p 
            WHERE p.siape_coordenador = d.siape) AS qtd_projetos,
	(SELECT COUNT(*) 
        FROM docente_expertise AS de2 
        WHERE de2.siape = d.siape) AS qtd_expertises,
	    GROUP_CONCAT(
            DISTINCT o.titulo 
            ORDER BY o.titulo SEPARATOR '; '
        ) AS oportunidades_alta
FROM 
    docente AS d JOIN docente_expertise AS de ON d.siape = de.siape
    JOIN expertise_area AS ea ON de.id_expertise = ea.id_expertise
    JOIN desafio_area AS da ON ea.id_area = da.id_area
    JOIN desafio_oportunidade AS o ON da.id_desafio = o.id_desafio
WHERE o.prioridade = 'Alta'
GROUP BY 
    d.siape, 
    d.nome, 
    d.id_departamento
HAVING qtd_projetos > (
    SELECT AVG((
        SELECT COUNT(*) 
        FROM docente_projeto AS dp2 
        WHERE dp2.siape = d2.siape) + (
            SELECT COUNT(*) 
            FROM projeto AS p2 
            WHERE p2.siape_coordenador = d2.siape))
	FROM docente AS d2
	WHERE d2.id_departamento = d.id_departamento);