-- ============================================================
-- Exercício 1: Função Nome_Nacionalidade
-- Recebe o nome de uma escuderia e retorna sua nacionalidade.
-- ============================================================

CREATE OR REPLACE FUNCTION Nome_Nacionalidade(p_constructor_name VARCHAR)
RETURNS TEXT
LANGUAGE plpgsql
AS $$
DECLARE
    v_nationality TEXT;
BEGIN
    SELECT nationality
      INTO STRICT v_nationality
      FROM constructors
     WHERE LOWER(name) = LOWER(p_constructor_name);

    RETURN v_nationality;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'Escuderia não encontrada: ' || p_constructor_name;
    WHEN TOO_MANY_ROWS THEN
        RETURN 'Mais de uma escuderia encontrada com o nome: ' || p_constructor_name;
END;
$$;

-- -------------------------------------------------------
-- Item 2: Testar com escuderia existente e não existente
-- -------------------------------------------------------

-- Escuderia que existe
SELECT Nome_Nacionalidade('Ferrari');

-- Escuderia que não existe
SELECT Nome_Nacionalidade('Escuderia Fantasma');

-- -------------------------------------------------------
-- Item 3: Listar a nacionalidade da escuderia de 5 pilotos
-- -------------------------------------------------------

SELECT
    d.given_name || ' ' || d.family_name AS piloto,
    c.name                               AS escuderia,
    Nome_Nacionalidade(c.name)           AS nacionalidade_escuderia
FROM results r
JOIN drivers      d ON d.id = r.driver_id
JOIN constructors c ON c.id = r.constructor_id
GROUP BY d.given_name, d.family_name, c.name
LIMIT 5;
