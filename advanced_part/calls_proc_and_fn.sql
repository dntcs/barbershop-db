BEGIN;
-- Функции 1. fn_visits_per_day(cur_branch, from_d, to_d)
SELECT Public.fn_visits_per_day(1, '2026-04-04', '2026-06-02');

-- 2. fn_top_services(from_d, to_d)
SELECT * FROM Public.fn_top_services('2026-04-04', '2026-06-02');

-- 3. fn_avg_review_time(cur_master_id)
SELECT Public.fn_avg_review_time(16);
SELECT Public.fn_avg_review_time(999); -- выведет NULL, так как мастер с id = 999 не существует или не имеет отзывов

-- Процедуры 1. proc_confirm_booking(booking)
CALL Public.proc_confirm_booking(1884);
-- CALL Public.proc_confirm_booking(99999); -- выведет ошибку "Запись с ID 99999 не найдена", т.к. такой записи не существует в базе

SELECT booking_id, master_id, booking_datetime, status
FROM Public.Booking
WHERE booking_id = 1884;

-- 2. proc_change_price(branch, service, amount, from_d)
CALL Public.proc_change_price(1, 1, 1100, '2026-07-01');

SELECT price_id, branch_id, service_id, amount, valid_from, valid_to
FROM Public.Price
WHERE branch_id = 1 AND service_id = 1
ORDER BY valid_from;
ROLLBACK;
