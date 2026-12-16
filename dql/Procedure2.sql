USE captacao_projetos;

CREATE TABLE IF NOT EXISTS relatorio_prospeccao (
  id_relatorio INT AUTO_INCREMENT PRIMARY KEY,
  cnpj VARCHAR(14) NOT NULL,
  id_setor INT NOT NULL,
  qtd_oportunidades INT NOT NULL,
  qtd_docentes INT NOT NULL,
  qtd_projetos INT NOT NULL,
  pontuacao INT NOT NULL,
  classificacao ENUM('Alto', 'Medio', 'Baixo') NOT NULL,
  data_geracao DATE NOT NULL,
  CONSTRAINT uq_relatorio_empresa_setor_data
    UNIQUE (cnpj, id_setor, data_geracao),
  CONSTRAINT fk_rp_empresa
    FOREIGN KEY (cnpj) REFERENCES empresa (cnpj),
  CONSTRAINT fk_rp_setor
    FOREIGN KEY (id_setor) REFERENCES setor_industrial (id_setor)
);

DROP FUNCTION IF EXISTS fn_calcular_potencial_empresa;
DELIMITER //
CREATE FUNCTION fn_calcular_potencial_empresa(p_cnpj VARCHAR(14), p_id_setor INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_oportunidades INT DEFAULT 0;
    DECLARE v_docentes INT DEFAULT 0;
    DECLARE v_projetos INT DEFAULT 0;
    
    SELECT COUNT(*)
      INTO v_oportunidades
    FROM empresa_desafio AS ed
    JOIN desafio_oportunidade AS o
      ON o.id_desafio = ed.id_desafio
    WHERE ed.cnpj = p_cnpj
      AND o.id_setor = p_id_setor;

    SELECT COUNT(DISTINCT dd.siape)
      INTO v_docentes
    FROM empresa_desafio AS ed
    JOIN desafio_oportunidade AS o
      ON o.id_desafio = ed.id_desafio
    JOIN docente_desafio AS dd
      ON dd.id_desafio = o.id_desafio
    WHERE ed.cnpj = p_cnpj
      AND o.id_setor = p_id_setor;

    SELECT COUNT(DISTINCT pf.id_projeto)
      INTO v_projetos
    FROM empresa_desafio AS ed
    JOIN desafio_oportunidade AS o
      ON o.id_desafio = ed.id_desafio
    JOIN docente_desafio AS dd
      ON dd.id_desafio = o.id_desafio
    JOIN (
        SELECT siape_coordenador AS siape, id_projeto
        FROM projeto
        WHERE siape_coordenador IS NOT NULL

        UNION

        SELECT siape, id_projeto
        FROM docente_projeto
    ) AS pf
      ON pf.siape = dd.siape
    WHERE ed.cnpj = p_cnpj
      AND o.id_setor = p_id_setor;

    RETURN (v_oportunidades * 40) + (v_docentes * 10) + (v_projetos * 5);
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_relatorio_potencial_parcerias;
DELIMITER //
CREATE PROCEDURE sp_relatorio_potencial_parcerias(IN p_id_setor INT)
BEGIN
    DECLARE v_fim_emp INT DEFAULT 0;
    DECLARE v_cnpj VARCHAR(14);
    DECLARE v_data DATE DEFAULT CURDATE();

    DECLARE cur_emp CURSOR FOR
        SELECT cnpj
        FROM empresa_setor
        WHERE id_setor = p_id_setor;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_emp = 1;

    IF NOT EXISTS (SELECT 1 FROM setor_industrial WHERE id_setor = p_id_setor) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Setor industrial não encontrado.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_docentes;
    DROP TEMPORARY TABLE IF EXISTS tmp_projetos;
    CREATE TEMPORARY TABLE tmp_docentes (siape INT PRIMARY KEY);
    CREATE TEMPORARY TABLE tmp_projetos (id_projeto INT PRIMARY KEY);

    OPEN cur_emp;
    loop_emp: LOOP
        FETCH cur_emp INTO v_cnpj;
        IF v_fim_emp = 1 THEN
            LEAVE loop_emp;
        END IF;

        DELETE FROM tmp_docentes WHERE siape > 0;
        DELETE FROM tmp_projetos WHERE id_projeto > 0;

        BEGIN
            DECLARE v_fim_op INT DEFAULT 0;
            DECLARE v_id_desafio INT;
            DECLARE v_qtd_op INT DEFAULT 0;
            DECLARE v_qtd_doc INT DEFAULT 0;
            DECLARE v_qtd_proj INT DEFAULT 0;
            DECLARE v_pontuacao INT DEFAULT 0;
            DECLARE v_classe VARCHAR(10);

            DECLARE cur_op CURSOR FOR
                SELECT o.id_desafio
                FROM desafio_oportunidade AS o
                JOIN empresa_desafio AS ed
                  ON ed.id_desafio = o.id_desafio
                WHERE o.id_setor = p_id_setor
                  AND ed.cnpj = v_cnpj;

            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_op = 1;

            OPEN cur_op;
            loop_op: LOOP
                FETCH cur_op INTO v_id_desafio;
                IF v_fim_op = 1 THEN
                    LEAVE loop_op;
                END IF;

                SET v_qtd_op = v_qtd_op + 1;

                INSERT IGNORE INTO tmp_docentes (siape)
                SELECT siape
                FROM docente_desafio
                WHERE id_desafio = v_id_desafio;

                INSERT IGNORE INTO tmp_projetos (id_projeto)
                SELECT p.id_projeto
                FROM projeto AS p
                JOIN docente_desafio AS dd
                  ON dd.siape = p.siape_coordenador
                WHERE dd.id_desafio = v_id_desafio;

                INSERT IGNORE INTO tmp_projetos (id_projeto)
                SELECT dp.id_projeto
                FROM docente_projeto AS dp
                JOIN docente_desafio AS dd
                  ON dd.siape = dp.siape
                WHERE dd.id_desafio = v_id_desafio;
            END LOOP loop_op;
            CLOSE cur_op;

            SELECT COUNT(*) INTO v_qtd_doc FROM tmp_docentes;
            SELECT COUNT(*) INTO v_qtd_proj FROM tmp_projetos;

            SET v_pontuacao = fn_calcular_potencial_empresa(v_cnpj, p_id_setor);

            IF v_pontuacao >= 100 THEN
                SET v_classe = 'Alto';
            ELSEIF v_pontuacao >= 50 THEN
                SET v_classe = 'Medio';
            ELSE
                SET v_classe = 'Baixo';
            END IF;

            INSERT INTO relatorio_prospeccao
                (cnpj, id_setor, qtd_oportunidades, qtd_docentes, qtd_projetos,
                 pontuacao, classificacao, data_geracao)
            VALUES
                (v_cnpj, p_id_setor, v_qtd_op, v_qtd_doc, v_qtd_proj,
                 v_pontuacao, v_classe, v_data)
            ON DUPLICATE KEY UPDATE
                qtd_oportunidades = v_qtd_op,
                qtd_docentes = v_qtd_doc,
                qtd_projetos = v_qtd_proj,
                pontuacao = v_pontuacao,
                classificacao = v_classe;
        END;
    END LOOP loop_emp;
    CLOSE cur_emp;

    DROP TEMPORARY TABLE IF EXISTS tmp_docentes;
    DROP TEMPORARY TABLE IF EXISTS tmp_projetos;

    SELECT e.nome AS empresa,
           r.qtd_oportunidades AS oportunidades_de_interesse,
           r.qtd_docentes AS docentes_compativeis,
           r.qtd_projetos AS projetos_relacionados,
           r.pontuacao,
           r.classificacao AS potencial_parceria
    FROM relatorio_prospeccao AS r
    JOIN empresa AS e
      ON e.cnpj = r.cnpj
    WHERE r.id_setor = p_id_setor
      AND r.data_geracao = v_data
    ORDER BY r.pontuacao DESC, e.nome;
END//
DELIMITER ;

USE captacao_projetos;
CALL sp_relatorio_potencial_parcerias(1);