-- 8. Клиенты без визитов
SELECT c.client_id, c.name, c.phone
FROM public.client AS c
WHERE NOT EXISTS (
    SELECT 1
    FROM public.booking AS b
    JOIN public.visit AS v ON v.booking_id = b.booking_id
    WHERE b.client_id = c.client_id
)
ORDER BY c.client_id;
