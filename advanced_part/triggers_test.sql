BEGIN;

SELECT visit_id, total_amount FROM public.visit WHERE visit_id IN (1, 2) ORDER BY visit_id;

INSERT INTO public.visit_service (visit_id, service_id, price_at_moment)
VALUES (1, 1, 100);
SELECT visit_id, total_amount FROM public.visit WHERE visit_id = 1;

UPDATE public.visit_service SET price_at_moment = 150
WHERE visit_id = 1 AND service_id = 1;
SELECT visit_id, total_amount FROM public.visit WHERE visit_id = 1;

UPDATE public.visit_service SET visit_id = 2
WHERE visit_id = 1 AND service_id = 1;
SELECT visit_id, total_amount FROM public.visit WHERE visit_id IN (1, 2) ORDER BY visit_id;

DELETE FROM public.visit_service WHERE visit_id = 2 AND service_id = 1;
SELECT visit_id, total_amount FROM public.visit WHERE visit_id = 2;

SELECT supply_id, status FROM public.supply WHERE supply_id = 3;
UPDATE public.supply SET status = 'in_transit' WHERE supply_id = 3;
SELECT supply_id, status FROM public.supply WHERE supply_id = 3;

-- История услуги. Второй UPDATE не меняет данные и не создаёт версию.
UPDATE public.service SET duration_min = 46 WHERE service_id = 1;
UPDATE public.service SET duration_min = 46 WHERE service_id = 1;

SELECT service_id, name, duration_min, valid_from, valid_to
FROM public.service_history
WHERE service_id = 1
ORDER BY version_id;

ROLLBACK;
