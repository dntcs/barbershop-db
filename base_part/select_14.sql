-- 14. Цена стрижки в сравнении с предыдущей ценой по филиалам
SELECT b.name AS branch_name, s.name AS service_name, p.valid_from, p.amount,
    LAG(p.amount) OVER (PARTITION BY b.branch_id ORDER BY p.valid_from, p.price_id) AS old_price
FROM public.price AS p
JOIN public.branch AS b ON b.branch_id = p.branch_id
JOIN public.service AS s ON s.service_id = p.service_id
WHERE s.name = 'Стрижка'
ORDER BY b.name, p.valid_from;
