-- 1. Записи на 3 июня с мастерами и услугами
SELECT b.booking_datetime, c.name AS client_name, m.last_name, s.name AS service_name
FROM public.booking AS b
JOIN public.client AS c ON c.client_id = b.client_id
JOIN public.master AS m ON m.master_id = b.master_id
JOIN public.booking_service AS bs ON bs.booking_id = b.booking_id
JOIN public.service AS s ON s.service_id = bs.service_id
WHERE b.booking_datetime >= DATE '2026-06-03' AND b.booking_datetime < DATE '2026-06-04'
    AND b.status IN ('scheduled', 'confirmed')
ORDER BY b.booking_datetime, s.name;
