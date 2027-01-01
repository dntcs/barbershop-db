-- 7. Клиенты с двумя и более визитами
WITH client_visits AS (
    SELECT b.client_id, COUNT(v.visit_id) AS visits
    FROM public.booking AS b
    JOIN public.visit AS v ON v.booking_id = b.booking_id
    GROUP BY b.client_id
)
SELECT c.client_id, c.name, cv.visits
FROM public.client AS c
JOIN client_visits AS cv ON cv.client_id = c.client_id
WHERE cv.visits > 1
ORDER BY c.client_id;
