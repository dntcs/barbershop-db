-- 9. Филиалы, где 2 июня стрижка стоила дороже среднего
WITH prices AS (
    SELECT b.name, p.amount
    FROM public.price AS p
    JOIN public.branch AS b ON b.branch_id = p.branch_id
    JOIN public.service AS s ON s.service_id = p.service_id
    WHERE s.name = 'Стрижка' AND p.valid_from <= DATE '2026-06-02'
        AND (p.valid_to IS NULL OR p.valid_to >= DATE '2026-06-02')
)
SELECT name, amount
FROM prices
WHERE amount > (SELECT AVG(amount) FROM prices)
ORDER BY amount DESC, name;
