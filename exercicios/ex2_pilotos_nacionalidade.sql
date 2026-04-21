-- ============================================================
-- Exercício 2: Função Pilotos_Nacionalidade
-- Recebe uma nacionalidade e imprime todos os pilotos dela.
-- ============================================================

CREATE OR REPLACE FUNCTION Pilotos_Nacionalidade(p_nationality VARCHAR)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
    v_driver  RECORD;
    v_counter INTEGER := 0;
    cur_drivers CURSOR FOR
        SELECT given_name, family_name
          FROM drivers
         WHERE LOWER(nationality) = LOWER(p_nationality)
         ORDER BY family_name, given_name;
BEGIN
    OPEN cur_drivers;

    LOOP
        FETCH cur_drivers INTO v_driver;
        EXIT WHEN NOT FOUND;

        v_counter := v_counter + 1;
        RAISE NOTICE '% Nome: % %',
            v_counter,
            v_driver.given_name,
            v_driver.family_name;
    END LOOP;

    CLOSE cur_drivers;

    IF v_counter = 0 THEN
        RAISE EXCEPTION 'Nenhum piloto encontrado para a nacionalidade: %', p_nationality;
    END IF;

    RAISE NOTICE 'Total de pilotos encontrados: %', v_counter;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Erro: %', SQLERRM;
END;
$$;

-- -------------------------------------------------------
-- Teste: listar pilotos brasileiros
-- -------------------------------------------------------
SELECT Pilotos_Nacionalidade('Brazilian');

-- Teste: nacionalidade inexistente
SELECT Pilotos_Nacionalidade('Atlantean');
