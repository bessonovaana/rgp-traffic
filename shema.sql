-- 1. Тарифы
CREATE TABLE tariffs (
    tariff_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    price_per_gb NUMERIC(10, 2) NOT NULL CHECK (price_per_gb >= 0),
    monthly_fee NUMERIC(10, 2) NOT NULL CHECK (monthly_fee >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2. Абоненты
CREATE TABLE subscribers (
    subscriber_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    tariff_id INT NOT NULL REFERENCES tariffs(tariff_id),
    balance NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (balance >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'blocked', 'suspended'))
);

-- 3. Устройства абонентов
CREATE TABLE devices (
    device_id SERIAL PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES subscribers(subscriber_id) ON DELETE CASCADE,
    mac_address VARCHAR(17) NOT NULL UNIQUE,
    device_type VARCHAR(50) NOT NULL CHECK (device_type IN ('smartphone', 'router', 'laptop', 'tablet', 'iot')),
    registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. Точки доступа (сетевое оборудование)
CREATE TABLE access_points (
    ap_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(200) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'online' CHECK (status IN ('online', 'offline', 'maintenance'))
);

-- 5. Сессии интернет-трафика
CREATE TABLE sessions (
    session_id SERIAL PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES subscribers(subscriber_id),
    device_id INT NOT NULL REFERENCES devices(device_id),
    ap_id INT NOT NULL REFERENCES access_points(ap_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    bytes_uploaded BIGINT NOT NULL DEFAULT 0 CHECK (bytes_uploaded >= 0),
    bytes_downloaded BIGINT NOT NULL DEFAULT 0 CHECK (bytes_downloaded >= 0),
    duration_sec INT CHECK (duration_sec >= 0)
);

-- 6. Месячные лимиты трафика
CREATE TABLE monthly_limits (
    limit_id SERIAL PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES subscribers(subscriber_id),
    year INT NOT NULL CHECK (year >= 2020),
    month INT NOT NULL CHECK (month BETWEEN 1 AND 12),
    max_gb NUMERIC(10, 2) NOT NULL CHECK (max_gb > 0),
    used_gb NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (used_gb >= 0 AND used_gb <= max_gb),
    UNIQUE (subscriber_id, year, month)
);

-- 7. Платежи
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    subscriber_id INT NOT NULL REFERENCES subscribers(subscriber_id),
    amount NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    payment_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'failed'))
);

-- ИНДЕКСЫ для оптимизации (требование оценки "хорошо")
CREATE INDEX idx_sessions_subscriber ON sessions(subscriber_id);
CREATE INDEX idx_sessions_start_time ON sessions(start_time);
CREATE INDEX idx_payments_subscriber_date ON payments(subscriber_id, payment_date);