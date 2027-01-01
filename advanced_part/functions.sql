CREATE OR REPLACE FUNCTION Public.fn_visits_per_day(cur_branch_id INTEGER, from_d DATE, to_d DATE)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
BEGIN
    IF from_d > to_d THEN RETURN NULL;
    END IF;
    RETURN (
        SELECT ROUND(CAST(COUNT(v.visit_id) AS NUMERIC) / (to_d - from_d + 1), 2)
        FROM Public.Visit AS v
        JOIN Public.Master AS m ON m.master_id = v.master_id
        WHERE m.branch_id = cur_branch_id AND v.start_time >= from_d AND v.start_time < to_d + 1
    );
END;
$$;

CREATE OR REPLACE FUNCTION Public.fn_top_services(from_d DATE, to_d DATE)
RETURNS TABLE (service_name VARCHAR, service_count BIGINT, avg_price NUMERIC)
LANGUAGE sql
AS $$
    SELECT s.name, COUNT(*) AS service_count, ROUND(AVG(vs.price_at_moment), 2)
    FROM Public.Visit_service AS vs
    JOIN Public.Service AS s ON s.service_id = vs.service_id
    JOIN Public.Visit AS v ON v.visit_id = vs.visit_id
    WHERE v.start_time >= from_d AND v.start_time < to_d + 1
    GROUP BY s.service_id, s.name
    ORDER BY service_count DESC, s.service_id
    LIMIT 5;
$$;

CREATE OR REPLACE FUNCTION Public.fn_avg_review_time(cur_master_id INTEGER)
RETURNS INTERVAL
LANGUAGE sql
AS $$
    SELECT AVG(r.created_at - v.end_time)
    FROM Public.Visit AS v
    JOIN Public.Review AS r ON r.visit_id = v.visit_id
    WHERE v.master_id = cur_master_id;
$$;
