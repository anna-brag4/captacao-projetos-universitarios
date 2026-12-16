--Elabore uma consulta que retorne as empresas que demonstraram interesse em oportunidades industriais para as quais existem pelo menos dois docentes com grau de aderência superior à média dos graus de aderência registrados para aquela oportunidade. 

--A consulta deve apresentar o nome da empresa, o setor industrial, a oportunidade, a quantidade de docentes compatíveis e a média dos graus de aderência desses docentes.  

SELECT 
    e.nome AS nome_empresa, 
    s.nome AS nome_setor, 
    d.titulo AS titulo_oportunidade, 
	COUNT(dd.siape) AS qtd_docentes, 
    ROUND(AVG(dd.grau_aderencia), 2) AS media_aderencia
FROM 
    empresa AS e JOIN empresa_desafio AS ed ON e.cnpj = ed.cnpj
	JOIN desafio_oportunidade AS d ON ed.id_desafio = d.id_desafio
    JOIN setor_industrial AS s ON d.id_setor = s.id_setor
    JOIN docente_desafio AS dd ON d.id_desafio = dd.id_desafio
WHERE dd.grau_aderencia > (SELECT 
							AVG(dd2.grau_aderencia) 
							FROM docente_desafio AS dd2
                            WHERE dd.id_desafio = dd2.id_desafio)
GROUP BY e.cnpj, s.id_setor, d.id_desafio
HAVING qtd_docentes >= 2;