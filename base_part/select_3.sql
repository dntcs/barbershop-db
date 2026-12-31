-- 3. Выручка всех филиалов, включая филиалы без визитов
SELECT b.name, CASE WHEN SUM(v.total_amount) IS NULL THEN 0 ELSE SUM(v.total_amount) END AS revenue
FROM public.branch AS b
LEFT JOIN public.master AS m ON m.branch_id = b.branch_id
LEFT JOIN public.visit AS v ON v.master_id = m.master_id
GROUP BY b.branch_id, b.name
ORDER BY revenue DESC, b.name;
