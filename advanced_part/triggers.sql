-- Триггер 1
CREATE OR REPLACE FUNCTION public.check_visit()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    booking_master integer;
    service_total numeric;
BEGIN
    SELECT master_id INTO booking_master
    FROM public.booking
    WHERE booking_id = NEW.booking_id;

    IF NEW.master_id != booking_master THEN
        RAISE EXCEPTION 'Мастер визита не совпадает с мастером записи %', NEW.booking_id;
    END IF;

    IF TG_OP = 'UPDATE' AND NEW.total_amount != OLD.total_amount THEN
        SELECT CASE WHEN SUM(price_at_moment) IS NULL THEN 0 ELSE SUM(price_at_moment) END INTO service_total
        FROM public.visit_service
        WHERE visit_id = NEW.visit_id;

        IF NEW.total_amount != service_total THEN
            RAISE EXCEPTION 'Сумма визита должна составлять %', service_total;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trig_check_visit
BEFORE INSERT OR UPDATE
ON public.visit
FOR EACH ROW
EXECUTE FUNCTION public.check_visit();

-- Триггер 2
CREATE OR REPLACE FUNCTION public.check_booking_master()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.master_id != NEW.master_id THEN
        IF EXISTS (SELECT 1 FROM public.visit WHERE booking_id = OLD.booking_id) THEN
            RAISE EXCEPTION 'Нельзя сменить мастера записи %, по которой уже есть визит', OLD.booking_id;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trig_check_booking_master
BEFORE UPDATE
ON public.booking
FOR EACH ROW
EXECUTE FUNCTION public.check_booking_master();

-- Триггер 3
CREATE OR REPLACE FUNCTION public.update_visit_total()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'DELETE' OR TG_OP = 'UPDATE' THEN
        UPDATE public.visit
        SET total_amount = (
            SELECT CASE WHEN SUM(price_at_moment) IS NULL THEN 0 ELSE SUM(price_at_moment) END
            FROM public.visit_service
            WHERE visit_id = OLD.visit_id
        )
        WHERE visit_id = OLD.visit_id;
    END IF;

    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE public.visit
        SET total_amount = (
            SELECT CASE WHEN SUM(price_at_moment) IS NULL THEN 0 ELSE SUM(price_at_moment) END
            FROM public.visit_service
            WHERE visit_id = NEW.visit_id
        )
        WHERE visit_id = NEW.visit_id;
    END IF;

    RETURN NULL;
END;
$$;

CREATE OR REPLACE TRIGGER trig_update_visit_total
AFTER INSERT OR UPDATE OR DELETE
ON public.visit_service
FOR EACH ROW
EXECUTE FUNCTION public.update_visit_total();

-- Триггер 4
CREATE OR REPLACE FUNCTION public.check_supply_status()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.status = NEW.status THEN
        RETURN NEW;
    END IF;

    IF (OLD.status = 'pending' AND NEW.status IN ('in_transit', 'cancelled'))
       OR (OLD.status = 'in_transit' AND NEW.status IN ('delivered', 'cancelled')) THEN
        RETURN NEW;
    END IF;

    RAISE EXCEPTION 'Нельзя изменить статус поставки с % на %', OLD.status, NEW.status;
END;
$$;

CREATE OR REPLACE TRIGGER trig_check_supply_status
BEFORE UPDATE
ON public.supply
FOR EACH ROW
EXECUTE FUNCTION public.check_supply_status();
