CREATE DATABASE IF NOT EXISTS bitcoin_tracker;
USE bitcoin_tracker;

CREATE TABLE IF NOT EXISTS bitcoin_prices (
    id INT AUTO_INCREMENT PRIMARY KEY,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    value DECIMAL(20,8),
    value_flag VARCHAR(10),
    last_update_quantity DECIMAL(20,8),
    last_update_quote_quantity DECIMAL(20,8),
    current_hour_open DECIMAL(20,8),
    current_hour_high DECIMAL(20,8),
    current_hour_low DECIMAL(20,8),
    current_hour_change_percentage DECIMAL(10,4),
    current_day_open DECIMAL(20,8),
    current_day_high DECIMAL(20,8),
    current_day_low DECIMAL(20,8),
    current_day_change_percentage DECIMAL(10,4),
    moving_24_hour_high DECIMAL(20,8),
    moving_24_hour_low DECIMAL(20,8),
    moving_24_hour_change_percentage DECIMAL(10,4),
    api_response JSON
);

CREATE TABLE IF NOT EXISTS price_metrics (
    id INT AUTO_INCREMENT PRIMARY KEY,
    date DATE,
    hour INT,
    avg_price DECIMAL(20,8),
    min_price DECIMAL(20,8),
    max_price DECIMAL(20,8),
    volume DECIMAL(20,8)
);

CREATE VIEW daily_summary AS
SELECT 
    DATE(timestamp) as date,
    ROUND(AVG(value), 2) as avg_price,
    MIN(current_day_low) as daily_low,
    MAX(current_day_high) as daily_high,
    ROUND(MAX(value) - MIN(value), 2) as daily_range
FROM bitcoin_prices
GROUP BY DATE(timestamp);

CREATE VIEW hourly_trends AS
SELECT 
    DATE(timestamp) as date,
    HOUR(timestamp) as hour,
    ROUND(AVG(value), 2) as avg_price,
    COUNT(*) as data_points
FROM bitcoin_prices
GROUP BY DATE(timestamp), HOUR(timestamp);