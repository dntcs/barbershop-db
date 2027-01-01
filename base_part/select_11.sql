-- 11. Расход материалов в филиале «Уфа — Парковая»
SELECT c.name, c.unit, SUM(vc.quantity_used) AS used
FROM public.visit_consumable AS vc
JOIN public.consumable AS c ON c.consumable_id = vc.consumable_id
JOIN public.visit AS v ON v.visit_id = vc.visit_id
JOIN public.master AS m ON m.master_id = v.master_id
JOIN public.branch AS b ON b.branch_id = m.branch_id
WHERE b.name = 'Уфа — Парковая'
GROUP BY c.consumable_id, c.name, c.unit
ORDER BY c.name;
