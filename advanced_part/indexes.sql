CREATE INDEX idx_booking_client_id ON Public.Booking (client_id);
CREATE INDEX idx_booking_master_date ON Public.Booking (master_id, booking_datetime, booking_id);
CREATE INDEX idx_visit_master_id ON Public.Visit (master_id);
CREATE INDEX idx_supply_supplier_date ON Public.Supply (supplier_id, supply_date);
CREATE INDEX idx_visit_consumable_material ON Public.Visit_consumable (consumable_id);

-- B-tree поддерживает поиск по равенству и диапазону дат.
-- 1. История записей клиента.
-- 2. Расписание мастера с сортировкой по времени и номеру записи.
-- 3. Визиты выбранного мастера.
-- 4. Поставки одного поставщика за период.
-- 5. Поиск визитов по расходному материалу.
