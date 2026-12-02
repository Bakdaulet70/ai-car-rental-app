-- =====================================================================
-- Автокөлікті қысқа мерзімге жалға алу және броньдау жүйесі
-- Деректер қоры: PostgreSQL
-- DFD қоймалары: D1 Клиенттер = clients, D2 Автокөліктер = cars,
--                D3 Броньдар = bookings, D4 Төлемдер = payments
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0. Скриптті қайта іске қосу үшін ескі кестелерді өшіру
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS car_feature_links;
DROP TABLE IF EXISTS car_features;
DROP TABLE IF EXISTS cars;
DROP TABLE IF EXISTS clients;
DROP TABLE IF EXISTS staff;

-- ---------------------------------------------------------------------
-- 1. Кестелерді құру (CREATE TABLE)
-- ---------------------------------------------------------------------

-- Қызметкерлер: Менеджер және Әкімші
CREATE TABLE staff (
    staff_id    SERIAL PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    role        VARCHAR(20)  NOT NULL CHECK (role IN ('manager', 'admin'))
);

-- D1 Клиенттер
CREATE TABLE clients (
    client_id       SERIAL PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    phone           VARCHAR(20)  NOT NULL,
    email           VARCHAR(100) NOT NULL UNIQUE,
    license_number  VARCHAR(20)  NOT NULL,
    license_expiry  DATE         NOT NULL,
    license_status  VARCHAR(20)  NOT NULL DEFAULT 'pending'
                    CHECK (license_status IN ('pending', 'approved', 'rejected')),
    verified_by     INTEGER,
    FOREIGN KEY (verified_by) REFERENCES staff (staff_id)
);

-- D2 Автокөліктер
CREATE TABLE cars (
    car_id          SERIAL PRIMARY KEY,
    brand           VARCHAR(50)   NOT NULL,
    model           VARCHAR(50)   NOT NULL,
    plate_number    VARCHAR(20)   NOT NULL UNIQUE,
    price_per_hour  NUMERIC(10,2) NOT NULL CHECK (price_per_hour > 0),
    location        VARCHAR(100)  NOT NULL,
    status          VARCHAR(20)   NOT NULL DEFAULT 'available'
                    CHECK (status IN ('available', 'maintenance')),
    added_by        INTEGER       NOT NULL,
    FOREIGN KEY (added_by) REFERENCES staff (staff_id)
);

-- Автокөлік мүмкіндіктері
CREATE TABLE car_features (
    feature_id  SERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE
);

-- Аралық кесте: cars <-> car_features (M:N)
CREATE TABLE car_feature_links (
    car_id      INTEGER NOT NULL,
    feature_id  INTEGER NOT NULL,
    PRIMARY KEY (car_id, feature_id),
    FOREIGN KEY (car_id)     REFERENCES cars (car_id),
    FOREIGN KEY (feature_id) REFERENCES car_features (feature_id)
);

-- D3 Броньдар
CREATE TABLE bookings (
    booking_id   SERIAL PRIMARY KEY,
    client_id    INTEGER       NOT NULL,
    car_id       INTEGER       NOT NULL,
    start_time   TIMESTAMP     NOT NULL,
    end_time     TIMESTAMP     NOT NULL,
    status       VARCHAR(20)   NOT NULL
                 CHECK (status IN ('pending', 'confirmed', 'cancelled')),
    total_price  NUMERIC(10,2) NOT NULL,
    CHECK (end_time > start_time),
    FOREIGN KEY (client_id) REFERENCES clients (client_id),
    FOREIGN KEY (car_id)    REFERENCES cars (car_id)
);

-- D4 Төлемдер
CREATE TABLE payments (
    payment_id  SERIAL PRIMARY KEY,
    booking_id  INTEGER       NOT NULL,
    amount      NUMERIC(10,2) NOT NULL,
    status      VARCHAR(20)   NOT NULL CHECK (status IN ('success', 'failed')),
    paid_at     TIMESTAMP     NOT NULL,
    FOREIGN KEY (booking_id) REFERENCES bookings (booking_id)
);

-- ---------------------------------------------------------------------
-- 2. Тестілік деректер (INSERT)
-- ---------------------------------------------------------------------

INSERT INTO staff (full_name, email, role) VALUES
    ('Nurlan Bekov',        'nurlan.bekov@carrent.kz',   'manager'),
    ('Saltanat Akhmetova',  'saltanat.a@carrent.kz',     'admin'),
    ('Erlan Sadykov',       'erlan.sadykov@carrent.kz',  'manager');

INSERT INTO clients (full_name, phone, email, license_number, license_expiry, license_status, verified_by) VALUES
    ('Aidar Nurlanov',   '+77011234501', 'aidar.n@mail.kz',    'KZ100200301', '2030-05-14', 'approved', 1),
    ('Aigerim Saparova', '+77011234502', 'aigerim.s@mail.kz',  'KZ100200302', '2029-09-01', 'approved', 1),
    ('Dauren Kasymov',   '+77011234503', 'dauren.k@mail.kz',   'KZ100200303', '2031-02-20', 'approved', 3),
    ('Madina Omarova',   '+77011234504', 'madina.o@mail.kz',   'KZ100200304', '2028-11-30', 'approved', 3),
    ('Yerzhan Tulegenov','+77011234505', 'yerzhan.t@mail.kz',  'KZ100200305', '2032-07-07', 'pending',  NULL);

INSERT INTO cars (brand, model, plate_number, price_per_hour, location, status, added_by) VALUES
    ('Toyota',    'Camry',    '123ABC02', 2500.00, 'Almaty, Dostyk Ave',       'available',   2),
    ('Hyundai',   'Elantra',  '456DEF02', 2000.00, 'Almaty, Abay Ave',         'available',   2),
    ('Kia',       'K5',       '789GHI02', 2200.00, 'Almaty, Al-Farabi Ave',    'available',   2),
    ('Chevrolet', 'Cobalt',   '321JKL02', 1500.00, 'Almaty, Raiymbek Ave',     'available',   2),
    ('Skoda',     'Octavia',  '654MNO02', 1800.00, 'Almaty, Seifullin Ave',    'maintenance', 2);

INSERT INTO car_features (name) VALUES
    ('Automatic transmission'),
    ('GPS navigation'),
    ('Child seat'),
    ('Air conditioning'),
    ('Bluetooth');

INSERT INTO car_feature_links (car_id, feature_id) VALUES
    (1, 1),
    (1, 2),
    (2, 1),
    (3, 4),
    (4, 5);

INSERT INTO bookings (client_id, car_id, start_time, end_time, status, total_price) VALUES
    (1, 1, '2026-12-05 10:00:00', '2026-12-05 18:00:00', 'confirmed', 20000.00),
    (2, 2, '2026-12-06 09:00:00', '2026-12-06 14:00:00', 'confirmed', 10000.00),
    (1, 3, '2026-12-07 09:00:00', '2026-12-08 09:00:00', 'confirmed', 52800.00),
    (3, 2, '2026-12-09 12:00:00', '2026-12-09 15:00:00', 'cancelled',  6000.00),
    (4, 4, '2026-12-10 08:00:00', '2026-12-10 14:00:00', 'confirmed',  9000.00);

INSERT INTO payments (booking_id, amount, status, paid_at) VALUES
    (1, 20000.00, 'success', '2026-12-04 15:20:00'),
    (2, 10000.00, 'success', '2026-12-05 11:05:00'),
    (3, 52800.00, 'success', '2026-12-06 18:40:00'),
    (4,  6000.00, 'failed',  '2026-12-08 20:10:00'),
    (5,  9000.00, 'success', '2026-12-09 10:30:00');

-- ---------------------------------------------------------------------
-- 3. Сұраныстар
-- ---------------------------------------------------------------------

-- Сұраныс 1: JOIN (4 кесте: bookings, clients, cars, payments)
-- Әр броньның клиенті, автокөлігі және төлем нәтижесі
SELECT b.booking_id,
       cl.full_name AS client,
       c.brand || ' ' || c.model AS car,
       b.start_time,
       b.total_price,
       b.status AS booking_status,
       p.status AS payment_status
FROM bookings b
JOIN clients  cl ON cl.client_id  = b.client_id
JOIN cars     c  ON c.car_id      = b.car_id
JOIN payments p  ON p.booking_id  = b.booking_id
ORDER BY b.booking_id;

-- Сұраныс 2: GROUP BY
-- Әр автокөлік бойынша сәтті төленген броньдар саны және жалпы түскен сома
SELECT c.brand,
       c.model,
       COUNT(b.booking_id) AS paid_bookings,
       SUM(p.amount)       AS total_income
FROM cars c
JOIN bookings b ON b.car_id     = c.car_id
JOIN payments p ON p.booking_id = b.booking_id
WHERE p.status = 'success'
GROUP BY c.car_id, c.brand, c.model
ORDER BY total_income DESC;
