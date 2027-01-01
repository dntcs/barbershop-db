-- 4. История цены стрижки в филиале «Уфа — Парковая»
SELECT p.valid_from, p.valid_to, p.amount
FROM public.price AS p
JOIN public.branch AS b ON b.branch_id = p.branch_id
JOIN public.service AS s ON s.service_id = p.service_id
WHERE b.name = 'Уфа — Парковая' AND s.name = 'Стрижка'
ORDER BY p.valid_from;
