CREATE DATABASE  IF NOT EXISTS `hr_payroll_project` 
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--

-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `acc_emp_accounts`
--

DROP TABLE IF EXISTS `acc_emp_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `acc_emp_accounts` (
  `salary_id` int NOT NULL AUTO_INCREMENT,
  `payroll_run_id` int NOT NULL,
  `emp_id` int NOT NULL,
  `salary_month` date NOT NULL,
  `gross_salary` decimal(12,2) NOT NULL,
  `basic_salary` decimal(12,2) NOT NULL,
  `working_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `payable_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `lop_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `earned_gross` decimal(12,2) NOT NULL DEFAULT '0.00',
  `earned_basic` decimal(12,2) NOT NULL DEFAULT '0.00',
  `overtime_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `incentive_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `bonus_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `adjustment_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `pf_percent` decimal(5,2) NOT NULL DEFAULT '0.00',
  `pf_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `pt_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `tds_percent` decimal(5,2) NOT NULL DEFAULT '0.00',
  `tds_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `penalty_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `other_deduction` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_earnings` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total_deductions` decimal(12,2) NOT NULL DEFAULT '0.00',
  `net_salary` decimal(12,2) NOT NULL DEFAULT '0.00',
  `status` enum('CALCULATED','FINALIZED') NOT NULL DEFAULT 'CALCULATED',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `att_month_id` int DEFAULT NULL,
  `advance_deduction` decimal(12,2) NOT NULL DEFAULT '0.00',
  `insurance_deduction` decimal(12,2) NOT NULL DEFAULT '0.00',
  `remarks` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`salary_id`),
  UNIQUE KEY `uk_accounts_emp_month` (`emp_id`,`salary_month`),
  UNIQUE KEY `uk_accounts_att_month` (`att_month_id`),
  KEY `fk_accounts_run` (`payroll_run_id`),
  CONSTRAINT `fk_accounts_att_month` FOREIGN KEY (`att_month_id`) REFERENCES `att_emp_monthly` (`att_month_id`),
  CONSTRAINT `fk_accounts_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `fk_accounts_run` FOREIGN KEY (`payroll_run_id`) REFERENCES `pay_payroll_runs` (`run_id`),
  CONSTRAINT `chk_accounts_month` CHECK ((dayofmonth(`salary_month`) = 1)),
  CONSTRAINT `chk_accounts_values` CHECK (((`gross_salary` >= 0) and (`basic_salary` >= 0) and (`working_days` >= 0) and (`payable_days` >= 0) and (`lop_days` >= 0) and (`earned_gross` >= 0) and (`earned_basic` >= 0) and (`overtime_amount` >= 0) and (`incentive_amount` >= 0) and (`bonus_amount` >= 0) and (`pf_amount` >= 0) and (`pt_amount` >= 0) and (`tds_amount` >= 0) and (`penalty_amount` >= 0) and (`other_deduction` >= 0) and (`pf_percent` between 0 and 100) and (`tds_percent` between 0 and 100)))
) ENGINE=InnoDB AUTO_INCREMENT=497 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_accounts_before_insert` BEFORE INSERT ON `acc_emp_accounts` FOR EACH ROW BEGIN
    SET NEW.total_earnings =
          COALESCE(NEW.earned_gross, 0)
        + COALESCE(NEW.overtime_amount, 0)
        + COALESCE(NEW.incentive_amount, 0)
        + COALESCE(NEW.bonus_amount, 0)
        + COALESCE(NEW.adjustment_amount, 0);

    SET NEW.total_deductions =
          COALESCE(NEW.pf_amount, 0)
        + COALESCE(NEW.pt_amount, 0)
        + COALESCE(NEW.tds_amount, 0)
        + COALESCE(NEW.penalty_amount, 0)
        + COALESCE(NEW.other_deduction, 0)
        + COALESCE(NEW.advance_deduction, 0)
        + COALESCE(NEW.insurance_deduction, 0);

    SET NEW.net_salary =
        NEW.total_earnings - NEW.total_deductions;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_accounts_before_update` BEFORE UPDATE ON `acc_emp_accounts` FOR EACH ROW BEGIN
    IF OLD.status = 'FINALIZED' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT =
                'A finalized payslip cannot be changed. Use a salary adjustment instead.';
    END IF;

    SET NEW.total_earnings =
          COALESCE(NEW.earned_gross, 0)
        + COALESCE(NEW.overtime_amount, 0)
        + COALESCE(NEW.incentive_amount, 0)
        + COALESCE(NEW.bonus_amount, 0)
        + COALESCE(NEW.adjustment_amount, 0);

    SET NEW.total_deductions =
          COALESCE(NEW.pf_amount, 0)
        + COALESCE(NEW.pt_amount, 0)
        + COALESCE(NEW.tds_amount, 0)
        + COALESCE(NEW.penalty_amount, 0)
        + COALESCE(NEW.other_deduction, 0)
        + COALESCE(NEW.advance_deduction, 0)
        + COALESCE(NEW.insurance_deduction, 0);

    SET NEW.net_salary =
        NEW.total_earnings - NEW.total_deductions;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_accounts_after_update` AFTER UPDATE ON `acc_emp_accounts` FOR EACH ROW BEGIN
    IF NOT (OLD.overtime_amount <=> NEW.overtime_amount AND OLD.incentive_amount <=> NEW.incentive_amount
            AND OLD.bonus_amount <=> NEW.bonus_amount AND OLD.pt_amount <=> NEW.pt_amount
            AND OLD.tds_percent <=> NEW.tds_percent AND OLD.tds_amount <=> NEW.tds_amount
            AND OLD.penalty_amount <=> NEW.penalty_amount AND OLD.other_deduction <=> NEW.other_deduction
            AND OLD.advance_deduction <=> NEW.advance_deduction AND OLD.insurance_deduction <=> NEW.insurance_deduction
            AND OLD.adjustment_amount <=> NEW.adjustment_amount
            AND OLD.remarks <=> NEW.remarks AND OLD.status <=> NEW.status) THEN
        INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
        VALUES ('acc_emp_accounts', NEW.salary_id, 'UPDATE',
            JSON_OBJECT('emp_id', OLD.emp_id, 'salary_month', OLD.salary_month, 'overtime', OLD.overtime_amount,
                        'adjustment', OLD.adjustment_amount, 'incentive', OLD.incentive_amount, 'bonus', OLD.bonus_amount, 'pt', OLD.pt_amount,
                        'tds', OLD.tds_amount, 'penalty', OLD.penalty_amount, 'other', OLD.other_deduction,
                        'advance', OLD.advance_deduction, 'insurance', OLD.insurance_deduction,
                        'net', OLD.net_salary, 'status', OLD.status),
            JSON_OBJECT('emp_id', NEW.emp_id, 'salary_month', NEW.salary_month, 'overtime', NEW.overtime_amount,
                        'adjustment', NEW.adjustment_amount, 'incentive', NEW.incentive_amount, 'bonus', NEW.bonus_amount, 'pt', NEW.pt_amount,
                        'tds', NEW.tds_amount, 'penalty', NEW.penalty_amount, 'other', NEW.other_deduction,
                        'advance', NEW.advance_deduction, 'insurance', NEW.insurance_deduction,
                        'net', NEW.net_salary, 'status', NEW.status),
            COALESCE(@current_user_id, USER()));
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `acc_employee_statutory`
--

DROP TABLE IF EXISTS `acc_employee_statutory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `acc_employee_statutory` (
  `emp_id` int NOT NULL,
  `pan_enc` varbinary(255) DEFAULT NULL,
  `pan_last4` char(4) DEFAULT NULL,
  `uan` char(12) DEFAULT NULL,
  `pf_number` varchar(30) DEFAULT NULL,
  `esi_number` varchar(20) DEFAULT NULL,
  `pf_applicable` enum('Y','N') NOT NULL DEFAULT 'N',
  `esi_applicable` enum('Y','N') NOT NULL DEFAULT 'N',
  `pt_applicable` enum('Y','N') NOT NULL DEFAULT 'N',
  `bank_name` varchar(100) DEFAULT NULL,
  `account_holder` varchar(150) DEFAULT NULL,
  `account_no_enc` varbinary(255) DEFAULT NULL,
  `account_last4` char(4) DEFAULT NULL,
  `ifsc` char(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uk_statutory_uan` (`uan`),
  CONSTRAINT `fk_statutory_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `chk_statutory_acc4` CHECK (((`account_last4` is null) or regexp_like(`account_last4`,_utf8mb4'^[0-9]{4}$'))),
  CONSTRAINT `chk_statutory_ifsc` CHECK (((`ifsc` is null) or regexp_like(`ifsc`,_utf8mb4'^[A-Z]{4}0[A-Z0-9]{6}$'))),
  CONSTRAINT `chk_statutory_pan4` CHECK (((`pan_last4` is null) or regexp_like(`pan_last4`,_utf8mb4'^[0-9]{3}[A-Z]$'))),
  CONSTRAINT `chk_statutory_uan` CHECK (((`uan` is null) or regexp_like(`uan`,_utf8mb4'^[0-9]{12}$')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `att_emp_daily`
--

DROP TABLE IF EXISTS `att_emp_daily`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `att_emp_daily` (
  `att_id` int NOT NULL AUTO_INCREMENT,
  `emp_id` int NOT NULL,
  `attendance_date` date NOT NULL,
  `attendance_status` enum('P','HD','WH','AB','LT','WO','PL','HW') NOT NULL,
  `late_count` int NOT NULL DEFAULT '0',
  `attendance_point` decimal(5,2) NOT NULL DEFAULT '0.00',
  `check_in` datetime DEFAULT NULL,
  `check_out` datetime DEFAULT NULL,
  `overtime_minutes` int NOT NULL DEFAULT '0',
  `remarks` varchar(300) DEFAULT NULL,
  `source_file_name` varchar(200) DEFAULT NULL,
  `upload_batch_id` int DEFAULT NULL,
  `is_corrected` enum('Y','N') NOT NULL DEFAULT 'N',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`att_id`),
  UNIQUE KEY `uk_daily_emp_date` (`emp_id`,`attendance_date`),
  KEY `fk_daily_batch` (`upload_batch_id`),
  KEY `idx_daily_date_status` (`attendance_date`,`attendance_status`),
  CONSTRAINT `fk_daily_batch` FOREIGN KEY (`upload_batch_id`) REFERENCES `att_upload_batches` (`batch_id`),
  CONSTRAINT `fk_daily_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `chk_daily_times` CHECK (((`check_in` is null) or (`check_out` is null) or (`check_out` >= `check_in`))),
  CONSTRAINT `chk_daily_values` CHECK (((`late_count` >= 0) and (`attendance_point` >= 0) and (`overtime_minutes` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=2933 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_attendance_after_insert` AFTER INSERT ON `att_emp_daily` FOR EACH ROW BEGIN
    INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
    VALUES ('emp_attendance_daily', NEW.att_id, 'INSERT', NULL,
        JSON_OBJECT('emp_id', NEW.emp_id, 'date', NEW.attendance_date,
                    'status', NEW.attendance_status, 'late_count', NEW.late_count),
        COALESCE(@current_user_id, USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_daily_refresh_after_insert` AFTER INSERT ON `att_emp_daily` FOR EACH ROW BEGIN
    IF IFNULL(@skip_auto_refresh, 0) = 0 THEN
        CALL sp_refresh_cycle(NEW.emp_id, NEW.attendance_date);
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_daily_refresh_after_update` AFTER UPDATE ON `att_emp_daily` FOR EACH ROW BEGIN
    IF IFNULL(@skip_auto_refresh, 0) = 0
       AND NOT (OLD.emp_id <=> NEW.emp_id AND OLD.attendance_date <=> NEW.attendance_date
                AND OLD.attendance_status <=> NEW.attendance_status AND OLD.late_count <=> NEW.late_count
                AND OLD.overtime_minutes <=> NEW.overtime_minutes) THEN
        CALL sp_refresh_cycle(NEW.emp_id, NEW.attendance_date);
        IF NOT (OLD.emp_id <=> NEW.emp_id AND OLD.attendance_date <=> NEW.attendance_date) THEN
            CALL sp_refresh_cycle(OLD.emp_id, OLD.attendance_date);
        END IF;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_attendance_after_update` AFTER UPDATE ON `att_emp_daily` FOR EACH ROW BEGIN
    DECLARE v_old_json JSON;
    DECLARE v_new_json JSON;

    -- Build JSON containing ONLY the columns that actually changed
    SET v_old_json = JSON_MERGE_PATCH(
        '{}',
        IF(NOT (OLD.emp_id <=> NEW.emp_id), JSON_OBJECT('emp_id', OLD.emp_id), NULL),
        IF(NOT (OLD.attendance_date <=> NEW.attendance_date), JSON_OBJECT('date', OLD.attendance_date), NULL),
        IF(NOT (OLD.attendance_status <=> NEW.attendance_status), JSON_OBJECT('status', OLD.attendance_status), NULL),
        IF(NOT (OLD.late_count <=> NEW.late_count), JSON_OBJECT('late_count', OLD.late_count), NULL),
        IF(NOT (OLD.check_in <=> NEW.check_in), JSON_OBJECT('check_in', OLD.check_in), NULL),
        IF(NOT (OLD.check_out <=> NEW.check_out), JSON_OBJECT('check_out', OLD.check_out), NULL),
        IF(NOT (OLD.overtime_minutes <=> NEW.overtime_minutes), JSON_OBJECT('overtime_minutes', OLD.overtime_minutes), NULL),
        IF(NOT (OLD.remarks <=> NEW.remarks), JSON_OBJECT('remarks', OLD.remarks), NULL)
    );

    -- Only insert an audit row if at least one tracked column changed
    IF JSON_LENGTH(v_old_json) > 0 THEN
        SET v_new_json = JSON_MERGE_PATCH(
            '{}',
            IF(NOT (OLD.emp_id <=> NEW.emp_id), JSON_OBJECT('emp_id', NEW.emp_id), NULL),
            IF(NOT (OLD.attendance_date <=> NEW.attendance_date), JSON_OBJECT('date', NEW.attendance_date), NULL),
            IF(NOT (OLD.attendance_status <=> NEW.attendance_status), JSON_OBJECT('status', NEW.attendance_status), NULL),
            IF(NOT (OLD.late_count <=> NEW.late_count), JSON_OBJECT('late_count', NEW.late_count), NULL),
            IF(NOT (OLD.check_in <=> NEW.check_in), JSON_OBJECT('check_in', NEW.check_in), NULL),
            IF(NOT (OLD.check_out <=> NEW.check_out), JSON_OBJECT('check_out', NEW.check_out), NULL),
            IF(NOT (OLD.overtime_minutes <=> NEW.overtime_minutes), JSON_OBJECT('overtime_minutes', NEW.overtime_minutes), NULL),
            IF(NOT (OLD.remarks <=> NEW.remarks), JSON_OBJECT('remarks', NEW.remarks), NULL)
        );

        INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
        VALUES ('att_emp_daily', NEW.att_id, 'UPDATE', v_old_json, v_new_json, COALESCE(@current_user_id, USER()));
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_daily_refresh_after_delete` AFTER DELETE ON `att_emp_daily` FOR EACH ROW BEGIN
    IF IFNULL(@skip_auto_refresh, 0) = 0 THEN
        CALL sp_refresh_cycle(OLD.emp_id, OLD.attendance_date);
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_attendance_after_delete` AFTER DELETE ON `att_emp_daily` FOR EACH ROW BEGIN
    INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
    VALUES ('att_emp_daily', OLD.att_id, 'DELETE',
        JSON_OBJECT('emp_id', OLD.emp_id, 'date', OLD.attendance_date, 'status', OLD.attendance_status,
                    'late_count', OLD.late_count, 'overtime_minutes', OLD.overtime_minutes),
        NULL, COALESCE(@current_user_id, USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `att_emp_monthly`
--

DROP TABLE IF EXISTS `att_emp_monthly`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `att_emp_monthly` (
  `att_month_id` int NOT NULL AUTO_INCREMENT,
  `emp_id` int NOT NULL,
  `dep_id` int NOT NULL,
  `cycle_name` varchar(20) NOT NULL,
  `cycle_start_date` date NOT NULL,
  `cycle_end_date` date NOT NULL,
  `calendar_days` int NOT NULL DEFAULT '0',
  `present_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `half_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `late_marks` int NOT NULL DEFAULT '0',
  `absent_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `weekly_off_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `worked_holiday_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `paid_leave_opening` decimal(5,2) NOT NULL DEFAULT '0.00',
  `paid_leave_credit` decimal(5,2) NOT NULL DEFAULT '1.00',
  `paid_leave_used` decimal(5,2) NOT NULL DEFAULT '0.00',
  `paid_leave_closing` decimal(5,2) NOT NULL DEFAULT '0.00',
  `actual_present_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `final_payable_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  `overtime_minutes` int NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `late_deduction_days` decimal(5,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`att_month_id`),
  UNIQUE KEY `uk_att_monthly_emp_cycle` (`emp_id`,`cycle_start_date`,`cycle_end_date`),
  KEY `idx_att_monthly_cycle` (`cycle_start_date`,`cycle_end_date`),
  KEY `idx_att_monthly_department` (`dep_id`),
  CONSTRAINT `fk_att_monthly_department` FOREIGN KEY (`dep_id`) REFERENCES `mst_departments` (`dep_id`),
  CONSTRAINT `fk_att_monthly_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `chk_att_monthly_attendance_values` CHECK (((`present_days` >= 0) and (`half_days` >= 0) and (`late_marks` >= 0) and (`absent_days` >= 0) and (`weekly_off_days` >= 0) and (`worked_holiday_days` >= 0) and (`actual_present_days` >= 0) and (`final_payable_days` >= 0) and (`overtime_minutes` >= 0))),
  CONSTRAINT `chk_att_monthly_calendar_days` CHECK ((`calendar_days` >= 0)),
  CONSTRAINT `chk_att_monthly_cycle` CHECK (((`cycle_end_date` >= `cycle_start_date`) and (dayofmonth(`cycle_start_date`) = 21) and (dayofmonth(`cycle_end_date`) = 20))),
  CONSTRAINT `chk_att_monthly_leave_values` CHECK (((`paid_leave_opening` >= 0) and (`paid_leave_credit` >= 0) and (`paid_leave_used` >= 0) and (`paid_leave_used` <= 2) and (`paid_leave_closing` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=493 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `att_upload_batches`
--

DROP TABLE IF EXISTS `att_upload_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `att_upload_batches` (
  `batch_id` int NOT NULL AUTO_INCREMENT,
  `file_name` varchar(200) NOT NULL,
  `file_hash` char(64) NOT NULL,
  `uploaded_by` int NOT NULL,
  `total_rows` int NOT NULL DEFAULT '0',
  `valid_rows` int NOT NULL DEFAULT '0',
  `invalid_rows` int NOT NULL DEFAULT '0',
  `status` enum('UPLOADED','IMPORTED','PARTIAL','FAILED') NOT NULL DEFAULT 'UPLOADED',
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`batch_id`),
  UNIQUE KEY `uk_batch_hash` (`file_hash`),
  KEY `fk_batch_user` (`uploaded_by`),
  CONSTRAINT `fk_batch_user` FOREIGN KEY (`uploaded_by`) REFERENCES `sec_system_users` (`user_id`),
  CONSTRAINT `chk_batch_counts` CHECK (((`total_rows` >= 0) and (`valid_rows` >= 0) and (`invalid_rows` >= 0)))
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `att_upload_errors`
--

DROP TABLE IF EXISTS `att_upload_errors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `att_upload_errors` (
  `error_id` int NOT NULL AUTO_INCREMENT,
  `upload_id` int DEFAULT NULL,
  `file_name` varchar(255) DEFAULT NULL,
  `rownumber` int DEFAULT NULL,
  `emp_code` varchar(50) DEFAULT NULL,
  `att_date` varchar(50) DEFAULT NULL,
  `error_message` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`error_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mst_departments`
--

DROP TABLE IF EXISTS `mst_departments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mst_departments` (
  `dep_id` int NOT NULL AUTO_INCREMENT,
  `dept_name` varchar(100) NOT NULL,
  `team_leader_emp_id` int DEFAULT NULL,
  `reporting_person_emp_id` int DEFAULT NULL,
  `is_active` enum('Y','N') NOT NULL DEFAULT 'Y',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`dep_id`),
  UNIQUE KEY `uk_departments_name` (`dept_name`),
  KEY `fk_dept_team_leader` (`team_leader_emp_id`),
  KEY `fk_dept_reporting` (`reporting_person_emp_id`),
  CONSTRAINT `fk_dept_reporting` FOREIGN KEY (`reporting_person_emp_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `fk_dept_team_leader` FOREIGN KEY (`team_leader_emp_id`) REFERENCES `mst_employees` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mst_designations`
--

DROP TABLE IF EXISTS `mst_designations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mst_designations` (
  `designation_id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(100) NOT NULL,
  `is_active` enum('Y','N') NOT NULL DEFAULT 'Y',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`designation_id`),
  UNIQUE KEY `uk_designations_title` (`title`)
) ENGINE=InnoDB AUTO_INCREMENT=10050 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mst_employee_history`
--

DROP TABLE IF EXISTS `mst_employee_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mst_employee_history` (
  `history_id` bigint NOT NULL AUTO_INCREMENT,
  `emp_id` int NOT NULL,
  `change_type` enum('TRANSFER','DESIGNATION','MANAGER','STATUS') NOT NULL,
  `old_dep_id` int DEFAULT NULL,
  `new_dep_id` int DEFAULT NULL,
  `old_designation_id` int DEFAULT NULL,
  `new_designation_id` int DEFAULT NULL,
  `old_manager_id` int DEFAULT NULL,
  `new_manager_id` int DEFAULT NULL,
  `old_status` varchar(20) DEFAULT NULL,
  `new_status` varchar(20) DEFAULT NULL,
  `effective_date` date NOT NULL,
  `changed_by` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`history_id`),
  KEY `fk_hist_old_dep` (`old_dep_id`),
  KEY `fk_hist_new_dep` (`new_dep_id`),
  KEY `fk_hist_old_desig` (`old_designation_id`),
  KEY `fk_hist_new_desig` (`new_designation_id`),
  KEY `fk_hist_old_mgr` (`old_manager_id`),
  KEY `fk_hist_new_mgr` (`new_manager_id`),
  KEY `idx_hist_emp_date` (`emp_id`,`effective_date`),
  CONSTRAINT `fk_hist_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `fk_hist_new_dep` FOREIGN KEY (`new_dep_id`) REFERENCES `mst_departments` (`dep_id`),
  CONSTRAINT `fk_hist_new_desig` FOREIGN KEY (`new_designation_id`) REFERENCES `mst_designations` (`designation_id`),
  CONSTRAINT `fk_hist_new_mgr` FOREIGN KEY (`new_manager_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `fk_hist_old_dep` FOREIGN KEY (`old_dep_id`) REFERENCES `mst_departments` (`dep_id`),
  CONSTRAINT `fk_hist_old_desig` FOREIGN KEY (`old_designation_id`) REFERENCES `mst_designations` (`designation_id`),
  CONSTRAINT `fk_hist_old_mgr` FOREIGN KEY (`old_manager_id`) REFERENCES `mst_employees` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `mst_employees`
--

DROP TABLE IF EXISTS `mst_employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `mst_employees` (
  `emp_id` int NOT NULL AUTO_INCREMENT,
  `emp_code` varchar(30) NOT NULL,
  `aadhar_id` varchar(12) NOT NULL,
  `full_name` varchar(150) NOT NULL,
  `birth_date` date DEFAULT NULL,
  `gender` enum('MALE','FEMALE','OTHER') DEFAULT NULL,
  `contact_primary` varchar(15) NOT NULL,
  `contact_secondary` varchar(15) DEFAULT NULL,
  `email_id` varchar(150) NOT NULL,
  `address` varchar(500) DEFAULT NULL,
  `dep_id` int NOT NULL,
  `designation_id` int DEFAULT NULL,
  `reporting_manager_id` int DEFAULT NULL,
  `employment_type` enum('FULL_TIME','PART_TIME','CONTRACT','INTERN') NOT NULL DEFAULT 'FULL_TIME',
  `work_location` varchar(100) DEFAULT NULL,
  `emp_status` enum('PROBATION','REGULAR','RESIGNED','TERMINATED','ABSCOND') NOT NULL DEFAULT 'PROBATION',
  `first_working_day` date NOT NULL,
  `resignation_date` date DEFAULT NULL,
  `last_working_day` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `base_gross_salary` decimal(12,2) NOT NULL DEFAULT '0.00',
  `basic_salary` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uk_employees_code` (`emp_code`),
  UNIQUE KEY `uk_employees_aadhar` (`aadhar_id`),
  UNIQUE KEY `uk_employees_email` (`email_id`),
  KEY `fk_employees_designation` (`designation_id`),
  KEY `fk_employees_manager` (`reporting_manager_id`),
  KEY `idx_employees_dep_status` (`dep_id`,`emp_status`),
  CONSTRAINT `fk_employees_dept` FOREIGN KEY (`dep_id`) REFERENCES `mst_departments` (`dep_id`),
  CONSTRAINT `fk_employees_designation` FOREIGN KEY (`designation_id`) REFERENCES `mst_designations` (`designation_id`),
  CONSTRAINT `fk_employees_manager` FOREIGN KEY (`reporting_manager_id`) REFERENCES `mst_employees` (`emp_id`),
  CONSTRAINT `chk_employees_aadhar` CHECK (regexp_like(`aadhar_id`,_utf8mb4'^[0-9]{12}$')),
  CONSTRAINT `chk_employees_dates` CHECK (((`last_working_day` is null) or (`last_working_day` >= `first_working_day`)))
) ENGINE=InnoDB AUTO_INCREMENT=47 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_employees_after_insert` AFTER INSERT ON `mst_employees` FOR EACH ROW BEGIN
    INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
    VALUES ('employees', NEW.emp_id, 'INSERT', NULL,
        JSON_OBJECT('emp_code', NEW.emp_code, 'full_name', NEW.full_name,
                    'aadhar_id', CONCAT('********', RIGHT(NEW.aadhar_id, 4)),
                    'dep_id', NEW.dep_id, 'designation_id', NEW.designation_id,
                    'reporting_manager_id', NEW.reporting_manager_id, 'emp_status', NEW.emp_status,
                    'base_gross_salary', NEW.base_gross_salary, 'basic_salary', NEW.basic_salary),
        COALESCE(@current_user_id, USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_employees_after_update` AFTER UPDATE ON `mst_employees` FOR EACH ROW BEGIN
    IF NOT (    OLD.emp_code             <=> NEW.emp_code
            AND OLD.full_name            <=> NEW.full_name
            AND OLD.dep_id               <=> NEW.dep_id
            AND OLD.designation_id       <=> NEW.designation_id
            AND OLD.reporting_manager_id <=> NEW.reporting_manager_id
            AND OLD.emp_status           <=> NEW.emp_status
            AND OLD.base_gross_salary    <=> NEW.base_gross_salary
            AND OLD.basic_salary         <=> NEW.basic_salary
            AND OLD.last_working_day     <=> NEW.last_working_day) THEN
        INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
        VALUES ('employees', NEW.emp_id, 'UPDATE',
            JSON_OBJECT('emp_code', OLD.emp_code, 'full_name', OLD.full_name, 'dep_id', OLD.dep_id,
                        'designation_id', OLD.designation_id, 'reporting_manager_id', OLD.reporting_manager_id,
                        'emp_status', OLD.emp_status, 'base_gross_salary', OLD.base_gross_salary,
                        'basic_salary', OLD.basic_salary, 'last_working_day', OLD.last_working_day),
            JSON_OBJECT('emp_code', NEW.emp_code, 'full_name', NEW.full_name, 'dep_id', NEW.dep_id,
                        'designation_id', NEW.designation_id, 'reporting_manager_id', NEW.reporting_manager_id,
                        'emp_status', NEW.emp_status, 'base_gross_salary', NEW.base_gross_salary,
                        'basic_salary', NEW.basic_salary, 'last_working_day', NEW.last_working_day),
            COALESCE(@current_user_id, USER()));
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_employees_after_delete` AFTER DELETE ON `mst_employees` FOR EACH ROW BEGIN
    INSERT INTO sec_audit_log (table_name, record_id, action_type, old_value, new_value, created_by)
    VALUES ('employees', OLD.emp_id, 'DELETE',
        JSON_OBJECT('emp_code', OLD.emp_code, 'full_name', OLD.full_name, 'emp_status', OLD.emp_status),
        NULL, COALESCE(@current_user_id, USER()));
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `pay_payroll_runs`
--

DROP TABLE IF EXISTS `pay_payroll_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pay_payroll_runs` (
  `run_id` int NOT NULL AUTO_INCREMENT,
  `payroll_month` date NOT NULL,
  `status` enum('CALCULATED','FINALIZED') NOT NULL DEFAULT 'CALCULATED',
  `calculated_by` int DEFAULT NULL,
  `approved_by` int DEFAULT NULL,
  `approved_at` timestamp NULL DEFAULT NULL,
  `total_employees` int NOT NULL DEFAULT '0',
  `total_earnings` decimal(14,2) NOT NULL DEFAULT '0.00',
  `total_net` decimal(14,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`run_id`),
  UNIQUE KEY `uk_run_month` (`payroll_month`),
  KEY `fk_run_calculator` (`calculated_by`),
  KEY `fk_run_approver` (`approved_by`),
  CONSTRAINT `fk_run_approver` FOREIGN KEY (`approved_by`) REFERENCES `sec_system_users` (`user_id`),
  CONSTRAINT `fk_run_calculator` FOREIGN KEY (`calculated_by`) REFERENCES `sec_system_users` (`user_id`),
  CONSTRAINT `chk_run_approver` CHECK (((`approved_by` is null) or (`approved_by` <> `calculated_by`))),
  CONSTRAINT `chk_run_final` CHECK (((`status` = _utf8mb4'CALCULATED') or (`approved_by` is not null))),
  CONSTRAINT `chk_run_month` CHECK ((dayofmonth(`payroll_month`) = 1))
) ENGINE=InnoDB AUTO_INCREMENT=494 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `pay_salary_revisions`
--

DROP TABLE IF EXISTS `pay_salary_revisions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pay_salary_revisions` (
  `revision_id` int NOT NULL AUTO_INCREMENT,
  `emp_id` int NOT NULL,
  `old_salary` decimal(12,2) NOT NULL,
  `new_salary` decimal(12,2) NOT NULL,
  `old_designation` varchar(100) DEFAULT NULL,
  `new_designation` varchar(100) DEFAULT NULL,
  `effective_date` date NOT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  `created_by` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`revision_id`),
  KEY `idx_rev_emp_date` (`emp_id`,`effective_date`),
  CONSTRAINT `fk_rev_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sec_audit_log`
--

DROP TABLE IF EXISTS `sec_audit_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sec_audit_log` (
  `audit_id` bigint NOT NULL AUTO_INCREMENT,
  `table_name` varchar(100) NOT NULL,
  `record_id` varchar(100) DEFAULT NULL,
  `action_type` enum('INSERT','UPDATE','DELETE','UPLOAD','DOWNLOAD','LOGIN','LOGIN_FAILED','LOGOUT') NOT NULL,
  `old_value` json DEFAULT NULL,
  `new_value` json DEFAULT NULL,
  `created_by` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`audit_id`),
  KEY `idx_audit_table_record` (`table_name`,`record_id`),
  KEY `idx_audit_created_at` (`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=3055 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sec_system_settings`
--

DROP TABLE IF EXISTS `sec_system_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sec_system_settings` (
  `setting_code` varchar(50) NOT NULL,
  `setting_value` varchar(50) NOT NULL,
  `description` varchar(300) DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`setting_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sec_system_users`
--

DROP TABLE IF EXISTS `sec_system_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sec_system_users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `emp_id` int DEFAULT NULL,
  `username` varchar(50) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` varchar(50) DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `is_active` enum('Y','N') NOT NULL DEFAULT 'Y',
  `last_login_at` timestamp NULL DEFAULT NULL,
  `failed_attempts` int NOT NULL DEFAULT '0',
  `locked_until` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_users_username` (`username`),
  KEY `fk_users_employee` (`emp_id`),
  CONSTRAINT `fk_users_employee` FOREIGN KEY (`emp_id`) REFERENCES `mst_employees` (`emp_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Temporary view structure for view `vw_audit_summary`
--

DROP TABLE IF EXISTS `vw_audit_summary`;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_audit_summary` AS
    SELECT DISTINCT
        `sec_audit_log`.`table_name` AS `table_name`,
        `sec_audit_log`.`action_type` AS `action_type`,
        `sec_audit_log`.`created_by` AS `created_by`,
        `sec_audit_log`.`created_at` AS `created_at`
    FROM
        `sec_audit_log`
    ORDER BY `sec_audit_log`.`created_at` DESC;
    
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_kpi_attendance_monthly`
--

DROP TABLE IF EXISTS `vw_kpi_attendance_monthly`;
/*!50001 DROP VIEW IF EXISTS `vw_kpi_attendance_monthly`*/;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_kpi_attendance_monthly` AS
    SELECT 
        `a`.`emp_id` AS `emp_id`,
        `e`.`emp_code` AS `emp_code`,
        `e`.`full_name` AS `full_name`,
        `e`.`dep_id` AS `dep_id`,
        `d`.`dept_name` AS `department_name`,
        COALESCE(`des`.`title`, 'Not Assigned') AS `designation_title`,
        `e`.`work_location` AS `work_location`,
        DATE_FORMAT(`a`.`attendance_date`, '%Y-%m-01') AS `attendance_month`,
        DAYOFMONTH(LAST_DAY(MIN(`a`.`attendance_date`))) AS `calendar_month_days`,
        COUNT(0) AS `total_logged_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` <> 'WO') THEN 1
        END)) AS `scheduled_working_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` = 'P') THEN 1
        END)) AS `present_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` = 'HD') THEN 1
        END)) AS `half_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` = 'AB') THEN 1
        END)) AS `absent_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` = 'PL') THEN 1
        END)) AS `paid_leave_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` = 'LT') THEN 1
        END)) AS `late_status_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` IN ('WH' , 'HW')) THEN 1
        END)) AS `holiday_work_days`,
        COUNT((CASE
            WHEN (`a`.`attendance_status` = 'WO') THEN 1
        END)) AS `weekly_offs`,
        SUM(`a`.`attendance_point`) AS `total_attendance_points`,
        ROUND(((SUM(`a`.`attendance_point`) / NULLIF(COUNT((CASE
                            WHEN (`a`.`attendance_status` <> 'WO') THEN 1
                        END)),
                        0)) * 100),
                2) AS `attendance_rate_pct`,
        SUM(`a`.`late_count`) AS `total_late_occurrences`,
        SUM(`a`.`overtime_minutes`) AS `total_overtime_minutes`,
        ROUND((SUM(`a`.`overtime_minutes`) / 60.0), 2) AS `total_overtime_hours`
    FROM
        (((`att_emp_daily` `a`
        JOIN `mst_employees` `e` ON ((`a`.`emp_id` = `e`.`emp_id`)))
        LEFT JOIN `mst_departments` `d` ON ((`e`.`dep_id` = `d`.`dep_id`)))
        LEFT JOIN `mst_designations` `des` ON ((`e`.`designation_id` = `des`.`designation_id`)))
    GROUP BY `a`.`emp_id` , `e`.`emp_code` , `e`.`full_name` , `e`.`dep_id` , `d`.`dept_name` , `des`.`title` , `e`.`work_location` , DATE_FORMAT(`a`.`attendance_date`, '%Y-%m-01') ;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_kpi_payroll_dept_monthly`
--

DROP TABLE IF EXISTS `vw_kpi_payroll_dept_monthly`;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_kpi_payroll_dept_monthly` AS
    SELECT 
        `acc`.`salary_month` AS `salary_month`,
        DATE_FORMAT(`acc`.`salary_month`, '%b %Y') AS `month_label`,
        `e`.`dep_id` AS `dep_id`,
        `d`.`dept_name` AS `department_name`,
        COUNT(DISTINCT `acc`.`emp_id`) AS `total_employees_paid`,
        SUM(`acc`.`working_days`) AS `total_working_days`,
        SUM(`acc`.`payable_days`) AS `total_payable_days`,
        SUM(`acc`.`lop_days`) AS `total_lop_days`,
        SUM(`acc`.`gross_salary`) AS `total_base_gross`,
        SUM(`acc`.`earned_gross`) AS `total_earned_gross`,
        SUM(`acc`.`overtime_amount`) AS `total_overtime_amount`,
        SUM(`acc`.`incentive_amount`) AS `total_incentive_amount`,
        SUM(`acc`.`bonus_amount`) AS `total_bonus_amount`,
        SUM((`acc`.`incentive_amount` + `acc`.`bonus_amount`)) AS `total_variable_rewards`,
        SUM(((`acc`.`pf_amount` + `acc`.`pt_amount`) + `acc`.`tds_amount`)) AS `total_statutory_deductions`,
        SUM(`acc`.`penalty_amount`) AS `total_penalty_amount`,
        SUM(((`acc`.`advance_deduction` + `acc`.`insurance_deduction`) + `acc`.`other_deduction`)) AS `total_other_deductions`,
        SUM(`acc`.`total_earnings`) AS `dept_total_earnings`,
        SUM(`acc`.`total_deductions`) AS `dept_total_deductions`,
        SUM(`acc`.`net_salary`) AS `dept_total_net_salary`,
        ROUND((SUM(`acc`.`net_salary`) / NULLIF(COUNT(DISTINCT `acc`.`emp_id`), 0)),
                2) AS `avg_net_salary_per_emp`,
        ROUND((SUM((`acc`.`incentive_amount` + `acc`.`bonus_amount`)) / NULLIF(SUM(`acc`.`penalty_amount`), 0)),
                2) AS `dept_incentive_to_penalty_ratio`
    FROM
        ((`acc_emp_accounts` `acc`
        JOIN `mst_employees` `e` ON ((`acc`.`emp_id` = `e`.`emp_id`)))
        LEFT JOIN `mst_departments` `d` ON ((`e`.`dep_id` = `d`.`dep_id`)))
    GROUP BY `acc`.`salary_month` , DATE_FORMAT(`acc`.`salary_month`, '%b %Y') , `e`.`dep_id` , `d`.`dept_name`
    ORDER BY `acc`.`salary_month` DESC , `dept_total_net_salary` DESC;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_kpi_payroll_monthly`
--

DROP TABLE IF EXISTS `vw_kpi_payroll_monthly`;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_kpi_payroll_monthly` AS
    SELECT 
        `acc`.`salary_id` AS `salary_id`,
        `acc`.`emp_id` AS `emp_id`,
        `e`.`emp_code` AS `emp_code`,
        `e`.`full_name` AS `full_name`,
        `e`.`dep_id` AS `dep_id`,
        `d`.`dept_name` AS `department_name`,
        COALESCE(`des`.`title`, 'Not Assigned') AS `designation_title`,
        `e`.`employment_type` AS `employment_type`,
        `acc`.`salary_month` AS `salary_month`,
        `acc`.`status` AS `payroll_status`,
        `acc`.`working_days` AS `working_days`,
        `acc`.`payable_days` AS `payable_days`,
        `acc`.`lop_days` AS `lop_days`,
        `acc`.`gross_salary` AS `monthly_base_gross`,
        `acc`.`earned_gross` AS `earned_gross`,
        `acc`.`overtime_amount` AS `overtime_amount`,
        `acc`.`incentive_amount` AS `incentive_amount`,
        `acc`.`bonus_amount` AS `bonus_amount`,
        `acc`.`adjustment_amount` AS `adjustment_amount`,
        (`acc`.`incentive_amount` + `acc`.`bonus_amount`) AS `total_variable_rewards`,
        `acc`.`pf_amount` AS `pf_amount`,
        `acc`.`pt_amount` AS `pt_amount`,
        `acc`.`tds_amount` AS `tds_amount`,
        `acc`.`penalty_amount` AS `penalty_amount`,
        `acc`.`advance_deduction` AS `advance_deduction`,
        `acc`.`insurance_deduction` AS `insurance_deduction`,
        `acc`.`other_deduction` AS `other_deduction`,
        `acc`.`total_earnings` AS `total_earnings`,
        `acc`.`total_deductions` AS `total_deductions`,
        `acc`.`net_salary` AS `net_salary`,
        ROUND(((`acc`.`incentive_amount` + `acc`.`bonus_amount`) / NULLIF(`acc`.`penalty_amount`, 0)),
                2) AS `incentive_to_penalty_ratio`
    FROM
        (((`acc_emp_accounts` `acc`
        JOIN `mst_employees` `e` ON ((`acc`.`emp_id` = `e`.`emp_id`)))
        LEFT JOIN `mst_departments` `d` ON ((`e`.`dep_id` = `d`.`dep_id`)))
        LEFT JOIN `mst_designations` `des` ON ((`e`.`designation_id` = `des`.`designation_id`)));
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_kpi_workforce`
--

DROP TABLE IF EXISTS `vw_kpi_workforce`;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_kpi_workforce` AS
    SELECT 
        `e`.`emp_id` AS `emp_id`,
        `e`.`emp_code` AS `emp_code`,
        `e`.`full_name` AS `full_name`,
        `e`.`gender` AS `gender`,
        `e`.`dep_id` AS `dep_id`,
        `d`.`dept_name` AS `department_name`,
        `e`.`designation_id` AS `designation_id`,
        COALESCE(`des`.`title`, 'Not Assigned') AS `designation_title`,
        `e`.`employment_type` AS `employment_type`,
        `e`.`work_location` AS `work_location`,
        `e`.`emp_status` AS `emp_status`,
        (CASE
            WHEN (`e`.`emp_status` IN ('PROBATION' , 'REGULAR')) THEN 'Active'
            ELSE 'Exited'
        END) AS `workforce_group`,
        `e`.`first_working_day` AS `first_working_day`,
        DATE_FORMAT(`e`.`first_working_day`, '%Y-%m-01') AS `join_month`,
        `e`.`resignation_date` AS `resignation_date`,
        `e`.`last_working_day` AS `last_working_day`,
        DATE_FORMAT(`e`.`last_working_day`, '%Y-%m-01') AS `exit_month`,
        ((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) AS `tenure_days`,
        ROUND((((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) / 30.0),
                1) AS `tenure_months`,
        (CASE
            WHEN (((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) < 30) THEN 'Under 1 Month'
            WHEN (((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) <= 90) THEN '1 - 3 Months'
            WHEN (((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) <= 180) THEN '3 - 6 Months'
            ELSE '6+ Months'
        END) AS `tenure_bucket`,
        (CASE
            WHEN (((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) < 30) THEN 1
            WHEN (((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) <= 90) THEN 2
            WHEN (((TO_DAYS(COALESCE(`e`.`last_working_day`, CURDATE())) - TO_DAYS(`e`.`first_working_day`)) + 1) <= 180) THEN 3
            ELSE 4
        END) AS `tenure_bucket_sort`,
        `e`.`base_gross_salary` AS `base_gross_salary`,
        `e`.`basic_salary` AS `basic_salary`
    FROM
        ((`mst_employees` `e`
        LEFT JOIN `mst_departments` `d` ON ((`e`.`dep_id` = `d`.`dep_id`)))
        LEFT JOIN `mst_designations` `des` ON ((`e`.`designation_id` = `des`.`designation_id`)));
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_monthly_sheet`
--

DROP TABLE IF EXISTS `vw_monthly_sheet`;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_monthly_sheet` AS
    SELECT 
        `m`.`cycle_name` AS `cycle_name`,
        `m`.`cycle_start_date` AS `cycle_start_date`,
        `m`.`cycle_end_date` AS `cycle_end_date`,
        `e`.`emp_id` AS `emp_id`,
        `e`.`emp_code` AS `emp_code`,
        `e`.`full_name` AS `full_name`,
        `d`.`dept_name` AS `dept_name`,
        `m`.`calendar_days` AS `calendar_days`,
        `m`.`present_days` AS `present_days`,
        `m`.`half_days` AS `half_days`,
        `m`.`late_marks` AS `late_marks`,
        `m`.`late_deduction_days` AS `late_deduction_days`,
        `m`.`absent_days` AS `absent_days`,
        `m`.`weekly_off_days` AS `weekly_off_days`,
        `m`.`worked_holiday_days` AS `worked_holiday_days`,
        `m`.`paid_leave_opening` AS `paid_leave_opening`,
        `m`.`paid_leave_credit` AS `paid_leave_credit`,
        `m`.`paid_leave_used` AS `paid_leave_used`,
        `m`.`paid_leave_closing` AS `paid_leave_closing`,
        `m`.`actual_present_days` AS `actual_present_days`,
        `m`.`final_payable_days` AS `final_payable_days`,
        `m`.`overtime_minutes` AS `overtime_minutes`,
        `a`.`gross_salary` AS `gross_salary`,
        `a`.`basic_salary` AS `basic_salary`,
        `a`.`earned_gross` AS `earned_gross`,
        `a`.`overtime_amount` AS `overtime_amount`,
        `a`.`incentive_amount` AS `incentive_amount`,
        `a`.`bonus_amount` AS `bonus_amount`,
        `a`.`adjustment_amount` AS `adjustment_amount`,
        `a`.`total_earnings` AS `total_earnings`,
        `a`.`pf_amount` AS `pf_amount`,
        `a`.`pt_amount` AS `pt_amount`,
        `a`.`tds_amount` AS `tds_amount`,
        `a`.`penalty_amount` AS `penalty_amount`,
        `a`.`advance_deduction` AS `advance_deduction`,
        `a`.`insurance_deduction` AS `insurance_deduction`,
        `a`.`other_deduction` AS `other_deduction`,
        `a`.`total_deductions` AS `total_deductions`,
        `a`.`net_salary` AS `net_salary`,
        `a`.`status` AS `payroll_status`
    FROM
        (((`att_emp_monthly` `m`
        JOIN `mst_employees` `e` ON ((`e`.`emp_id` = `m`.`emp_id`)))
        JOIN `mst_departments` `d` ON ((`d`.`dep_id` = `m`.`dep_id`)))
        LEFT JOIN `acc_emp_accounts` `a` ON ((`a`.`att_month_id` = `m`.`att_month_id`)));
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_payroll_summary`
--

DROP TABLE IF EXISTS `vw_payroll_summary`;
CREATE 
    ALGORITHM = UNDEFINED 
    DEFINER = `root`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_payroll_summary` AS
    SELECT 
        `a`.`salary_month` AS `payroll_month`,
        `m`.`cycle_name` AS `cycle_name`,
        `d`.`dept_name` AS `dept_name`,
        COUNT(0) AS `employees`,
        SUM(`a`.`total_earnings`) AS `total_earnings`,
        SUM(`a`.`tds_amount`) AS `total_tds`,
        SUM(`a`.`total_deductions`) AS `total_deductions`,
        SUM(`a`.`net_salary`) AS `total_net`,
        COALESCE(SUM((CASE
                    WHEN (`a`.`status` = 'FINALIZED') THEN `a`.`net_salary`
                END)),
                0) AS `approved_net_salary`
    FROM
        ((`acc_emp_accounts` `a`
        JOIN `att_emp_monthly` `m` ON ((`m`.`att_month_id` = `a`.`att_month_id`)))
        JOIN `mst_departments` `d` ON ((`d`.`dep_id` = `m`.`dep_id`)))
    GROUP BY `a`.`salary_month` , `m`.`cycle_name` , `d`.`dept_name`;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'hr_payroll_project'
--
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
/*!50106 DROP EVENT IF EXISTS `evt_daily_audit_log_cleanup` */;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8mb4 */ ;;
/*!50003 SET character_set_results = utf8mb4 */ ;;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `evt_daily_audit_log_cleanup` ON SCHEDULE EVERY 1 DAY STARTS '2026-12-05 11:30:00' ON COMPLETION NOT PRESERVE ENABLE DO CALL sp_purge_old_audit_logs() */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;

--
-- Dumping routines for database 'hr_payroll_project'
--
/*!50003 DROP FUNCTION IF EXISTS `fn_status_point` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_status_point`(p_status VARCHAR(5)) RETURNS decimal(5,2)
    NO SQL
    DETERMINISTIC
BEGIN
    RETURN CASE WHEN p_status IN ('P', 'LT', 'WH', 'PL', 'HW') THEN 1.00
                WHEN p_status = 'HD' THEN 0.50
                ELSE 0.00 END;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_approve_payroll` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_approve_payroll`(IN p_run_id INT, IN p_user_id INT)
BEGIN
    DECLARE v_status VARCHAR(12);
    DECLARE v_calc   INT;
    DECLARE v_neg    INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT status, calculated_by INTO v_status, v_calc FROM pay_payroll_runs WHERE run_id = p_run_id;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payroll run not found';
    END IF;
    IF v_status = 'FINALIZED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This payroll run is already finalized';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM sec_system_users WHERE user_id = p_user_id AND is_active = 'Y') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User not found or not active';
    END IF;
    IF v_calc = p_user_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'The person who calculated payroll cannot approve it';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM acc_emp_accounts WHERE payroll_run_id = p_run_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This run has no payslips';
    END IF;
    SELECT COUNT(*) INTO v_neg FROM acc_emp_accounts WHERE payroll_run_id = p_run_id AND net_salary < 0;
    IF v_neg > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Some payslips have a negative net salary. Fix them first.';
    END IF;

    START TRANSACTION;

    UPDATE acc_emp_accounts SET status = 'FINALIZED' WHERE payroll_run_id = p_run_id;
    UPDATE pay_payroll_runs
    SET status = 'FINALIZED', approved_by = p_user_id, approved_at = NOW()
    WHERE run_id = p_run_id;

    COMMIT;

    SELECT run_id, payroll_month, status, total_employees, total_earnings, total_net
    FROM pay_payroll_runs WHERE run_id = p_run_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_purge_old_audit_logs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_purge_old_audit_logs`()
BEGIN
    DECLARE rows_deleted INT DEFAULT 1;

    WHILE rows_deleted > 0 DO
        DELETE FROM sec_audit_log
        WHERE created_at < NOW() - INTERVAL 60 DAY
        LIMIT 5000;

        SET rows_deleted = ROW_COUNT();
        
        -- Pause briefly (0.1 seconds) to let normal queries run smoothly
        DO SLEEP(0.1);
    END WHILE;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_refresh_cycle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_refresh_cycle`(IN p_emp_id INT, IN p_date DATE)
BEGIN
    DECLARE v_end DATE;
    DECLARE v_leave_year INT;
    DECLARE v_year_last_end DATE;
    DECLARE v_next DATE;
    DECLARE v_old_close DECIMAL(6,2);
    DECLARE v_new_close DECIMAL(6,2);

    SET v_end = STR_TO_DATE(DATE_FORMAT(p_date, '%Y-%m-20'), '%Y-%m-%d');
    IF DAYOFMONTH(p_date) > 20 THEN
        SET v_end = DATE_ADD(v_end, INTERVAL 1 MONTH);
    END IF;

    SELECT paid_leave_closing INTO v_old_close FROM att_emp_monthly WHERE emp_id = p_emp_id AND cycle_end_date = v_end;
    CALL sp_refresh_cycle_one(p_emp_id, v_end);
    SELECT paid_leave_closing INTO v_new_close FROM att_emp_monthly WHERE emp_id = p_emp_id AND cycle_end_date = v_end;

    IF NOT (v_old_close <=> v_new_close) THEN
        SET v_leave_year = IF(MONTH(v_end) >= 4, YEAR(v_end), YEAR(v_end) - 1);
        SET v_year_last_end = STR_TO_DATE(CONCAT(v_leave_year + 1, '-03-20'), '%Y-%m-%d');
        SELECT MIN(cycle_end_date) INTO v_next FROM att_emp_monthly
        WHERE emp_id = p_emp_id AND cycle_end_date > v_end AND cycle_end_date <= v_year_last_end;
        WHILE v_next IS NOT NULL DO
            CALL sp_refresh_cycle_one(p_emp_id, v_next);
            SELECT MIN(cycle_end_date) INTO v_next FROM att_emp_monthly
            WHERE emp_id = p_emp_id AND cycle_end_date > v_next AND cycle_end_date <= v_year_last_end;
        END WHILE;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_refresh_cycle_one` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_refresh_cycle_one`(IN p_emp_id INT, IN p_cycle_end DATE)
main: BEGIN
    DECLARE v_start DATE;
    DECLARE v_days INT;
    DECLARE v_salary_month DATE;
    DECLARE v_dep INT;
    DECLARE v_join DATE;
    DECLARE v_last DATE;
    DECLARE v_gross DECIMAL(12,2);
    DECLARE v_basic DECIMAL(12,2);
    DECLARE v_lates_per_hd INT DEFAULT 4;
    DECLARE v_pf_rate DECIMAL(5,2) DEFAULT 12.00;
    DECLARE v_pf_basic_only CHAR(1) DEFAULT '1';
    DECLARE v_pf_app CHAR(1) DEFAULT 'Y';
    DECLARE v_rows INT DEFAULT 0;
    DECLARE v_present DECIMAL(6,2) DEFAULT 0;
    DECLARE v_half DECIMAL(6,2) DEFAULT 0;
    DECLARE v_late INT DEFAULT 0;
    DECLARE v_abs DECIMAL(6,2) DEFAULT 0;
    DECLARE v_wo DECIMAL(6,2) DEFAULT 0;
    DECLARE v_pl DECIMAL(6,2) DEFAULT 0;
    DECLARE v_hw DECIMAL(6,2) DEFAULT 0;
    DECLARE v_ot INT DEFAULT 0;
    DECLARE v_leave_year INT;
    DECLARE v_c_end DATE;
    DECLARE v_c_start DATE;
    DECLARE v_prev_used DECIMAL(6,2) DEFAULT 0;
    DECLARE v_open DECIMAL(6,2) DEFAULT 0;
    DECLARE v_credit DECIMAL(6,2) DEFAULT 0;
    DECLARE v_pay_pl DECIMAL(6,2) DEFAULT 0;
    DECLARE v_close DECIMAL(6,2) DEFAULT 0;
    DECLARE v_late_ded DECIMAL(6,2) DEFAULT 0;
    DECLARE v_actual DECIMAL(6,2) DEFAULT 0;
    DECLARE v_final DECIMAL(6,2) DEFAULT 0;
    DECLARE v_month_id INT;
    DECLARE v_run INT;
    DECLARE v_eg DECIMAL(12,2);
    DECLARE v_eb DECIMAL(12,2);
    DECLARE v_pf_pct DECIMAL(5,2);

    SET v_start = DATE_ADD(DATE_SUB(p_cycle_end, INTERVAL 1 MONTH), INTERVAL 1 DAY);     -- the 21st
    SET v_days  = DATEDIFF(p_cycle_end, v_start) + 1;
    SET v_salary_month = DATE_SUB(p_cycle_end, INTERVAL DAYOFMONTH(p_cycle_end) - 1 DAY);

    IF EXISTS (SELECT 1 FROM pay_payroll_runs WHERE payroll_month = v_salary_month AND status = 'FINALIZED') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payroll for this salary cycle is finalized, so its attendance is locked. Type the correction in the next month payslip (adjustment_amount) instead.';
    END IF;

    SELECT dep_id, first_working_day, last_working_day, base_gross_salary, basic_salary
      INTO v_dep, v_join, v_last, v_gross, v_basic
    FROM mst_employees WHERE emp_id = p_emp_id;
    IF v_dep IS NULL THEN
        LEAVE main;
    END IF;

    SELECT CAST(setting_value AS UNSIGNED) INTO v_lates_per_hd FROM sec_system_settings WHERE setting_code = 'LATE_MARKS_PER_HALF_DAY';
    IF v_lates_per_hd IS NULL OR v_lates_per_hd < 1 THEN SET v_lates_per_hd = 4; END IF;
    SELECT CAST(setting_value AS DECIMAL(5,2)) INTO v_pf_rate FROM sec_system_settings WHERE setting_code = 'PF_EMPLOYEE_RATE';
    SELECT setting_value INTO v_pf_basic_only FROM sec_system_settings WHERE setting_code = 'PF_ON_BASIC_ONLY';
    SELECT pf_applicable INTO v_pf_app FROM acc_employee_statutory WHERE emp_id = p_emp_id;

    -- 1. count the daily rows of this cycle
    SELECT COUNT(*),
           COALESCE(SUM(attendance_status IN ('P', 'LT', 'WH')), 0),
           COALESCE(SUM(attendance_status = 'HD'), 0),
           COALESCE(SUM(late_count), 0),
           COALESCE(SUM(attendance_status = 'AB'), 0),
           COALESCE(SUM(attendance_status = 'WO'), 0),
           COALESCE(SUM(attendance_status = 'PL'), 0),
           COALESCE(SUM(attendance_status = 'HW'), 0),
           COALESCE(SUM(overtime_minutes), 0)
      INTO v_rows, v_present, v_half, v_late, v_abs, v_wo, v_pl, v_hw, v_ot
    FROM att_emp_daily
    WHERE emp_id = p_emp_id AND attendance_date BETWEEN v_start AND p_cycle_end;

    -- no daily rows left in this cycle: remove its (not finalized) monthly row and payslip
    IF v_rows = 0 THEN
        DELETE a FROM acc_emp_accounts a
        JOIN att_emp_monthly m ON m.att_month_id = a.att_month_id
        WHERE m.emp_id = p_emp_id AND m.cycle_end_date = p_cycle_end AND a.status = 'CALCULATED';
        DELETE FROM att_emp_monthly WHERE emp_id = p_emp_id AND cycle_end_date = p_cycle_end;
        LEAVE main;
    END IF;

    -- 2. paid leave ledger. Opening = what is left from the earlier cycles of this leave year (1 April start)
    SET v_leave_year = IF(MONTH(p_cycle_end) >= 4, YEAR(p_cycle_end), YEAR(p_cycle_end) - 1);
    SET v_c_end = STR_TO_DATE(CONCAT(v_leave_year, '-04-20'), '%Y-%m-%d');               -- first cycle of the leave year
    SET v_open = 0;
    WHILE v_c_end < p_cycle_end DO
        SET v_c_start = DATE_ADD(DATE_SUB(v_c_end, INTERVAL 1 MONTH), INTERVAL 1 DAY);
        IF v_join <= v_c_end AND (v_last IS NULL OR v_last >= v_c_start) THEN
            SELECT COUNT(*) INTO v_prev_used FROM att_emp_daily
            WHERE emp_id = p_emp_id AND attendance_status = 'PL' AND attendance_date BETWEEN v_c_start AND v_c_end;
            SET v_open = GREATEST(v_open + 1 - v_prev_used, 0);
        END IF;
        SET v_c_end = DATE_ADD(v_c_end, INTERVAL 1 MONTH);
    END WHILE;

    SET v_credit   = IF(v_join <= p_cycle_end AND (v_last IS NULL OR v_last >= v_start), 1, 0);
    SET v_pay_pl   = LEAST(v_pl, v_open + v_credit);                 -- PL days covered by the balance
    SET v_close    = GREATEST(v_open + v_credit - v_pl, 0);
    SET v_late_ded = 0.5 * FLOOR(v_late / v_lates_per_hd);
    SET v_actual   = v_present + 0.5 * v_half + v_hw;
    SET v_final    = GREATEST(v_present + 0.5 * v_half + v_wo + v_pay_pl + 2 * v_hw - v_late_ded, 0);

    -- 3. the monthly sheet row (the department is kept from the first time the row was created)
    INSERT INTO att_emp_monthly
        (emp_id, dep_id, cycle_name, cycle_start_date, cycle_end_date, calendar_days, present_days, half_days,
         late_marks, late_deduction_days, absent_days, weekly_off_days, worked_holiday_days,
         paid_leave_opening, paid_leave_credit, paid_leave_used, paid_leave_closing,
         actual_present_days, final_payable_days, overtime_minutes)
    VALUES
        (p_emp_id, v_dep, DATE_FORMAT(p_cycle_end, '%M %Y'), v_start, p_cycle_end, v_days, v_present, v_half,
         v_late, v_late_ded, v_abs, v_wo, v_hw, v_open, v_credit, v_pl, v_close, v_actual, v_final, v_ot)
    ON DUPLICATE KEY UPDATE
        cycle_name = VALUES(cycle_name), cycle_start_date = VALUES(cycle_start_date),
        calendar_days = VALUES(calendar_days), present_days = VALUES(present_days), half_days = VALUES(half_days),
        late_marks = VALUES(late_marks), late_deduction_days = VALUES(late_deduction_days),
        absent_days = VALUES(absent_days), weekly_off_days = VALUES(weekly_off_days),
        worked_holiday_days = VALUES(worked_holiday_days), paid_leave_opening = VALUES(paid_leave_opening),
        paid_leave_credit = VALUES(paid_leave_credit), paid_leave_used = VALUES(paid_leave_used),
        paid_leave_closing = VALUES(paid_leave_closing), actual_present_days = VALUES(actual_present_days),
        final_payable_days = VALUES(final_payable_days), overtime_minutes = VALUES(overtime_minutes);
    SELECT att_month_id INTO v_month_id FROM att_emp_monthly WHERE emp_id = p_emp_id AND cycle_end_date = p_cycle_end;

    -- 4. the payroll run of this month (created automatically the first time)
    INSERT INTO pay_payroll_runs (payroll_month, status, calculated_by)
    VALUES (v_salary_month, 'CALCULATED', NULL)
    ON DUPLICATE KEY UPDATE payroll_month = payroll_month;
    SELECT run_id INTO v_run FROM pay_payroll_runs WHERE payroll_month = v_salary_month;

    -- 5. the payslip row. Totals and net_salary are calculated by the trigger on acc_emp_accounts.
    SET v_eg     = ROUND(v_gross * v_final / v_days, 2);
    SET v_eb     = ROUND(v_basic * v_final / v_days, 2);
    SET v_pf_pct = IF(v_pf_app = 'Y', v_pf_rate, 0);

    INSERT INTO acc_emp_accounts
        (payroll_run_id, att_month_id, emp_id, salary_month, gross_salary, basic_salary, working_days,
         payable_days, lop_days, earned_gross, earned_basic, pf_percent, pf_amount, status)
    VALUES
        (v_run, v_month_id, p_emp_id, v_salary_month, v_gross, v_basic, v_days,
         v_final, GREATEST(v_days - v_final, 0), v_eg, v_eb, v_pf_pct,
         ROUND(IF(v_pf_basic_only = '1', v_eb, v_eg) * v_pf_pct / 100, 2), 'CALCULATED')
    ON DUPLICATE KEY UPDATE
        payroll_run_id = VALUES(payroll_run_id), att_month_id = VALUES(att_month_id),
        gross_salary = VALUES(gross_salary), basic_salary = VALUES(basic_salary),
        working_days = VALUES(working_days), payable_days = VALUES(payable_days), lop_days = VALUES(lop_days),
        earned_gross = VALUES(earned_gross), earned_basic = VALUES(earned_basic),
        pf_percent = VALUES(pf_percent), pf_amount = VALUES(pf_amount);

    UPDATE pay_payroll_runs
    SET total_employees = (SELECT COUNT(*) FROM acc_emp_accounts WHERE payroll_run_id = v_run),
        total_earnings  = (SELECT IFNULL(SUM(total_earnings), 0) FROM acc_emp_accounts WHERE payroll_run_id = v_run),
        total_net       = (SELECT IFNULL(SUM(net_salary), 0)     FROM acc_emp_accounts WHERE payroll_run_id = v_run)
    WHERE run_id = v_run AND status = 'CALCULATED';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `vw_audit_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_audit_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_audit_summary` AS select distinct `sec_audit_log`.`table_name` AS `table_name`,`sec_audit_log`.`action_type` AS `action_type`,`sec_audit_log`.`created_by` AS `created_by`,`sec_audit_log`.`created_at` AS `created_at` from `sec_audit_log` order by `sec_audit_log`.`created_at` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_kpi_attendance_monthly`
--

/*!50001 DROP VIEW IF EXISTS `vw_kpi_attendance_monthly`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_kpi_attendance_monthly` AS select `a`.`emp_id` AS `emp_id`,`e`.`emp_code` AS `emp_code`,`e`.`full_name` AS `full_name`,`e`.`dep_id` AS `dep_id`,`d`.`dept_name` AS `department_name`,coalesce(`des`.`title`,'Not Assigned') AS `designation_title`,`e`.`work_location` AS `work_location`,date_format(`a`.`attendance_date`,'%Y-%m-01') AS `attendance_month`,dayofmonth(last_day(min(`a`.`attendance_date`))) AS `calendar_month_days`,count(0) AS `total_logged_days`,count((case when (`a`.`attendance_status` <> 'WO') then 1 end)) AS `scheduled_working_days`,count((case when (`a`.`attendance_status` = 'P') then 1 end)) AS `present_days`,count((case when (`a`.`attendance_status` = 'HD') then 1 end)) AS `half_days`,count((case when (`a`.`attendance_status` = 'AB') then 1 end)) AS `absent_days`,count((case when (`a`.`attendance_status` = 'PL') then 1 end)) AS `paid_leave_days`,count((case when (`a`.`attendance_status` = 'LT') then 1 end)) AS `late_status_days`,count((case when (`a`.`attendance_status` in ('WH','HW')) then 1 end)) AS `holiday_work_days`,count((case when (`a`.`attendance_status` = 'WO') then 1 end)) AS `weekly_offs`,sum(`a`.`attendance_point`) AS `total_attendance_points`,round(((sum(`a`.`attendance_point`) / nullif(count((case when (`a`.`attendance_status` <> 'WO') then 1 end)),0)) * 100),2) AS `attendance_rate_pct`,sum(`a`.`late_count`) AS `total_late_occurrences`,sum(`a`.`overtime_minutes`) AS `total_overtime_minutes`,round((sum(`a`.`overtime_minutes`) / 60.0),2) AS `total_overtime_hours` from (((`att_emp_daily` `a` join `mst_employees` `e` on((`a`.`emp_id` = `e`.`emp_id`))) left join `mst_departments` `d` on((`e`.`dep_id` = `d`.`dep_id`))) left join `mst_designations` `des` on((`e`.`designation_id` = `des`.`designation_id`))) group by `a`.`emp_id`,`e`.`emp_code`,`e`.`full_name`,`e`.`dep_id`,`d`.`dept_name`,`des`.`title`,`e`.`work_location`,date_format(`a`.`attendance_date`,'%Y-%m-01') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_kpi_payroll_dept_monthly`
--

/*!50001 DROP VIEW IF EXISTS `vw_kpi_payroll_dept_monthly`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_kpi_payroll_dept_monthly` AS select `acc`.`salary_month` AS `salary_month`,date_format(`acc`.`salary_month`,'%b %Y') AS `month_label`,`e`.`dep_id` AS `dep_id`,`d`.`dept_name` AS `department_name`,count(distinct `acc`.`emp_id`) AS `total_employees_paid`,sum(`acc`.`working_days`) AS `total_working_days`,sum(`acc`.`payable_days`) AS `total_payable_days`,sum(`acc`.`lop_days`) AS `total_lop_days`,sum(`acc`.`gross_salary`) AS `total_base_gross`,sum(`acc`.`earned_gross`) AS `total_earned_gross`,sum(`acc`.`overtime_amount`) AS `total_overtime_amount`,sum(`acc`.`incentive_amount`) AS `total_incentive_amount`,sum(`acc`.`bonus_amount`) AS `total_bonus_amount`,sum((`acc`.`incentive_amount` + `acc`.`bonus_amount`)) AS `total_variable_rewards`,sum(((`acc`.`pf_amount` + `acc`.`pt_amount`) + `acc`.`tds_amount`)) AS `total_statutory_deductions`,sum(`acc`.`penalty_amount`) AS `total_penalty_amount`,sum(((`acc`.`advance_deduction` + `acc`.`insurance_deduction`) + `acc`.`other_deduction`)) AS `total_other_deductions`,sum(`acc`.`total_earnings`) AS `dept_total_earnings`,sum(`acc`.`total_deductions`) AS `dept_total_deductions`,sum(`acc`.`net_salary`) AS `dept_total_net_salary`,round((sum(`acc`.`net_salary`) / nullif(count(distinct `acc`.`emp_id`),0)),2) AS `avg_net_salary_per_emp`,round((sum((`acc`.`incentive_amount` + `acc`.`bonus_amount`)) / nullif(sum(`acc`.`penalty_amount`),0)),2) AS `dept_incentive_to_penalty_ratio` from ((`acc_emp_accounts` `acc` join `mst_employees` `e` on((`acc`.`emp_id` = `e`.`emp_id`))) left join `mst_departments` `d` on((`e`.`dep_id` = `d`.`dep_id`))) group by `acc`.`salary_month`,date_format(`acc`.`salary_month`,'%b %Y'),`e`.`dep_id`,`d`.`dept_name` order by `acc`.`salary_month` desc,`dept_total_net_salary` desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_kpi_payroll_monthly`
--

/*!50001 DROP VIEW IF EXISTS `vw_kpi_payroll_monthly`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_kpi_payroll_monthly` AS select `acc`.`salary_id` AS `salary_id`,`acc`.`emp_id` AS `emp_id`,`e`.`emp_code` AS `emp_code`,`e`.`full_name` AS `full_name`,`e`.`dep_id` AS `dep_id`,`d`.`dept_name` AS `department_name`,coalesce(`des`.`title`,'Not Assigned') AS `designation_title`,`e`.`employment_type` AS `employment_type`,`acc`.`salary_month` AS `salary_month`,`acc`.`status` AS `payroll_status`,`acc`.`working_days` AS `working_days`,`acc`.`payable_days` AS `payable_days`,`acc`.`lop_days` AS `lop_days`,`acc`.`gross_salary` AS `monthly_base_gross`,`acc`.`earned_gross` AS `earned_gross`,`acc`.`overtime_amount` AS `overtime_amount`,`acc`.`incentive_amount` AS `incentive_amount`,`acc`.`bonus_amount` AS `bonus_amount`,`acc`.`adjustment_amount` AS `adjustment_amount`,(`acc`.`incentive_amount` + `acc`.`bonus_amount`) AS `total_variable_rewards`,`acc`.`pf_amount` AS `pf_amount`,`acc`.`pt_amount` AS `pt_amount`,`acc`.`tds_amount` AS `tds_amount`,`acc`.`penalty_amount` AS `penalty_amount`,`acc`.`advance_deduction` AS `advance_deduction`,`acc`.`insurance_deduction` AS `insurance_deduction`,`acc`.`other_deduction` AS `other_deduction`,`acc`.`total_earnings` AS `total_earnings`,`acc`.`total_deductions` AS `total_deductions`,`acc`.`net_salary` AS `net_salary`,round(((`acc`.`incentive_amount` + `acc`.`bonus_amount`) / nullif(`acc`.`penalty_amount`,0)),2) AS `incentive_to_penalty_ratio` from (((`acc_emp_accounts` `acc` join `mst_employees` `e` on((`acc`.`emp_id` = `e`.`emp_id`))) left join `mst_departments` `d` on((`e`.`dep_id` = `d`.`dep_id`))) left join `mst_designations` `des` on((`e`.`designation_id` = `des`.`designation_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_kpi_workforce`
--

/*!50001 DROP VIEW IF EXISTS `vw_kpi_workforce`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_kpi_workforce` AS select `e`.`emp_id` AS `emp_id`,`e`.`emp_code` AS `emp_code`,`e`.`full_name` AS `full_name`,`e`.`gender` AS `gender`,`e`.`dep_id` AS `dep_id`,`d`.`dept_name` AS `department_name`,`e`.`designation_id` AS `designation_id`,coalesce(`des`.`title`,'Not Assigned') AS `designation_title`,`e`.`employment_type` AS `employment_type`,`e`.`work_location` AS `work_location`,`e`.`emp_status` AS `emp_status`,(case when (`e`.`emp_status` in ('PROBATION','REGULAR')) then 'Active' else 'Exited' end) AS `workforce_group`,`e`.`first_working_day` AS `first_working_day`,date_format(`e`.`first_working_day`,'%Y-%m-01') AS `join_month`,`e`.`resignation_date` AS `resignation_date`,`e`.`last_working_day` AS `last_working_day`,date_format(`e`.`last_working_day`,'%Y-%m-01') AS `exit_month`,((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) AS `tenure_days`,round((((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) / 30.0),1) AS `tenure_months`,(case when (((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) < 30) then 'Under 1 Month' when (((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) <= 90) then '1 - 3 Months' when (((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) <= 180) then '3 - 6 Months' else '6+ Months' end) AS `tenure_bucket`,(case when (((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) < 30) then 1 when (((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) <= 90) then 2 when (((to_days(coalesce(`e`.`last_working_day`,curdate())) - to_days(`e`.`first_working_day`)) + 1) <= 180) then 3 else 4 end) AS `tenure_bucket_sort`,`e`.`base_gross_salary` AS `base_gross_salary`,`e`.`basic_salary` AS `basic_salary` from ((`mst_employees` `e` left join `mst_departments` `d` on((`e`.`dep_id` = `d`.`dep_id`))) left join `mst_designations` `des` on((`e`.`designation_id` = `des`.`designation_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_monthly_sheet`
--

/*!50001 DROP VIEW IF EXISTS `vw_monthly_sheet`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_monthly_sheet` AS select `m`.`cycle_name` AS `cycle_name`,`m`.`cycle_start_date` AS `cycle_start_date`,`m`.`cycle_end_date` AS `cycle_end_date`,`e`.`emp_id` AS `emp_id`,`e`.`emp_code` AS `emp_code`,`e`.`full_name` AS `full_name`,`d`.`dept_name` AS `dept_name`,`m`.`calendar_days` AS `calendar_days`,`m`.`present_days` AS `present_days`,`m`.`half_days` AS `half_days`,`m`.`late_marks` AS `late_marks`,`m`.`late_deduction_days` AS `late_deduction_days`,`m`.`absent_days` AS `absent_days`,`m`.`weekly_off_days` AS `weekly_off_days`,`m`.`worked_holiday_days` AS `worked_holiday_days`,`m`.`paid_leave_opening` AS `paid_leave_opening`,`m`.`paid_leave_credit` AS `paid_leave_credit`,`m`.`paid_leave_used` AS `paid_leave_used`,`m`.`paid_leave_closing` AS `paid_leave_closing`,`m`.`actual_present_days` AS `actual_present_days`,`m`.`final_payable_days` AS `final_payable_days`,`m`.`overtime_minutes` AS `overtime_minutes`,`a`.`gross_salary` AS `gross_salary`,`a`.`basic_salary` AS `basic_salary`,`a`.`earned_gross` AS `earned_gross`,`a`.`overtime_amount` AS `overtime_amount`,`a`.`incentive_amount` AS `incentive_amount`,`a`.`bonus_amount` AS `bonus_amount`,`a`.`adjustment_amount` AS `adjustment_amount`,`a`.`total_earnings` AS `total_earnings`,`a`.`pf_amount` AS `pf_amount`,`a`.`pt_amount` AS `pt_amount`,`a`.`tds_amount` AS `tds_amount`,`a`.`penalty_amount` AS `penalty_amount`,`a`.`advance_deduction` AS `advance_deduction`,`a`.`insurance_deduction` AS `insurance_deduction`,`a`.`other_deduction` AS `other_deduction`,`a`.`total_deductions` AS `total_deductions`,`a`.`net_salary` AS `net_salary`,`a`.`status` AS `payroll_status` from (((`att_emp_monthly` `m` join `mst_employees` `e` on((`e`.`emp_id` = `m`.`emp_id`))) join `mst_departments` `d` on((`d`.`dep_id` = `m`.`dep_id`))) left join `acc_emp_accounts` `a` on((`a`.`att_month_id` = `m`.`att_month_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_payroll_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_payroll_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_payroll_summary` AS select `a`.`salary_month` AS `payroll_month`,`m`.`cycle_name` AS `cycle_name`,`d`.`dept_name` AS `dept_name`,count(0) AS `employees`,sum(`a`.`total_earnings`) AS `total_earnings`,sum(`a`.`tds_amount`) AS `total_tds`,sum(`a`.`total_deductions`) AS `total_deductions`,sum(`a`.`net_salary`) AS `total_net`,coalesce(sum((case when (`a`.`status` = 'FINALIZED') then `a`.`net_salary` end)),0) AS `approved_net_salary` from ((`acc_emp_accounts` `a` join `att_emp_monthly` `m` on((`m`.`att_month_id` = `a`.`att_month_id`))) join `mst_departments` `d` on((`d`.`dep_id` = `m`.`dep_id`))) group by `a`.`salary_month`,`m`.`cycle_name`,`d`.`dept_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed 
