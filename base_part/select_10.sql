-- 10. Услуги, которые заказывали, но ещё не оказывали
SELECT DISTINCT s.service_id, s.name
FROM public.service AS s
JOIN public.booking_service AS bs ON bs.service_id = s.service_id
WHERE NOT EXISTS (
    SELECT 1 FROM public.visit_service AS vs WHERE vs.service_id = s.service_id
)
ORDER BY s.name;
