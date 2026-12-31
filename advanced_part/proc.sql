-- 1. подтвердить запись с проверкой смены и занятости мастера
CREATE OR REPLACE PROCEDURE Public.proc_confirm_booking(cur_booking_id INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    cur_master_id INTEGER;
    cur_status VARCHAR(20);
    cur_start TIMESTAMP;
    cur_end TIMESTAMP;
    total_mins INTEGER;
BEGIN
    SELECT b.master_id, b.status, b.booking_datetime
    INTO cur_master_id, cur_status, cur_start
    FROM Public.Booking AS b
    WHERE b.booking_id = cur_booking_id;

    IF cur_master_id IS NULL THEN
        RAISE EXCEPTION 'Запись с ID % не найдена', cur_booking_id;
    END IF;

    IF cur_status != 'scheduled' THEN
        RAISE EXCEPTION 'Нельзя подтвердить запись со статусом %', cur_status;
    END IF;

    -- считаем общую длительность заказанных услуг
    SELECT SUM(s.duration_min) INTO total_mins
    FROM Public.Booking_service AS bs
    INNER JOIN Public.Service AS s ON s.service_id = bs.service_id
    WHERE bs.booking_id = cur_booking_id;

    IF total_mins IS NULL THEN
        RAISE EXCEPTION 'В записи нет услуг';
    END IF;

    cur_end := cur_start + (total_mins * INTERVAL '1 minute');

    -- проверяем, есть ли у мастера рабочая смена в это время
    IF NOT EXISTS (
        SELECT 1
        FROM Public.Shift AS sh
        WHERE sh.master_id = cur_master_id
          AND sh.shift_date = CAST(cur_start AS DATE)
          AND (sh.shift_date + sh.start_time) <= cur_start
          AND (sh.shift_date + sh.end_time) >= cur_end
    ) THEN
        RAISE EXCEPTION 'Запись не попадает в рабочую смену мастера';
    END IF;

    -- проверяем, не занят ли мастер другой подтвержденной записью
    IF EXISTS (
        SELECT 1
        FROM Public.v_booking_details AS vb
        WHERE vb.master_id = cur_master_id
          AND vb.booking_id != cur_booking_id
          AND vb.status IN ('confirmed', 'completed')
          AND vb.booking_datetime < cur_end
          AND (vb.booking_datetime + (vb.total_minutes * INTERVAL '1 minute')) > cur_start
    ) THEN
        RAISE EXCEPTION 'На выбранное время мастер уже занят';
    END IF;

    -- подтверждаем запись
    UPDATE Public.Booking
    SET status = 'confirmed'
    WHERE booking_id = cur_booking_id;
END;
$$;

-- 2. Смена тарифа. Последний день старой цены входит в период.
CREATE OR REPLACE PROCEDURE Public.proc_change_price(
    cur_branch_id INTEGER, cur_service_id INTEGER, cur_amount NUMERIC, cur_from DATE
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF cur_amount IS NULL OR cur_amount < 0 OR cur_from IS NULL THEN
        RAISE EXCEPTION 'Проверьте цену и дату начала действия';
    END IF;

    UPDATE Public.Price
    SET valid_to = cur_from - 1
    WHERE branch_id = cur_branch_id
      AND service_id = cur_service_id
      AND valid_to IS NULL
      AND valid_from < cur_from;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Нет открытого тарифа с более ранней датой начала';
    END IF;

    INSERT INTO Public.Price (branch_id, service_id, amount, valid_from)
    VALUES (cur_branch_id, cur_service_id, cur_amount, cur_from);
END;
$$;
