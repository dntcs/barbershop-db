-- 5. Услуги, добавленные во время визита
SELECT v.visit_id, s.name, vs.price_at_moment
FROM public.visit AS v
JOIN public.visit_service AS vs ON vs.visit_id = v.visit_id
JOIN public.service AS s ON s.service_id = vs.service_id
WHERE NOT EXISTS (
    SELECT 1 FROM public.booking_service AS bs
    WHERE bs.booking_id = v.booking_id AND bs.service_id = vs.service_id
)
ORDER BY v.visit_id, s.name;
