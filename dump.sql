-- MySQL dump 10.13  Distrib 8.0.38, for Win64 (x86_64)
--
-- Host: localhost    Database: pts_db
-- ------------------------------------------------------
-- Server version	8.4.2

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
-- Table structure for table `tbl_activity_logs`
--

DROP TABLE IF EXISTS `tbl_activity_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_activity_logs` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `module` varchar(50) NOT NULL,
  `action` varchar(30) NOT NULL,
  `description` text NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'Success',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_activity_logs`
--

LOCK TABLES `tbl_activity_logs` WRITE;
/*!40000 ALTER TABLE `tbl_activity_logs` DISABLE KEYS */;
INSERT INTO `tbl_activity_logs` VALUES (1,'admin','Rahul Sharma','Login','Login','User logged in successfully.','0:0:0:0:0:0:0:1','Success','2026-07-07 16:51:17'),(2,'admin','Rahul Sharma','Employee','Created','Added employee: Kamal Narayan Gupta','0:0:0:0:0:0:0:1','Success','2026-07-07 16:53:50'),(3,'admin','Rahul Sharma','Employee','Updated','Updated employee: Kamal Narayan Gupta','0:0:0:0:0:0:0:1','Success','2026-07-07 16:54:14'),(4,'admin','Rahul Sharma','Login','Login','User logged in successfully.','0:0:0:0:0:0:0:1','Success','2026-07-07 17:02:24'),(5,'admin','Rahul Sharma','Login','Login','User logged in successfully.','0:0:0:0:0:0:0:1','Success','2026-07-07 17:05:40'),(6,'admin','Rahul Sharma','Login','Login','User logged in successfully.','0:0:0:0:0:0:0:1','Success','2026-07-07 17:33:43'),(7,'admin','Rahul Sharma','Employee','Created','Added employee: aaa','0:0:0:0:0:0:0:1','Success','2026-07-07 17:35:05');
/*!40000 ALTER TABLE `tbl_activity_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tbl_clients`
--

DROP TABLE IF EXISTS `tbl_clients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_clients` (
  `client_id` int NOT NULL AUTO_INCREMENT,
  `client_name` varchar(100) NOT NULL,
  `company_name` varchar(150) NOT NULL,
  `contact_person` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `country` varchar(50) NOT NULL,
  `address` text,
  `status` varchar(10) NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`client_id`),
  UNIQUE KEY `uq_client_name` (`client_name`),
  UNIQUE KEY `uq_client_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_clients`
--

LOCK TABLES `tbl_clients` WRITE;
/*!40000 ALTER TABLE `tbl_clients` DISABLE KEYS */;
INSERT INTO `tbl_clients` VALUES (1,'Tech Solutions','Tech Solutions Pvt Ltd','Amit Verma','info@techsolutions.com','9876543210','India',NULL,'Active'),(2,'Innovative Corp','Innovative Corporation','Neha Singh','contact@innovative.com','9876543211','India',NULL,'Active'),(3,'FinServe Pvt Ltd','FinServe Pvt Ltd','Rajeev Nair','support@finserve.com','9876543212','India',NULL,'Active'),(4,'Global Traders','Global Traders & Co.','Pooja Mehta','hello@globaltraders.com','9876543213','UAE',NULL,'Active'),(5,'HealthCare Ltd','HealthCare Limited','Sanjay Patel','info@healthcare.com','9876543214','India',NULL,'Active'),(6,'EduSoft Systems','EduSoft Systems Pvt Ltd','Vikas Kumar','contact@edusoft.com','9876543215','India',NULL,'Inactive'),(7,'BuildDreams Inc','BuildDreams Inc','Anjali Reddy','hello@builddreams.com','9876543216','USA',NULL,'Active'),(8,'WebDigitalgngbnm','WebDigital Solutions','Rohit Sharma','info@webdigital.com','9876543217','India','','Active');
/*!40000 ALTER TABLE `tbl_clients` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tbl_employees`
--

DROP TABLE IF EXISTS `tbl_employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_employees` (
  `emp_id` int NOT NULL AUTO_INCREMENT,
  `emp_code` varchar(20) NOT NULL,
  `emp_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `mobile` varchar(15) NOT NULL,
  `dob` varchar(20) DEFAULT NULL,
  `gender` varchar(10) DEFAULT NULL,
  `department` varchar(50) NOT NULL,
  `designation` varchar(100) NOT NULL,
  `joining_date` varchar(20) NOT NULL,
  `address` text,
  `status` varchar(10) NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`emp_id`),
  UNIQUE KEY `uq_emp_code` (`emp_code`),
  UNIQUE KEY `uq_emp_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_employees`
--

LOCK TABLES `tbl_employees` WRITE;
/*!40000 ALTER TABLE `tbl_employees` DISABLE KEYS */;
INSERT INTO `tbl_employees` VALUES (1,'EMP1001','Amit Verma','amit.verma@example.com','9876543210',NULL,'Male','Development','Senior Developer','2022-01-15',NULL,'Active'),(2,'EMP1002','Neha Singh','neha.singh@example.com','9876543211',NULL,'Female','Testing','QA Engineer','2022-03-10',NULL,'Active'),(3,'EMP1003','Rajeev Nair','rajeev.nair@example.com','9876543212',NULL,'Male','Development','Team Lead','2021-04-05',NULL,'Active'),(4,'EMP1004','Priya Sharma','priya.sharma@example.com','9876543213',NULL,'Female','HR','HR Executive','2022-06-18',NULL,'Active'),(5,'EMP1005','Sanjay Patel','sanjay.patel@example.com','9876543214',NULL,'Male','Design','UI/UX Designer','2022-08-22',NULL,'Inactive'),(6,'EMP1006','Pooja Mehta','pooja.mehta@example.com','9876543215',NULL,'Female','Testing','Test Engineer','2022-09-12',NULL,'Active'),(7,'EMP1007','Vikas Kumar','vikas.kumar@example.com','9876543216',NULL,'Male','Development','Junior Developer','2022-11-01',NULL,'Active'),(8,'EMP1008','Anjali Reddy','anjali.reddy@example.com','9876543217',NULL,'Female','BA','Business Analyst','2022-12-15',NULL,'Inactive'),(9,'452014','kamal gupta','kamalraj20390@gmail.com','576856576','2026-07-07','Male','Development','hdghfg','2026-07-22','5 vishnupuri 302 shukhamani apartment above union bank bhawarkua indore','Active'),(10,'452001','Kamal Narayan Gupta','dollopinfotech@gmail.com','446646969','2026-07-07','Male','Development','gerger','2026-08-06','shivnest township 505 block B Bholaram ustad marg\nBhawarkua indore','Active'),(11,'452015','aaa','kamalraj203901@gmail.com','57676577','2026-07-07','Male','Development','hghgfjfgj','2026-07-07','302, Sukhmani appartment','Active');
/*!40000 ALTER TABLE `tbl_employees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tbl_project_team`
--

DROP TABLE IF EXISTS `tbl_project_team`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_project_team` (
  `team_id` int NOT NULL AUTO_INCREMENT,
  `project_id` int NOT NULL,
  `emp_id` int NOT NULL,
  `role_in_project` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Developer',
  `status` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`team_id`),
  UNIQUE KEY `uq_team` (`project_id`,`emp_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_project_team`
--

LOCK TABLES `tbl_project_team` WRITE;
/*!40000 ALTER TABLE `tbl_project_team` DISABLE KEYS */;
/*!40000 ALTER TABLE `tbl_project_team` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tbl_projects`
--

DROP TABLE IF EXISTS `tbl_projects`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_projects` (
  `project_id` int NOT NULL AUTO_INCREMENT,
  `project_name` varchar(150) NOT NULL,
  `description` text,
  `client_name` varchar(100) NOT NULL,
  `manager_name` varchar(100) NOT NULL,
  `start_date` varchar(20) NOT NULL,
  `end_date` varchar(20) NOT NULL,
  `budget` decimal(15,2) NOT NULL DEFAULT '0.00',
  `status` varchar(20) NOT NULL DEFAULT 'Not Started',
  `priority` varchar(10) NOT NULL DEFAULT 'Medium',
  PRIMARY KEY (`project_id`),
  UNIQUE KEY `uq_project_name` (`project_name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_projects`
--

LOCK TABLES `tbl_projects` WRITE;
/*!40000 ALTER TABLE `tbl_projects` DISABLE KEYS */;
INSERT INTO `tbl_projects` VALUES (1,'E-Commerce Platform','Online shopping web application','Tech Solutions','Amit Verma','2025-05-01','2025-09-30',1200000.00,'In Progress','High'),(2,'Mobile Banking App','Android & iOS application','FinServe Pvt Ltd','Neha Singh','2025-04-15','2025-10-15',1850000.00,'In Progress','High'),(3,'HR Management System','Employee management portal','Innovative Corp','Rajeev Nair','2025-03-10','2025-08-10',800000.00,'On Hold','Medium'),(4,'Inventory Management','Stock and inventory tracking','Global Traders','Pooja Mehta','2025-01-05','2025-07-05',650000.00,'In Progress','Medium'),(5,'Learning Management System','E-learning platform','EduSoft Systems','Vikas Kumar','2025-02-20','2025-08-20',920000.00,'Completed','Low');
/*!40000 ALTER TABLE `tbl_projects` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tbl_tasks`
--

DROP TABLE IF EXISTS `tbl_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_tasks` (
  `task_id` int NOT NULL AUTO_INCREMENT,
  `task_name` varchar(150) NOT NULL,
  `description` text,
  `project_name` varchar(150) NOT NULL,
  `assignee_name` varchar(100) NOT NULL,
  `priority` varchar(10) NOT NULL DEFAULT 'Medium',
  `status` varchar(20) NOT NULL DEFAULT 'Not Started',
  `start_date` varchar(20) NOT NULL,
  `due_date` varchar(20) NOT NULL,
  `progress` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`task_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_tasks`
--

LOCK TABLES `tbl_tasks` WRITE;
/*!40000 ALTER TABLE `tbl_tasks` DISABLE KEYS */;
INSERT INTO `tbl_tasks` VALUES (1,'Database Design','Design database schema','E-Commerce Platform','Amit Verma','High','In Progress','2025-05-01','2025-05-10',60),(2,'Login Module','User authentication module','E-Commerce Platform','Neha Singh','High','In Progress','2025-05-05','2025-05-15',40),(3,'Product Listing API','Develop product APIs','E-Commerce Platform','Rajeev Nair','Medium','On Hold','2025-05-08','2025-05-20',20),(4,'Payment Integration','Integrate Razorpay gateway','E-Commerce Platform','Pooja Mehta','High','Not Started','2025-05-12','2025-05-25',0),(5,'User Dashboard','Create user dashboard','HR Management System','Vikas Kumar','Medium','In Progress','2025-05-01','2025-05-12',70),(6,'Leave Approval Flow','Manager approval workflow','HR Management System','Anjali Reddy','Low','In Progress','2025-05-03','2025-05-18',50),(7,'Reports Module','Generate attendance reports','HR Management System','Amit Verma','Low','Completed','2025-04-20','2025-04-28',100),(8,'Inventory API','Develop inventory APIs','Inventory Management','Neha Singh','Medium','Overdue','2025-04-25','2025-05-05',30);
/*!40000 ALTER TABLE `tbl_tasks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tbl_users`
--

DROP TABLE IF EXISTS `tbl_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tbl_users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(20) NOT NULL,
  `emp_name` varchar(100) DEFAULT NULL,
  `emp_code` varchar(20) DEFAULT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'Active',
  `last_login` datetime DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_username` (`username`),
  UNIQUE KEY `uq_user_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tbl_users`
--

LOCK TABLES `tbl_users` WRITE;
/*!40000 ALTER TABLE `tbl_users` DISABLE KEYS */;
INSERT INTO `tbl_users` VALUES (1,'admin','Rahul Sharma','rahul.sharma@example.com','240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9','ROLE_ADMIN','Rahul Sharma','EMP1001','Active',NULL);
/*!40000 ALTER TABLE `tbl_users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-07-07 17:38:35
