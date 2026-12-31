BEGIN;

CREATE TABLE public.service_history (
    version_id SERIAL PRIMARY KEY,
    service_id INTEGER NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    duration_min INTEGER NOT NULL,
    valid_from TIMESTAMP NOT NULL,
    valid_to TIMESTAMP
);

CREATE INDEX idx_service_history_service_id ON public.service_history (service_id);

INSERT INTO public.service_history (service_id, name, description, duration_min, valid_from)
SELECT service_id, name, description, duration_min, CURRENT_TIMESTAMP
FROM public.service;

CREATE OR REPLACE FUNCTION public.trg_service_scd2()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        IF OLD.service_id = NEW.service_id
           AND OLD.name = NEW.name
           AND OLD.duration_min = NEW.duration_min
           AND (OLD.description = NEW.description
                OR (OLD.description IS NULL AND NEW.description IS NULL)) THEN
            RETURN NULL;
        END IF;
    END IF;

    IF TG_OP = 'UPDATE' OR TG_OP = 'DELETE' THEN
        UPDATE public.service_history
        SET valid_to = CURRENT_TIMESTAMP
        WHERE service_id = OLD.service_id AND valid_to IS NULL;
    END IF;

    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        INSERT INTO public.service_history (service_id, name, description, duration_min, valid_from)
        VALUES (NEW.service_id, NEW.name, NEW.description, NEW.duration_min, CURRENT_TIMESTAMP);
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trig_service_scd2
AFTER INSERT OR UPDATE OR DELETE ON public.service
FOR EACH ROW
EXECUTE FUNCTION public.trg_service_scd2();

COMMIT;
