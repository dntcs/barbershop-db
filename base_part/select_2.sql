-- 2. Количество визитов у каждого мастера
SELECT m.master_id, m.last_name, COUNT(v.visit_id) AS visit_count
FROM public.master AS m
LEFT JOIN public.visit AS v ON v.master_id = m.master_id
GROUP BY m.master_id, m.last_name
ORDER BY visit_count DESC, m.master_id;
