DROP TABLE IF EXISTS operation_history CASCADE;
DROP TABLE IF EXISTS block_requests CASCADE;
DROP TABLE IF EXISTS number_assignments CASCADE;
DROP TABLE IF EXISTS sim_cards CASCADE;
DROP TABLE IF EXISTS phone_numbers CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS tariffs CASCADE;
DROP TABLE IF EXISTS subscribers CASCADE;

CREATE TABLE subscribers (
    subscriber_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    passport_number VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    CHECK (status IN ('active', 'inactive'))
);

CREATE TABLE tariffs (
    tariff_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tariff_name VARCHAR(80) NOT NULL UNIQUE,
    monthly_fee NUMERIC(10, 2) NOT NULL,
    internet_gb INTEGER NOT NULL,
    minutes_count INTEGER NOT NULL,
    sms_count INTEGER NOT NULL,
    CHECK (monthly_fee >= 0),
    CHECK (internet_gb >= 0),
    CHECK (minutes_count >= 0),
    CHECK (sms_count >= 0)
);

CREATE TABLE employees (
    employee_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    login VARCHAR(40) NOT NULL UNIQUE,
    position_name VARCHAR(80) NOT NULL
);

CREATE TABLE phone_numbers (
    phone_number_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    msisdn VARCHAR(11) NOT NULL UNIQUE,
    region_name VARCHAR(80) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'available',
    CHECK (msisdn ~ '^[0-9]{11}$'),
    CHECK (status IN ('available', 'reserved', 'assigned', 'blocked'))
);

CREATE TABLE sim_cards (
    sim_card_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    iccid VARCHAR(20) NOT NULL UNIQUE,
    imsi VARCHAR(15) NOT NULL UNIQUE,
    status VARCHAR(20) NOT NULL DEFAULT 'in_stock',
    received_at DATE NOT NULL,
    CHECK (iccid ~ '^[0-9]{19,20}$'),
    CHECK (imsi ~ '^[0-9]{15}$'),
    CHECK (status IN ('in_stock', 'issued', 'blocked', 'lost'))
);

CREATE TABLE number_assignments (
    assignment_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subscriber_id BIGINT NOT NULL REFERENCES subscribers(subscriber_id),
    phone_number_id BIGINT NOT NULL REFERENCES phone_numbers(phone_number_id),
    sim_card_id BIGINT NOT NULL REFERENCES sim_cards(sim_card_id),
    tariff_id BIGINT NOT NULL REFERENCES tariffs(tariff_id),
    employee_id BIGINT NOT NULL REFERENCES employees(employee_id),
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    CHECK (status IN ('active', 'closed')),
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE block_requests (
    block_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assignment_id BIGINT NOT NULL REFERENCES number_assignments(assignment_id),
    employee_id BIGINT NOT NULL REFERENCES employees(employee_id),
    reason_text VARCHAR(200) NOT NULL,
    blocked_at TIMESTAMP NOT NULL,
    unblocked_at TIMESTAMP,
    status VARCHAR(20) NOT NULL,
    CHECK (status IN ('blocked', 'unblocked')),
    CHECK (unblocked_at IS NULL OR unblocked_at >= blocked_at)
);

CREATE TABLE operation_history (
    operation_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assignment_id BIGINT REFERENCES number_assignments(assignment_id),
    employee_id BIGINT NOT NULL REFERENCES employees(employee_id),
    operation_type VARCHAR(30) NOT NULL,
    operation_time TIMESTAMP NOT NULL,
    details VARCHAR(250) NOT NULL,
    CHECK (operation_type IN ('issue', 'block', 'unblock', 'tariff_change', 'close'))
);

CREATE INDEX idx_subscribers_status ON subscribers(status);
CREATE INDEX idx_phone_numbers_status ON phone_numbers(status);
CREATE INDEX idx_operation_history_time ON operation_history(operation_time);
CREATE INDEX idx_number_assignments_subscriber ON number_assignments(subscriber_id);
CREATE UNIQUE INDEX idx_active_assignment_number ON number_assignments(phone_number_id) WHERE status = 'active';
CREATE UNIQUE INDEX idx_active_assignment_sim_card ON number_assignments(sim_card_id) WHERE status = 'active';
