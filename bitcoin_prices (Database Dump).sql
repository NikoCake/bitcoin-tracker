-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 15, 2025 at 04:06 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `bitcoin_tracker`
--

-- --------------------------------------------------------

--
-- Table structure for table `bitcoin_prices`
--

CREATE TABLE `bitcoin_prices` (
  `id` int(11) NOT NULL,
  `timestamp` datetime DEFAULT current_timestamp(),
  `value` decimal(20,8) DEFAULT NULL,
  `value_flag` varchar(10) DEFAULT NULL,
  `last_update_quantity` decimal(20,8) DEFAULT NULL,
  `last_update_quote_quantity` decimal(20,8) DEFAULT NULL,
  `current_hour_open` decimal(20,8) DEFAULT NULL,
  `current_hour_high` decimal(20,8) DEFAULT NULL,
  `current_hour_low` decimal(20,8) DEFAULT NULL,
  `current_hour_change_percentage` decimal(10,4) DEFAULT NULL,
  `current_day_open` decimal(20,8) DEFAULT NULL,
  `current_day_high` decimal(20,8) DEFAULT NULL,
  `current_day_low` decimal(20,8) DEFAULT NULL,
  `current_day_change_percentage` decimal(10,4) DEFAULT NULL,
  `moving_24_hour_high` decimal(20,8) DEFAULT NULL,
  `moving_24_hour_low` decimal(20,8) DEFAULT NULL,
  `moving_24_hour_change_percentage` decimal(10,4) DEFAULT NULL,
  `api_response` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`api_response`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `bitcoin_prices`
--

INSERT INTO `bitcoin_prices` (`id`, `timestamp`, `value`, `value_flag`, `last_update_quantity`, `last_update_quote_quantity`, `current_hour_open`, `current_hour_high`, `current_hour_low`, `current_hour_change_percentage`, `current_day_open`, `current_day_high`, `current_day_low`, `current_day_change_percentage`, `moving_24_hour_high`, `moving_24_hour_low`, `moving_24_hour_change_percentage`, `api_response`) VALUES
(1, '2024-12-15 14:30:00', 90345.67000000, 'up', 0.08500000, 7684.32000000, 90123.45000000, 90567.89000000, 89987.65000000, 0.2500, 89234.56000000, 90789.01000000, 88890.12000000, 1.2500, 91234.56000000, 88234.56000000, 2.3900, '{\"source\": \"coinbase\", \"confidence\": \"high\", \"market_cap\": 1780234567890}'),
(2, '2024-12-15 14:25:00', 90234.56000000, 'down', 0.06500000, 5867.89000000, 90123.45000000, 90456.78000000, 90123.45000000, 0.1200, 89234.56000000, 90789.01000000, 88890.12000000, 1.1200, 91234.56000000, 88234.56000000, 2.2700, '{\"source\": \"binance\", \"confidence\": \"high\", \"market_cap\": 1778876543210}'),
(3, '2024-12-15 14:20:00', 90289.12000000, 'up', 0.14500000, 13089.12000000, 90123.45000000, 90678.90000000, 90012.34000000, 0.1800, 89234.56000000, 90789.01000000, 88890.12000000, 1.1800, 91234.56000000, 88234.56000000, 2.3200, '{\"source\": \"kraken\", \"confidence\": \"high\", \"market_cap\": 1779765432109}'),
(4, '2024-12-15 14:15:00', 90123.45000000, 'down', 0.09500000, 8567.89000000, 90123.45000000, 90234.56000000, 89876.54000000, 0.0000, 89234.56000000, 90789.01000000, 88890.12000000, 1.0000, 91234.56000000, 88234.56000000, 2.1400, '{\"source\": \"coinbase\", \"confidence\": \"high\", \"market_cap\": 1777123456789}'),
(5, '2024-12-15 14:10:00', 90212.34000000, 'up', 0.12000000, 10834.56000000, 89876.54000000, 90345.67000000, 89765.43000000, 0.3700, 89234.56000000, 90789.01000000, 88890.12000000, 1.1000, 91234.56000000, 88234.56000000, 2.2100, '{\"source\": \"binance\", \"confidence\": \"high\", \"market_cap\": 1778567890123}'),
(6, '2024-12-15 14:05:00', 89876.54000000, 'down', 0.07500000, 6745.32000000, 89876.54000000, 90123.45000000, 89567.89000000, 0.0000, 89234.56000000, 90789.01000000, 88890.12000000, 0.7200, 91234.56000000, 88234.56000000, 1.8600, '{\"source\": \"kraken\", \"confidence\": \"high\", \"market_cap\": 1769876543210}'),
(7, '2024-12-15 14:00:00', 89876.54000000, 'equal', 0.18500000, 16654.32000000, 89876.54000000, 90012.34000000, 89654.32000000, 0.0000, 89234.56000000, 90789.01000000, 88890.12000000, 0.7200, 91234.56000000, 88234.56000000, 1.8600, '{\"source\": \"coinbase\", \"confidence\": \"high\", \"market_cap\": 1769987654321}'),
(8, '2024-12-14 22:30:00', 89234.56000000, 'up', 0.12500000, 11167.89000000, 88890.12000000, 89567.89000000, 88654.32000000, 0.3900, 88234.56000000, 89876.54000000, 87654.32000000, 1.1300, 90789.01000000, 87654.32000000, 1.8000, '{\"source\": \"binance\", \"confidence\": \"high\", \"market_cap\": 1754321098765}'),
(9, '2024-12-14 15:45:00', 88890.12000000, 'down', 0.09500000, 8456.78000000, 89234.56000000, 89567.89000000, 88234.56000000, -0.3900, 88234.56000000, 89876.54000000, 87654.32000000, 0.7400, 90789.01000000, 87654.32000000, 1.4100, '{\"source\": \"coinbase\", \"confidence\": \"high\", \"market_cap\": 1749876543210}'),
(10, '2024-12-13 11:20:00', 88234.56000000, 'down', 0.11000000, 9712.34000000, 89234.56000000, 89654.32000000, 87890.12000000, -1.1200, 90123.45000000, 90789.01000000, 87654.32000000, -2.1000, 91234.56000000, 87654.32000000, -0.8800, '{\"source\": \"kraken\", \"confidence\": \"high\", \"market_cap\": 1734567890123}'),
(11, '2024-12-12 09:15:00', 90123.45000000, 'up', 0.19500000, 17567.89000000, 88901.23000000, 90456.78000000, 88456.78000000, 1.3700, 88901.23000000, 90789.01000000, 87654.32000000, 1.3700, 91234.56000000, 87654.32000000, 2.8100, '{\"source\": \"coinbase\", \"confidence\": \"high\", \"market_cap\": 1770123456789}'),
(12, '2024-12-11 16:40:00', 88901.23000000, 'down', 0.08500000, 7567.89000000, 90123.45000000, 90456.78000000, 88234.56000000, -1.3500, 87654.32000000, 90456.78000000, 86543.21000000, 1.4200, 91234.56000000, 86543.21000000, 2.7200, '{\"source\": \"binance\", \"confidence\": \"high\", \"market_cap\": 1745678901234}'),
(13, '2024-12-10 14:20:00', 87654.32000000, 'up', 0.14500000, 12709.87000000, 86543.21000000, 88234.56000000, 86123.45000000, 1.2800, 86543.21000000, 88901.23000000, 85432.10000000, 1.2800, 90789.01000000, 85432.10000000, 2.6000, '{\"source\": \"kraken\", \"confidence\": \"high\", \"market_cap\": 1723456789012}'),
(14, '2024-12-10 10:30:00', 86543.21000000, 'equal', 0.16500000, 14289.01000000, 86543.21000000, 87123.45000000, 86123.45000000, 0.0000, 86543.21000000, 88901.23000000, 85432.10000000, 0.0000, 90789.01000000, 85432.10000000, 1.3000, '{\"source\": \"coinbase\", \"confidence\": \"high\", \"market_cap\": 1701234567890}');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bitcoin_prices`
--
ALTER TABLE `bitcoin_prices`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bitcoin_prices`
--
ALTER TABLE `bitcoin_prices`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
