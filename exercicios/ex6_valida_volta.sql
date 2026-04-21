-- ============================================================
-- Exercício 6: Função Valida_Volta
-- Valida se uma nova volta pode ser inserida na tabela Lap_Times.
--
-- Observação: A tabela Lap_Times não está definida no init.sql
-- fornecido. Este código pressupõe a estrutura abaixo, que é
-- compatível com o dataset Kaggle de F1:
--
-- CREATE TABLE IF NOT EXISTS lap_times (
--     race_id   BIGINT  NOT NULL,
--     driver_id INTEGER NOT NULL,
--     lap       INTEGER NOT NULL,
--     position  INTEGER,
--     time      INTERVAL,
--     milliseconds INTEGER,
--     PRIMARY KEY (race_id, driver_id, lap),
--     CONSTRAINT fk_lap_times_race   FOREIGN KEY (race_id)
--         REFERENCES races(id)   ON DELETE CASCADE ON UPDATE CASCADE,
--     CONSTRAINT fk_lap_times_driver FOREIGN KEY (driver_id)
--         REFERENCES drivers(id) ON DELETE RESTRICT ON UPDATE CASCADE
-- );
-- ============================================================

CREATE OR REPLACE FUNCTION Valida_Volta(
    p_nome_autodromo   TEXT,
    p_pais_autodromo   TEXT,
    p_ano              INTEGER,
    p_prenome_piloto   VARCHAR,
    p_sobrenome_piloto VARCHAR,
    p_numero_volta     INTEGER
)
RETURNS TABLE (
    id_piloto  INTEGER,
    id_corrida BIGINT,
    status_cod INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_driver_id    INTEGER;
    v_race_id      BIGINT;
    v_circuit_id   INTEGER;
    v_max_lap      INTEGER;
    v_lap_exists   BOOLEAN;
    v_country_id   INTEGER;
BEGIN
    -- -------------------------------------------------------
    -- 1) Verificar se o piloto existe  → status 3
    -- -------------------------------------------------------
    SELECT d.id
      INTO v_driver_id
      FROM drivers d
     WHERE LOWER(d.given_name)  = LOWER(p_prenome_piloto)
       AND LOWER(d.family_name) = LOWER(p_sobrenome_piloto)
     LIMIT 1;

    IF v_driver_id IS NULL THEN
        id_piloto  := NULL;
        id_corrida := NULL;
        status_cod := 3;
        RETURN NEXT;
        RETURN;
    END IF;

    -- -------------------------------------------------------
    -- 2) Verificar se o autódromo existe no país → status 4
    -- -------------------------------------------------------
    SELECT co.id
      INTO v_country_id
      FROM countries co
     WHERE LOWER(co.name) = LOWER(p_pais_autodromo)
     LIMIT 1;

    SELECT ci.id
      INTO v_circuit_id
      FROM circuits ci
      JOIN cities    cy ON cy.id = ci.city_id
      JOIN countries co ON co.id = cy.country_id
     WHERE LOWER(ci.name) = LOWER(p_nome_autodromo)
       AND co.id = v_country_id
     LIMIT 1;

    IF v_circuit_id IS NULL THEN
        id_piloto  := NULL;
        id_corrida := NULL;
        status_cod := 4;
        RETURN NEXT;
        RETURN;
    END IF;

    -- -------------------------------------------------------
    -- 3) Verificar se existe corrida nesse autódromo no ano → status 5
    -- -------------------------------------------------------
    SELECT r.id
      INTO v_race_id
      FROM races   r
      JOIN seasons s ON s.id = r.season_id
     WHERE r.circuit_id = v_circuit_id
       AND s.year       = p_ano
     LIMIT 1;

    IF v_race_id IS NULL THEN
        id_piloto  := NULL;
        id_corrida := NULL;
        status_cod := 5;
        RETURN NEXT;
        RETURN;
    END IF;

    -- -------------------------------------------------------
    -- A partir daqui, piloto e corrida existem.
    -- Consultar a situação das voltas do piloto nessa corrida.
    -- -------------------------------------------------------

    -- Verificar se o piloto não correu nenhuma volta → status 2
    SELECT MAX(lt.lap)
      INTO v_max_lap
      FROM lap_times lt
     WHERE lt.race_id   = v_race_id
       AND lt.driver_id = v_driver_id;

    IF v_max_lap IS NULL THEN
        -- Piloto não tem nenhuma volta registrada
        id_piloto  := v_driver_id;
        id_corrida := v_race_id;
        status_cod := 2;
        RETURN NEXT;
        RETURN;
    END IF;

    -- Verificar se a volta já existe → status 1
    SELECT EXISTS (
        SELECT 1
          FROM lap_times lt
         WHERE lt.race_id   = v_race_id
           AND lt.driver_id = v_driver_id
           AND lt.lap       = p_numero_volta
    ) INTO v_lap_exists;

    IF v_lap_exists THEN
        id_piloto  := v_driver_id;
        id_corrida := v_race_id;
        status_cod := 1;
        RETURN NEXT;
        RETURN;
    END IF;

    -- Verificar se a volta anterior existe (sequência correta) → status 6
    IF v_max_lap <> (p_numero_volta - 1) THEN
        id_piloto  := v_driver_id;
        id_corrida := v_race_id;
        status_cod := 6;
        RETURN NEXT;
        RETURN;
    END IF;

    -- Tudo certo: volta pode ser inserida → status 0
    id_piloto  := v_driver_id;
    id_corrida := v_race_id;
    status_cod := 0;
    RETURN NEXT;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Erro inesperado em Valida_Volta: %', SQLERRM;
        id_piloto  := NULL;
        id_corrida := NULL;
        status_cod := -1;
        RETURN NEXT;
END;
$$;

-- -------------------------------------------------------
-- Testes
-- -------------------------------------------------------

-- Status 0: volta válida para inserção (ajuste os parâmetros conforme seus dados)
SELECT * FROM Valida_Volta('Circuit de Monaco', 'Monaco', 2023, 'Lewis', 'Hamilton', 5);

-- Status 3: piloto inexistente
SELECT * FROM Valida_Volta('Circuit de Monaco', 'Monaco', 2023, 'Piloto', 'Inexistente', 1);

-- Status 4: autódromo inexistente no país
SELECT * FROM Valida_Volta('Autódromo Fantasma', 'Brazil', 2023, 'Lewis', 'Hamilton', 1);

-- Status 5: corrida não existe no ano
SELECT * FROM Valida_Volta('Circuit de Monaco', 'Monaco', 1800, 'Lewis', 'Hamilton', 1);
