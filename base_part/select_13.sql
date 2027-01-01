-- 13. Порядковый номер визита каждого клиента
SELECT c.client_id, c.name, v.start_time,
    ROW_NUMBER() OVER (PARTITION BY c.client_id ORDER BY v.start_time, v.visit_id) AS visit_number
FROM public.client AS c
JOIN public.booking AS b ON b.client_id = c.client_id
JOIN public.visit AS v ON v.booking_id = b.booking_id
ORDER BY c.client_id, visit_number;
