-- 15. Выручка филиала нарастающим итогом после каждого визита
WITH branch_visits AS (
    SELECT m.branch_id, v.visit_id, v.start_time, v.total_amount,
        ROW_NUMBER() OVER (PARTITION BY m.branch_id ORDER BY v.start_time, v.visit_id) AS visit_number
    FROM public.visit AS v
    JOIN public.master AS m ON m.master_id = v.master_id
)
SELECT b.name, v.start_time, v.total_amount, SUM(p.total_amount) AS revenue_to_date
FROM branch_visits AS v
JOIN public.branch AS b ON b.branch_id = v.branch_id
JOIN branch_visits AS p ON p.branch_id = v.branch_id AND p.visit_number <= v.visit_number
GROUP BY b.name, v.visit_id, v.start_time, v.total_amount
ORDER BY b.name, v.start_time, v.visit_id;
