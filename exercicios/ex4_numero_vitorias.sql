-- ============================================================
-- Exercício 4: Função Numero_vitorias
-- Recebe nome, sobrenome e (opcionalmente) ano.
-- Retorna a quantidade de vitórias (position_order = 1).
-- ============================================================

CREATE OR REPLACE FUNCTION Numero_vitorias(
    p_given_name  VARCHAR,
    p_family_name VARCHAR,
    p_year        INTEGER DEFAULT NULL
)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_wins    INTEGER;
    v_driver_id INTEGER;
BEGIN
    -- Verificar se o piloto existe
    SELECT id
      INTO STRICT v_driver_id
      FROM drivers
     WHERE LOWER(given_name)  = LOWER(p_given_name)
       AND LOWER(family_name) = LOWER(p_family_name);

    -- Contar vitórias com ou sem filtro de ano
    IF p_year IS NULL THEN
        SELECT COUNT(*)
          INTO v_wins
          FROM results r
         WHERE r.driver_id    = v_driver_id
           AND r.position_order = 1;
    ELSE
        SELECT COUNT(*)
          INTO v_wins
          FROM results r
          JOIN races   ra ON ra.id = r.race_id
          JOIN seasons s  ON s.id  = ra.season_id
         WHERE r.driver_id      = v_driver_id
           AND r.position_order = 1
           AND s.year           = p_year;
    END IF;

    RETURN v_wins;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE NOTICE 'Piloto não encontrado: % %', p_given_name, p_family_name;
        RETURN NULL;
    WHEN TOO_MANY_ROWS THEN
        RAISE NOTICE 'Mais de um piloto encontrado com o nome: % %', p_given_name, p_family_name;
        RETURN NULL;
END;
$$;

-- -------------------------------------------------------
-- Testes
-- -------------------------------------------------------

-- Total de vitórias de Ayrton Senna (sem filtro de ano)
SELECT Numero_vitorias('Ayrton', 'Senna') AS total_vitorias;

-- Vitórias de Michael Schumacher em 2004
SELECT Numero_vitorias('Michael', 'Schumacher', 2004) AS vitorias_2004;

-- Piloto inexistente
SELECT Numero_vitorias('Piloto', 'Inexistente') AS resultado;
