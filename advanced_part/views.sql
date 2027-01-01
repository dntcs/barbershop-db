-- 1. Расписание и заказанные услуги
CREATE VIEW Public.v_booking_details AS
SELECT b.booking_id, b.booking_datetime, b.status, c.client_id, c.name AS client_name,
    m.master_id, m.last_name, m.first_name, br.branch_id, br.name AS branch_name,
    SUM(s.duration_min) AS total_minutes, COUNT(bs.service_id) AS service_count
FROM Public.Booking AS b
INNER JOIN Public.Client AS c ON c.client_id = b.client_id
INNER JOIN Public.Master AS m ON m.master_id = b.master_id
INNER JOIN Public.Branch AS br ON br.branch_id = m.branch_id
INNER JOIN Public.Booking_service AS bs ON bs.booking_id = b.booking_id
INNER JOIN Public.Service AS s ON s.service_id = bs.service_id
GROUP BY b.booking_id, c.client_id, m.master_id, br.branch_id;

-- 2. Действующие тарифы
CREATE VIEW Public.v_current_prices AS
SELECT p.price_id, p.branch_id, b.name AS branch_name, p.service_id, s.name AS service_name,
    p.amount, p.valid_from, p.valid_to
FROM Public.Price AS p
INNER JOIN Public.Branch AS b ON b.branch_id = p.branch_id
INNER JOIN Public.Service AS s ON s.service_id = p.service_id
WHERE p.valid_from <= CURRENT_DATE
  AND (p.valid_to IS NULL OR p.valid_to >= CURRENT_DATE);

-- 3. Состав и стоимость поставок
CREATE VIEW Public.v_supply_totals AS
SELECT s.supply_id, s.branch_id, s.supplier_id, s.supply_date, s.status,
    COUNT(i.consumable_id) AS item_count, SUM(i.quantity * i.purchase_price) AS total_cost
FROM Public.Supply AS s
INNER JOIN Public.Supply_item AS i ON i.supply_id = s.supply_id
GROUP BY s.supply_id;

-- 4. Остатки материалов
CREATE VIEW Public.v_consumable_stock AS
SELECT b.branch_id, c.consumable_id, c.name, c.unit, c.min_stock,
    (
        SELECT CASE WHEN SUM(i.quantity) IS NULL THEN 0 ELSE SUM(i.quantity) END
        FROM Public.Supply AS s
        INNER JOIN Public.Supply_item AS i ON i.supply_id = s.supply_id
        WHERE s.branch_id = b.branch_id AND i.consumable_id = c.consumable_id AND s.status = 'delivered'
    ) - (
        SELECT CASE WHEN SUM(vc.quantity_used) IS NULL THEN 0 ELSE SUM(vc.quantity_used) END
        FROM Public.Visit_consumable AS vc
        INNER JOIN Public.Visit AS v ON v.visit_id = vc.visit_id
        INNER JOIN Public.Master AS m ON m.master_id = v.master_id
        WHERE m.branch_id = b.branch_id AND vc.consumable_id = c.consumable_id
    ) AS stock
FROM Public.Branch AS b, Public.Consumable AS c;

-- 5. Месячная выручка филиалов
CREATE MATERIALIZED VIEW Public.mv_monthly_branch_revenue AS
SELECT m.branch_id, CAST(date_trunc('month', v.start_time) AS DATE) AS month,
    COUNT(v.visit_id) AS visit_count, SUM(v.total_amount) AS revenue,
    ROUND(AVG(v.total_amount), 2) AS average_check
FROM Public.Visit AS v
INNER JOIN Public.Master AS m ON m.master_id = v.master_id
GROUP BY m.branch_id, CAST(date_trunc('month', v.start_time) AS DATE);

-- 6. Визиты и оценки мастеров
CREATE MATERIALIZED VIEW Public.mv_master_performance AS
SELECT m.master_id, COUNT(v.visit_id) AS visit_count,
    CASE WHEN SUM(v.total_amount) IS NULL THEN 0 ELSE SUM(v.total_amount) END AS revenue,
    COUNT(r.review_id) AS review_count, ROUND(AVG(r.rating), 2) AS average_rating
FROM Public.Master AS m
LEFT JOIN Public.Visit AS v ON v.master_id = m.master_id
LEFT JOIN Public.Review AS r ON r.visit_id = v.visit_id
GROUP BY m.master_id;

