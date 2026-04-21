-- ============================================================
-- Exercício 5: Função Pais_Continente (com cursor obrigatório)
-- Retorna nome e continente dos países com nome ≤ 15 caracteres.
-- ============================================================

CREATE OR REPLACE FUNCTION Pais_Continente()
RETURNS TABLE (
    pais       TEXT,
    continente TEXT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_record RECORD;
    cur_paises CURSOR FOR
        SELECT
            co.name AS pais_nome,
            ct.name AS continente_nome
          FROM countries  co
          LEFT JOIN continents ct ON ct.id = co.continent_id
         WHERE LENGTH(co.name) <= 15
         ORDER BY co.name;
BEGIN
    OPEN cur_paises;

    LOOP
        FETCH cur_paises INTO v_record;
        EXIT WHEN NOT FOUND;

        pais       := v_record.pais_nome;
        continente := v_record.continente_nome;
        RETURN NEXT;
    END LOOP;

    CLOSE cur_paises;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE NOTICE 'Nenhum país encontrado com nome de até 15 caracteres.';
END;
$$;

-- -------------------------------------------------------
-- Testes
-- -------------------------------------------------------

-- Listar todos os países
SELECT * FROM Pais_Continente();

-- Contagem total (exigida pelo enunciado)
SELECT COUNT(*) FROM Pais_Continente();
