-- 12. Мастера со средней оценкой ниже четырёх
WITH ratings AS (
    SELECT v.master_id, COUNT(r.review_id) AS reviews, AVG(r.rating) AS avg_rating
    FROM public.visit AS v
    JOIN public.review AS r ON r.visit_id = v.visit_id
    GROUP BY v.master_id
)
SELECT m.master_id, m.last_name, r.reviews, r.avg_rating
FROM public.master AS m
JOIN ratings AS r ON r.master_id = m.master_id
WHERE r.avg_rating < 4
ORDER BY r.avg_rating, m.master_id;
