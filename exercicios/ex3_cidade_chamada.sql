-- ============================================================
-- Exercício 3: Procedimento Cidade_Chamada
-- Recebe o nome de uma cidade e exibe contagem + detalhes.
-- ============================================================

CREATE OR REPLACE PROCEDURE Cidade_Chamada(p_city_name TEXT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_count   INTEGER;
    v_city    RECORD;
    cur_cities CURSOR FOR
        SELECT
            ci.name       AS city_name,
            ci.population,
            co.name       AS country_name
          FROM cities   ci
          LEFT JOIN countries co ON co.id = ci.country_id
         WHERE LOWER(ci.name) = LOWER(p_city_name);
BEGIN
    -- Contar quantas cidades foram encontradas
    SELECT COUNT(*)
      INTO v_count
      FROM cities
     WHERE LOWER(name) = LOWER(p_city_name);

    RAISE NOTICE 'Contagem: %|', v_count;

    IF v_count = 0 THEN
        RAISE EXCEPTION 'Nenhuma cidade encontrada com o nome: %', p_city_name;
    END IF;

    -- Iterar e exibir cada cidade
    OPEN cur_cities;
    LOOP
        FETCH cur_cities INTO v_city;
        EXIT WHEN NOT FOUND;

        RAISE NOTICE 'Nome: %, População: %, País: %',
            v_city.city_name,
            COALESCE(v_city.population::TEXT, 'N/A'),
            COALESCE(v_city.country_name, 'N/A');
    END LOOP;
    CLOSE cur_cities;

EXCEPTION
    WHEN OTHERS THEN
        RAISE NOTICE 'Erro: %', SQLERRM;
END;
$$;

-- -------------------------------------------------------
-- Testes sugeridos
-- -------------------------------------------------------
CALL Cidade_Chamada('York');
CALL Cidade_Chamada('São Carlos');

-- Teste com cidade inexistente
CALL Cidade_Chamada('CidadeQuenaoExiste');
