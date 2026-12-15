USE captacao_projetos;

CREATE OR REPLACE VIEW vw_portfolio_docente AS
SELECT 
    siape_coordenador AS siape, 
    id_projeto
FROM projeto
WHERE siape_coordenador IS NOT NULL
UNION
SELECT 
    siape, 
    id_projeto
FROM docente_projeto;