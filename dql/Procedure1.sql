USE captacao_projetos;

DROP FUNCTION IF EXISTS fn_calcular_aderencia;
DELIMITER //
CREATE FUNCTION fn_calcular_aderencia(p_siape INT, p_id_desafio INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_exigidas INT DEFAULT 0;
    DECLARE v_cobertas INT DEFAULT 0;

    SELECT COUNT(DISTINCT id_area)
      INTO v_exigidas
    FROM desafio_area
    WHERE id_desafio = p_id_desafio;

    IF v_exigidas = 0 THEN
        RETURN 0.00;
    END IF;

    SELECT COUNT(DISTINCT da.id_area)
      INTO v_cobertas
    FROM desafio_area AS da
    JOIN expertise_area AS ea
      ON ea.id_area = da.id_area
    JOIN docente_expertise AS de
      ON de.id_expertise = ea.id_expertise
    WHERE da.id_desafio = p_id_desafio
      AND de.siape = p_siape;

    RETURN ROUND((v_cobertas / v_exigidas) * 100, 2);
END//
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_classificar_oportunidades;
DELIMITER //
CREATE PROCEDURE sp_classificar_oportunidades()
BEGIN
    DECLARE v_fim_op INT DEFAULT 0;
    DECLARE v_id_desafio INT;
    DECLARE v_qtd_op INT DEFAULT 0;
    DECLARE v_inseridas INT DEFAULT 0;
    DECLARE v_atualizadas INT DEFAULT 0;

    DECLARE cur_op CURSOR FOR
        SELECT id_desafio
        FROM desafio_oportunidade
        WHERE situacao = 'Aberto';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_op = 1;

    OPEN cur_op;
    loop_op: LOOP
        FETCH cur_op INTO v_id_desafio;
        IF v_fim_op = 1 THEN
            LEAVE loop_op;
        END IF;

        SET v_qtd_op = v_qtd_op + 1;

        BEGIN
            DECLARE v_fim_doc INT DEFAULT 0;
            DECLARE v_siape INT;
            DECLARE v_aderencia DECIMAL(5,2);
            DECLARE v_classe VARCHAR(10);
            DECLARE v_areas TEXT;
            DECLARE v_justificativa TEXT;
            DECLARE v_existe INT DEFAULT 0;

            DECLARE cur_doc CURSOR FOR
                SELECT siape
                FROM docente;

            DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim_doc = 1;

            OPEN cur_doc;
            loop_doc: LOOP
                FETCH cur_doc INTO v_siape;
                IF v_fim_doc = 1 THEN
                    LEAVE loop_doc;
                END IF;

                SET v_aderencia = fn_calcular_aderencia(v_siape, v_id_desafio);

                IF v_aderencia > 0 THEN
                    IF v_aderencia >= 80 THEN
                        SET v_classe = 'Alta';
                    ELSEIF v_aderencia >= 50 THEN
                        SET v_classe = 'Media';
                    ELSE
                        SET v_classe = 'Baixa';
                    END IF;

                    SELECT GROUP_CONCAT(DISTINCT a.nome ORDER BY a.nome SEPARATOR ', ')
                      INTO v_areas
                    FROM desafio_area AS da
                    JOIN expertise_area AS ea
                      ON ea.id_area = da.id_area
                    JOIN docente_expertise AS de
                      ON de.id_expertise = ea.id_expertise
                    JOIN area AS a
                      ON a.id_area = da.id_area
                    WHERE da.id_desafio = v_id_desafio
                      AND de.siape = v_siape;

                    SET v_justificativa = CONCAT(
                        'Classificação: ', v_classe,
                        ' | Áreas em comum: ', COALESCE(v_areas, 'Nenhuma')
                    );

                    SELECT COUNT(*)
                      INTO v_existe
                    FROM docente_desafio
                    WHERE siape = v_siape
                      AND id_desafio = v_id_desafio;

                    IF v_existe > 0 THEN
                        UPDATE docente_desafio
                        SET grau_aderencia = v_aderencia,
                            justificativa = v_justificativa
                        WHERE siape = v_siape
                          AND id_desafio = v_id_desafio;
                        SET v_atualizadas = v_atualizadas + 1;
                    ELSE
                        INSERT INTO docente_desafio
                            (siape, id_desafio, grau_aderencia, justificativa)
                        VALUES
                            (v_siape, v_id_desafio, v_aderencia, v_justificativa);
                        SET v_inseridas = v_inseridas + 1;
                    END IF;
                END IF;
            END LOOP loop_doc;
            CLOSE cur_doc;
        END;
    END LOOP loop_op;
    CLOSE cur_op;

    SELECT v_qtd_op AS oportunidades_analisadas,
           (SELECT COUNT(*) FROM docente) AS docentes_avaliados,
           v_inseridas AS compatibilidades_inseridas,
           v_atualizadas AS compatibilidades_atualizadas;
END//
DELIMITER ;

CALL sp_classificar_oportunidades();
