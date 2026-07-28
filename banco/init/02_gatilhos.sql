------------------------------------------------------------
-- 1. Especialização disjuntiva
------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_verifica_transporte()
RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM guindaste
        WHERE nome_servico = NEW.nome_servico
    ) THEN
        RAISE EXCEPTION
            'Serviço % já pertence ao subtipo Guindaste.',
            NEW.nome_servico;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_transporte_disjunto
BEFORE INSERT OR UPDATE
ON transporte
FOR EACH ROW
EXECUTE FUNCTION fn_verifica_transporte();



CREATE OR REPLACE FUNCTION fn_verifica_guindaste()
RETURNS TRIGGER AS
$$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM transporte
        WHERE nome_servico = NEW.nome_servico
    ) THEN
        RAISE EXCEPTION
            'Serviço % já pertence ao subtipo Transporte.',
            NEW.nome_servico;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_guindaste_disjunto
BEFORE INSERT OR UPDATE
ON guindaste
FOR EACH ROW
EXECUTE FUNCTION fn_verifica_guindaste();



------------------------------------------------------------
-- 2. Valida serviço e calcula preço
------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_calcula_preco()
RETURNS TRIGGER AS
$$
DECLARE
    v_empresa      empresa.nome_emp%TYPE;
    v_preco_hora   NUMERIC;
    v_acrescimo    NUMERIC;
    v_limite       NUMERIC;
BEGIN

    --------------------------------------------------------
    -- Descobre a empresa responsável pelo pedido
    --------------------------------------------------------

    SELECT nome_emp
    INTO v_empresa
    FROM pedido
    WHERE cod_pedido = NEW.cod_pedido;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Pedido % inexistente.',
            NEW.cod_pedido;
    END IF;


    --------------------------------------------------------
    -- Verifica se a empresa oferece o serviço na cidade
    --------------------------------------------------------

    SELECT preco_hora
    INTO v_preco_hora
    FROM oferece
    WHERE nome_emp = v_empresa
      AND nome_servico = NEW.nome_servico
      AND nome_cidade = NEW.nome_cidade
      AND uf = NEW.uf;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'A empresa % não oferece o serviço % em %/%.',
            v_empresa,
            NEW.nome_servico,
            NEW.nome_cidade,
            NEW.uf;
    END IF;


    --------------------------------------------------------
    -- Enquanto o serviço não foi executado,
    -- mantém preço igual a zero.
    --------------------------------------------------------

    IF NEW.tempo_exec IS NULL THEN
        NEW.preco := 0;
        RETURN NEW;
    END IF;


    --------------------------------------------------------
    -- Transporte
    --------------------------------------------------------

    IF EXISTS (
        SELECT 1
        FROM transporte
        WHERE nome_servico = NEW.nome_servico
    ) THEN

        SELECT prec_acres, limite
        INTO v_acrescimo, v_limite
        FROM transporte
        WHERE nome_servico = NEW.nome_servico;

        IF COALESCE(NEW.peso_carga,0) > v_limite THEN
            RAISE EXCEPTION
                'Peso da carga excede o limite permitido.';
        END IF;

        NEW.preco :=
              (EXTRACT(EPOCH FROM NEW.tempo_exec)/3600.0)
            * v_preco_hora
            + COALESCE(NEW.peso_carga,0) * v_acrescimo;


    --------------------------------------------------------
    -- Guindaste
    --------------------------------------------------------

    ELSIF EXISTS (
        SELECT 1
        FROM guindaste
        WHERE nome_servico = NEW.nome_servico
    ) THEN

        SELECT prec_acres, limite
        INTO v_acrescimo, v_limite
        FROM guindaste
        WHERE nome_servico = NEW.nome_servico;

        IF COALESCE(NEW.altura_utilizada,0) > v_limite THEN
            RAISE EXCEPTION
                'Altura utilizada excede o limite permitido.';
        END IF;

        NEW.preco :=
              (EXTRACT(EPOCH FROM NEW.tempo_exec)/3600.0)
            * v_preco_hora
            + COALESCE(NEW.altura_utilizada,0) * v_acrescimo;

    ELSE

        RAISE EXCEPTION
            'Serviço % não pertence a nenhuma especialização.',
            NEW.nome_servico;

    END IF;

    RETURN NEW;

END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_calcula_preco
BEFORE INSERT OR UPDATE
ON compoe
FOR EACH ROW
EXECUTE FUNCTION fn_calcula_preco();



------------------------------------------------------------
-- 3. Atualiza automaticamente o preço total do pedido
------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_atualiza_total()
RETURNS TRIGGER AS
$$
DECLARE
    v_pedido INTEGER;
BEGIN

    v_pedido := COALESCE(NEW.cod_pedido, OLD.cod_pedido);

    UPDATE pedido
       SET preco_tot =
           COALESCE(
               (
                   SELECT SUM(preco)
                   FROM compoe
                   WHERE cod_pedido = v_pedido
               ),
               0
           )
     WHERE cod_pedido = v_pedido;

    RETURN NULL;

END;
$$ LANGUAGE plpgsql;



CREATE TRIGGER trg_total_insert
AFTER INSERT
ON compoe
FOR EACH ROW
EXECUTE FUNCTION fn_atualiza_total();



CREATE TRIGGER trg_total_update
AFTER UPDATE
ON compoe
FOR EACH ROW
EXECUTE FUNCTION fn_atualiza_total();



CREATE TRIGGER trg_total_delete
AFTER DELETE
ON compoe
FOR EACH ROW
EXECUTE FUNCTION fn_atualiza_total();