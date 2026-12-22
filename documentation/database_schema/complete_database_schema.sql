
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `account_risk` (
  `account_id` varchar(10) NOT NULL,
  `customer_id` varchar(10) NOT NULL,
  `branch_name` varchar(100) NOT NULL,
  `account_status` varchar(20) NOT NULL,
  `total_transactions` int NOT NULL,
  `suspicious_transactions` int NOT NULL,
  `total_alerts` int NOT NULL,
  `highest_risk_score` int NOT NULL,
  `risk_category` varchar(20) NOT NULL,
  PRIMARY KEY (`account_id`),
  CONSTRAINT `fk_account_risk_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `accounts` (
  `account_id` varchar(10) NOT NULL,
  `customer_id` varchar(10) NOT NULL,
  `account_type` varchar(30) NOT NULL,
  `branch_name` varchar(100) NOT NULL,
  `account_open_date` date NOT NULL,
  `account_status` varchar(20) NOT NULL,
  `available_balance` decimal(15,2) NOT NULL,
  PRIMARY KEY (`account_id`),
  KEY `idx_accounts_customer` (`customer_id`),
  KEY `idx_accounts_branch` (`branch_name`),
  CONSTRAINT `fk_accounts_branch` FOREIGN KEY (`branch_name`) REFERENCES `branches` (`branch_name`),
  CONSTRAINT `fk_accounts_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `branches` (
  `branch_id` varchar(10) NOT NULL,
  `branch_name` varchar(100) NOT NULL,
  `city` varchar(100) NOT NULL,
  `state` varchar(100) NOT NULL,
  `branch_manager` varchar(100) NOT NULL,
  PRIMARY KEY (`branch_id`),
  UNIQUE KEY `uq_branches_branch_name` (`branch_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `customer_id` varchar(10) NOT NULL,
  `customer_name` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `city` varchar(100) NOT NULL,
  `state` varchar(100) NOT NULL,
  `registration_date` date NOT NULL,
  PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `detection_rule_summary` (
  `detection_rule` varchar(10) NOT NULL,
  `alert_count` int NOT NULL,
  PRIMARY KEY (`detection_rule`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `suspicious_activity_alerts` (
  `alert_id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `transaction_id` varchar(20) NOT NULL,
  `account_id` varchar(10) NOT NULL,
  `transaction_amount` decimal(15,2) NOT NULL,
  `detection_rule` varchar(10) NOT NULL,
  `risk_category` varchar(20) NOT NULL,
  `reason` text NOT NULL,
  `risk_score` int NOT NULL,
  PRIMARY KEY (`alert_id`),
  UNIQUE KEY `uq_alert_transaction_rule` (`transaction_id`,`detection_rule`),
  KEY `idx_alert_account` (`account_id`),
  KEY `idx_alert_rule` (`detection_rule`),
  KEY `idx_alert_risk_category` (`risk_category`),
  CONSTRAINT `fk_alert_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`account_id`),
  CONSTRAINT `fk_alert_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`transaction_id`)
) ENGINE=InnoDB AUTO_INCREMENT=512 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transaction_risk` (
  `transaction_id` varchar(20) NOT NULL,
  `account_id` varchar(10) NOT NULL,
  `transaction_date` date NOT NULL,
  `transaction_time` time NOT NULL,
  `transaction_type` varchar(20) NOT NULL,
  `transaction_amount` decimal(15,2) NOT NULL,
  `transaction_mode` varchar(30) NOT NULL,
  `merchant_name` varchar(100) NOT NULL,
  `transaction_location` varchar(100) NOT NULL,
  `transaction_status` varchar(20) NOT NULL,
  `account_status` varchar(20) NOT NULL,
  `branch_name` varchar(100) NOT NULL,
  `risk_score` int NOT NULL,
  `alert_count` int NOT NULL,
  `detection_rules` text,
  `risk_reasons` text NOT NULL,
  `risk_category` varchar(20) NOT NULL,
  PRIMARY KEY (`transaction_id`),
  KEY `idx_transaction_risk_category` (`risk_category`),
  KEY `idx_transaction_risk_account` (`account_id`),
  KEY `idx_transaction_risk_date` (`transaction_date`),
  CONSTRAINT `fk_transaction_risk_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`account_id`),
  CONSTRAINT `fk_transaction_risk_transaction` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transactions` (
  `transaction_id` varchar(20) NOT NULL,
  `account_id` varchar(10) NOT NULL,
  `transaction_date` date NOT NULL,
  `transaction_time` time NOT NULL,
  `transaction_type` varchar(20) NOT NULL,
  `transaction_amount` decimal(15,2) NOT NULL,
  `transaction_mode` varchar(30) NOT NULL,
  `merchant_name` varchar(100) NOT NULL,
  `transaction_location` varchar(100) NOT NULL,
  `transaction_status` varchar(20) NOT NULL,
  PRIMARY KEY (`transaction_id`),
  KEY `idx_transactions_account` (`account_id`),
  KEY `idx_transactions_date` (`transaction_date`),
  KEY `idx_transactions_status` (`transaction_status`),
  KEY `idx_transactions_account_date` (`account_id`,`transaction_date`),
  CONSTRAINT `fk_transactions_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

