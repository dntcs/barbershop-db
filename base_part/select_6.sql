-- 6. Стоимость каждой полученной поставки
SELECT s.supply_id, b.name, SUM(i.quantity * i.purchase_price) AS cost
FROM public.supply AS s
JOIN public.branch AS b ON b.branch_id = s.branch_id
JOIN public.supply_item AS i ON i.supply_id = s.supply_id
WHERE s.status = 'delivered'
GROUP BY s.supply_id, b.name
ORDER BY s.supply_id;
