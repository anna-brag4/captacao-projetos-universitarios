SELECT 
    d.nome AS nome_docente,
	(SELECT COUNT(*) 
        FROM docente_expertise AS de 
        WHERE de.siape = d.siape) AS qtd_expertises,
	(SELECT COUNT(*) 
        FROM docente_projeto AS dp 
        WHERE dp.siape = d.siape) + 
        (SELECT COUNT(*) 
            FROM projeto AS p 
            WHERE p.siape_coordenador = d.siape) AS qtd_projetos,
	COUNT(dd.id_desafio) AS qtd_oportunidades,
	MAX(dd.grau_aderencia) AS maior_grau
FROM 
    docente AS d 
    JOIN docente_desafio AS dd ON d.siape = dd.siape
WHERE d.siape IN 
	(SELECT dd3.siape
	    FROM 
            docente_desafio AS dd3 
            JOIN desafio_oportunidade AS o3 ON dd3.id_desafio = o3.id_desafio
	    WHERE o3.prioridade = 'Alta'
	        AND dd3.grau_aderencia > (SELECT AVG(dd4.grau_aderencia)
FROM 
    docente_desafio AS dd4 
    JOIN desafio_oportunidade AS o4 ON dd4.id_desafio = o4.id_desafio
WHERE o4.id_setor = o3.id_setor))
	AND (SELECT COUNT(DISTINCT ea.id_area)
		FROM docente_expertise AS de5 JOIN expertise_area AS ea ON de5.id_expertise = ea.id_expertise
		WHERE de5.siape = d.siape) >= 2
GROUP BY d.siape, d.nome
HAVING qtd_projetos >= 2
ORDER BY 
    maior_grau DESC, 
    qtd_projetos DESC,
    qtd_oportunidades DESC, 
    qtd_expertises DESC;