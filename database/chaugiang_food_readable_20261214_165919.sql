-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: chaugiang_food
-- ------------------------------------------------------
-- Server version	8.0.46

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

--
-- Current Database: `chaugiang_food`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `chaugiang_food` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `chaugiang_food`;

--
-- Table structure for table `activity_logs`
--

DROP TABLE IF EXISTS `activity_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned DEFAULT NULL,
  `action` varchar(100) NOT NULL,
  `entity_type` varchar(100) DEFAULT NULL,
  `entity_id` bigint unsigned DEFAULT NULL,
  `description` text,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` varchar(500) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_activity_user_created` (`user_id`,`created_at`),
  KEY `idx_activity_entity` (`entity_type`,`entity_id`),
  KEY `idx_activity_created` (`created_at`),
  CONSTRAINT `fk_activity_logs_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_logs`
--

LOCK TABLES `activity_logs` WRITE;
/*!40000 ALTER TABLE `activity_logs` DISABLE KEYS */;
INSERT INTO `activity_logs` VALUES (1,3,'CREATE_PRODUCT','products',1,'Tạo sản phẩm Nước Dừa 490ml (CGF-COC-490-001)','127.0.0.1','Mozilla/5.0 SeedScript','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `activity_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `name_en` varchar(255) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `description` text,
  `description_en` text,
  `image_url` varchar(500) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_categories_slug` (`slug`),
  KEY `fk_categories_created_by` (`created_by`),
  KEY `fk_categories_updated_by` (`updated_by`),
  KEY `idx_categories_active_sort` (`is_active`,`sort_order`),
  CONSTRAINT `fk_categories_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_categories_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'Nước Dừa','Coconut Drink','coconut-drink','Các dòng thức uống từ dừa tự nhiên thanh mát, giàu điện giải.','Refreshing natural coconut beverages rich in electrolytes.','/uploads/categories/d1781f64-9939-4b7d-a962-ceff7e85326d.png',0,1,3,3,'2026-12-12 13:07:16','2026-12-14 10:40:23');
INSERT INTO `categories` VALUES (2,'Nước Uống Có Ga','Sparkling Drink','sparkling-drink','Đồ uống có ga trái cây sảng khoái, hương vị nhiệt đới.','Refreshing fruit sparkling beverages with tropical flavors.','/uploads/categories/sparkling-drink.jpg',2,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (3,'Nước Ép Trái Cây','Fresh Juice','fresh-juice','Nước ép trái cây thơm ngon, giữ trọn hương vị tự nhiên.','Flavorful fruit juices retaining natural fruit taste.','/uploads/categories/fresh-juice.jpg',3,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (4,'Thức Uống Sữa','Milk Drink','milk-drink','Thức uống sữa và sữa kết hợp hương vị trái cây, ca cao, vani.','Milk beverages blended with fruit, cocoa, or vanilla flavors.','/uploads/categories/milk-drink.jpg',4,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (5,'Nước Nha Đam','Aloe Vera','aloe-vera','Nước nha đam thanh mát kèm thịt nha đam giòn tự nhiên.','Refreshing aloe vera drinks with natural crisp aloe chunks.','/uploads/categories/aloe-vera.jpg',5,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (6,'Nước Tăng Lực','Energy Drink','energy-drink','Nước tăng lực bổ sung năng lượng và vitamin cho ngày năng động.','Energy drinks formulated with vitality ingredients and vitamins.','/uploads/categories/energy-drink.jpg',6,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (7,'Cà Phê Đóng Lon','Coffee Drink','coffee-drink','Thức uống cà phê đóng lon/chai tiện lợi, đậm đà hương vị.','Convenient ready-to-drink coffee beverages with rich aroma.','/uploads/categories/coffee-drink.jpg',7,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (8,'Trà Lên Men Kombucha','Kombucha','kombucha','Trà lên men kombucha chua ngọt cân bằng, thanh mát.','Fermented kombucha tea beverages with a balanced tangy-sweet taste.','/uploads/categories/kombucha.jpg',8,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `categories` VALUES (9,'Nước Yến','Bird Nest Drink','bird-nest-drink','Nước yến bồi bổ sức khỏe, chế biến chuẩn quy trình an toàn thực phẩm.','Nourishing bird nest drinks produced under food safety standards.','/uploads/categories/bird-nest-drink.jpg',9,1,3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `companies`
--

DROP TABLE IF EXISTS `companies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `companies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_name` varchar(255) NOT NULL,
  `tax_code` varchar(50) DEFAULT NULL,
  `country` varchar(100) DEFAULT 'Vietnam',
  `website` varchar(255) DEFAULT NULL,
  `business_type` enum('DISTRIBUTOR','OEM_ODM','RETAIL','EXPORT_PARTNER','OTHER') NOT NULL DEFAULT 'OTHER',
  `notes` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_companies_name` (`company_name`),
  KEY `idx_companies_country` (`country`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `companies`
--

LOCK TABLES `companies` WRITE;
/*!40000 ALTER TABLE `companies` DISABLE KEYS */;
INSERT INTO `companies` VALUES (1,'Công Ty TNHH Thương Mại Nam Phương','0312345678','Vietnam','https://namphuongtrade.vn','DISTRIBUTOR','Đối tác phân phối kênh siêu thị và đại lý khu vực miền Nam.','2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `companies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `company_certifications`
--

DROP TABLE IF EXISTS `company_certifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_certifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cert_code` varchar(50) NOT NULL,
  `cert_name` varchar(150) NOT NULL,
  `issued_by` varchar(255) DEFAULT NULL,
  `certificate_number` varchar(100) DEFAULT NULL,
  `issued_date` date DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `certificate_url` varchar(500) DEFAULT NULL,
  `notes` varchar(500) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_cert` (`cert_code`,`certificate_number`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `company_certifications`
--

LOCK TABLES `company_certifications` WRITE;
/*!40000 ALTER TABLE `company_certifications` DISABLE KEYS */;
INSERT INTO `company_certifications` VALUES (1,'ISO22000','ISO 22000 Food Safety Management','Tổ chức chứng nhận được công nhận',NULL,NULL,NULL,NULL,'Chỉ cập nhật khi có hồ sơ chứng nhận thực tế của nhà máy.','2026-12-12 13:07:16');
INSERT INTO `company_certifications` VALUES (2,'HACCP','HACCP Food Safety Management','Tổ chức chứng nhận được công nhận',NULL,NULL,NULL,NULL,'Chỉ cập nhật khi có hồ sơ chứng nhận thực tế của nhà máy.','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `company_certifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `company_contacts`
--

DROP TABLE IF EXISTS `company_contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `company_contacts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `job_title` varchar(150) DEFAULT NULL,
  `email` varchar(190) DEFAULT NULL,
  `phone` varchar(25) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_company_contacts_company` (`company_id`),
  KEY `idx_company_contacts_email` (`email`),
  KEY `idx_company_contacts_phone` (`phone`),
  CONSTRAINT `fk_company_contacts_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `company_contacts`
--

LOCK TABLES `company_contacts` WRITE;
/*!40000 ALTER TABLE `company_contacts` DISABLE KEYS */;
INSERT INTO `company_contacts` VALUES (1,1,'Trần Quốc Bảo','Trưởng phòng Thu mua','purchasing@namphuongtrade.vn','0909887766',1,'2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `company_contacts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contact_requests`
--

DROP TABLE IF EXISTS `contact_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contact_requests` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned DEFAULT NULL,
  `company_contact_id` bigint unsigned DEFAULT NULL,
  `inquiry_type` enum('GENERAL','WHOLESALE','OEM_ODM','CATALOG_SAMPLE') NOT NULL DEFAULT 'GENERAL',
  `full_name` varchar(255) NOT NULL,
  `company_name` varchar(255) DEFAULT NULL,
  `phone` varchar(25) NOT NULL,
  `email` varchar(190) DEFAULT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `support_info` text NOT NULL,
  `source_page` varchar(255) DEFAULT NULL,
  `status` enum('UNANSWERED','PROCESSING','ANSWERED','CLOSED') NOT NULL DEFAULT 'UNANSWERED',
  `response_note` text,
  `responded_by` bigint unsigned DEFAULT NULL,
  `sent_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `responded_at` datetime DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_contact_requests_company` (`company_id`),
  KEY `fk_contact_requests_contact` (`company_contact_id`),
  KEY `fk_contact_requests_responder` (`responded_by`),
  KEY `idx_contact_requests_status_sent` (`status`,`sent_at`),
  KEY `idx_contact_requests_type` (`inquiry_type`),
  KEY `idx_contact_requests_phone` (`phone`),
  KEY `idx_contact_requests_email` (`email`),
  CONSTRAINT `fk_contact_requests_company` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_contact_requests_contact` FOREIGN KEY (`company_contact_id`) REFERENCES `company_contacts` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_contact_requests_responder` FOREIGN KEY (`responded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contact_requests`
--

LOCK TABLES `contact_requests` WRITE;
/*!40000 ALTER TABLE `contact_requests` DISABLE KEYS */;
INSERT INTO `contact_requests` VALUES (1,1,1,'OEM_ODM','Trần Quốc Bảo','Công Ty TNHH Thương Mại Nam Phương','0909887766','purchasing@namphuongtrade.vn','Yêu cầu báo giá & MOQ Coconut Drink 490ml','Chúng tôi quan tâm dòng Coconut Drink 490ml và chính sách gia công nhãn riêng cho thị trường miền Nam.','/products/coconut-490ml','ANSWERED','Đã gửi bảng giá tham khảo và liên hệ trao đổi trực tiếp qua điện thoại.',3,'2026-12-12 13:07:16','2026-12-05 15:20:00','2026-12-12 13:07:16');
INSERT INTO `contact_requests` VALUES (2,NULL,NULL,'WHOLESALE','Đặng Hoàng Phúc',NULL,'0938119922','phuc.dang@example.com','Tư vấn sản phẩm Aloe Vera Drink','Cho mình hỏi quy cách thùng và thời gian giao hàng cho đơn thử nghiệm tại TP.HCM.','/contact','ANSWERED','aa',NULL,'2026-12-12 13:07:16','2026-12-12 13:52:21','2026-12-12 13:52:21');
INSERT INTO `contact_requests` VALUES (3,NULL,NULL,'WHOLESALE','Nguyễn Nguyễn Văn',NULL,'+84909715746','vn14122006@gmail.com','Wholesale & Bulk Distribution','Inquiry type: Wholesale & Bulk Distribution\n\naaaaa','/contact','UNANSWERED',NULL,NULL,'2026-12-12 13:50:13',NULL,'2026-12-12 13:50:13');
INSERT INTO `contact_requests` VALUES (4,NULL,NULL,'GENERAL','NGUYỄN DUY KHANG',NULL,'+84909715746','khangdzvcl2310@gmail.com','Other Inquiry','Company / Brand: aa\n\nInquiry type: Other Inquiry\n\nssssssss','/contact','UNANSWERED',NULL,NULL,'2026-12-12 13:50:20',NULL,'2026-12-12 13:50:20');
INSERT INTO `contact_requests` VALUES (5,NULL,NULL,'WHOLESALE','NGUYỄN DUY KHANG',NULL,'+84909715746','khangdzvcl2310@gmail.com','Wholesale & Bulk Distribution','Company / Brand: ádsa\n\nInquiry type: Wholesale & Bulk Distribution\n\nádsa','/contact','UNANSWERED',NULL,NULL,'2026-12-12 13:52:51',NULL,'2026-12-12 13:52:51');
INSERT INTO `contact_requests` VALUES (6,NULL,NULL,'OEM_ODM','NGUYỄN DUY KHANG',NULL,'+84909715746','khangdzvcl2310@gmail.com','OEM / ODM Private Label','Company / Brand: aa\n\nInquiry type: OEM / ODM Private Label\n\n12345','/contact','UNANSWERED',NULL,NULL,'2026-12-12 14:02:49',NULL,'2026-12-12 14:02:49');
/*!40000 ALTER TABLE `contact_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news`
--

DROP TABLE IF EXISTS `news`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `news_category_id` bigint unsigned DEFAULT NULL,
  `author_id` bigint unsigned DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `title_en` varchar(255) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `summary` text,
  `summary_en` text,
  `content` longtext NOT NULL,
  `content_en` longtext,
  `image_url` varchar(500) DEFAULT NULL,
  `video_url` varchar(500) DEFAULT NULL,
  `seo_title` varchar(255) DEFAULT NULL,
  `seo_title_en` varchar(255) DEFAULT NULL,
  `seo_description` varchar(500) DEFAULT NULL,
  `seo_description_en` varchar(500) DEFAULT NULL,
  `event_type` enum('NEWS','EVENT') NOT NULL DEFAULT 'NEWS',
  `status` enum('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `published_at` datetime DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_news_slug` (`slug`),
  KEY `fk_news_author` (`author_id`),
  KEY `fk_news_created_by` (`created_by`),
  KEY `fk_news_updated_by` (`updated_by`),
  KEY `idx_news_publication` (`status`,`published_at`),
  KEY `idx_news_category` (`news_category_id`),
  KEY `idx_news_type` (`event_type`),
  FULLTEXT KEY `ft_news_search` (`title`,`title_en`,`summary`,`summary_en`,`content`,`content_en`),
  CONSTRAINT `fk_news_author` FOREIGN KEY (`author_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_news_category` FOREIGN KEY (`news_category_id`) REFERENCES `news_categories` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_news_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_news_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news`
--

LOCK TABLES `news` WRITE;
/*!40000 ALTER TABLE `news` DISABLE KEYS */;
INSERT INTO `news` VALUES (1,1,4,'Châu Giang Food đẩy mạnh chuẩn hóa quy trình sản xuất đồ uống xuất khẩu','Chau Giang Food Strengthens Export Beverage Production Standards','chau-giang-food-day-manh-chuan-hoa-quy-trinh-san-xuat-do-uong-xuat-khau','Tập trung kiểm soát chất lượng nguyên liệu đầu vào và đáp ứng yêu cầu thị trường đối tác.','Focusing on raw material quality control and meeting partner market requirements.','Châu Giang Food tiếp tục tối ưu quy trình kiểm soát chất lượng, nâng cao năng lực đáp ứng đơn hàng nội địa và xuất khẩu với tiêu chuẩn minh bạch, ổn định.','Chau Giang Food continues to refine quality control processes and strengthen fulfillment for domestic and export orders with consistent standards.','/uploads/news/export-standard.jpg',NULL,'Chuẩn hóa quy trình sản xuất đồ uống xuất khẩu | Châu Giang Food','Strengthening Export Beverage Production Standards | Chau Giang Food','Châu Giang Food nâng cao tiêu chuẩn sản xuất nước dừa và đồ uống trái cây phục vụ xuất khẩu quốc tế.','Chau Giang Food enhances coconut and fruit beverage manufacturing standards for global export.','NEWS','PUBLISHED',1,'2026-11-25 08:00:00',4,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `news` VALUES (2,2,4,'Chương trình kết nối đối tác phân phối thực phẩm & đồ uống cuối năm 2026','Year-End 2026 Food & Beverage Distributor Networking Event','chuong-trinh-ket-noi-doi-tac-phan-phoi-thuc-pham-do-uong-cuoi-nam-2026','<p>Gặp gỡ, dùng thử sản phẩm và </p><p>trao đổi chính sách hợp tác phân phối, OEM/ODM.</p>','Meet the team, sample products, and discuss distribution and OEM/ODM partnership terms.','<h2><a href=\"https://youtu.be/lYsEiGUrlJY?si=KEqjWK9ETvLbWXMR\" rel=\"noopener noreferrer\" target=\"_blank\" style=\"color: rgb(230, 0, 0);\">Sự kiện dành cho các đơn vị phân phối, bán lẻ và</a></h2><h3> thương hiệu</h3><p> có nhu cầu phát triển</p><h2><span style=\"color: rgb(230, 0, 0);\"> dòng sản phẩm đồ uống</span></h2><p>trái cây và nha đam cho m</p><p>ùa cao điểm.</p>','An event for distributors, retailers, and brands looking to develop fruit and aloe beverage lines for peak season.','https://www.chaugiangfood.com/images/services/service4.png','https://youtu.be/lYsEiGUrlJY?si=KEqjWK9ETvLbWXMR','Kết nối đối tác phân phối & OEM/ODM cuối năm 2026 | Châu Giang Food','Year-End 2026 Distributor & OEM/ODM Networking | Chau Giang Food','Sự kiện kết nối đối tác phân phối sỉ và gia công OEM/ODM cùng Châu Giang Food.','Distributor and OEM/ODM private label networking event hosted by Chau Giang Food.','EVENT','PUBLISHED',0,'2026-12-01 14:00:00',4,4,'2026-12-12 13:07:16','2026-12-12 13:43:12',NULL);
INSERT INTO `news` VALUES (3,1,3,'Khám Phá Bộ Sưu Tập Cà Phê Đóng Lon Nhãn Riêng Của Châu Giang Food','Discover Chau Giang Beverage’s Private Label Coffee Collection','kham-pha-bo-suu-tap-ca-phe-dong-lon-nhan-rieng-chau-giang-food','<p>Tìm hiểu dòng cà phê đóng lon tiện lợi, tùy chỉnh hương vị &amp; bao bì OEM/ODM cùng Châu Giang Food.</p>','<p>Explore ready-to-drink private label coffee with custom flavors, packaging, and OEM/ODM manufacturing.</p>','<h2>Khám Phá Bộ Sưu Tập Cà Phê Nhãn Riêng</h2><p>Châu Giang Food phát triển các dòng thức uống cà phê đóng lon/chai đáp ứng nhu cầu tiêu dùng nhanh và xuất khẩu.</p><h3>1. Cảm Hứng Từ Văn Hóa Cà Phê Việt</h3><p>Giữ nét đậm đà đặc trưng kết hợp quy trình chế biến khép kín hiện đại.</p><h3>2. Đa Dạng Hương Vị Cho Từng Thị Trường</h3><p>Dễ dàng điều chỉnh độ đậm, độ ngọt và độ béo phù hợp khẩu vị từng khu vực.</p><h3>3. Quy Cách Đóng Lon &amp; Chai Tiện Lợi</h3><p>Phù hợp kênh siêu thị, cửa hàng tiện lợi, chuỗi F&amp;B và phân phối quốc tế.</p><h3>4. Thiết Kế Cho Thương Hiệu Nhãn Riêng</h3><p>Hỗ trợ xây dựng nhận diện riêng giúp thương hiệu nổi bật trên kệ hàng.</p><h2>Tùy Chọn Cá Nhân Hóa Cà Phê OEM / ODM</h2><p>Linh hoạt từ công thức hương vị đến bao bì theo định vị thương hiệu của đối tác.</p><h3>1. Tùy Chỉnh Hương Vị Cà Phê</h3><p>Phối trộn hương vị theo yêu cầu đơn hàng và thị trường mục tiêu.</p><h3>2. Thiết Kế Bao Bì Riêng</h3><p>Hỗ trợ quy cách lon/chai, thùng carton và nhãn mác theo tiêu chuẩn thị trường.</p><h3>3. Đồng Bộ Nhận Diện Thương Hiệu</h3><p>Đảm bảo tính nhất quán từ hình ảnh sản phẩm đến tài liệu trưng bày.</p><h2>Từ Ý Tưởng Đến Thành Phẩm: Quy Trình OEM / ODM</h2><p>Đồng hành từ bước nghiên cứu mẫu thử, kiểm nghiệm chất lượng đến sản xuất hàng loạt và đóng gói xuất khẩu.</p><h2>Vì Sao Chọn Châu Giang Food Làm Đối Tác Sản Xuất?</h2><p>Nhà máy tập trung vào sự ổn định chất lượng, tiến độ giao hàng và hỗ trợ đối tác B2B.</p><h3>1. Kinh Nghiệm Sản Xuất Đồ Uống</h3><p>Vận hành quy trình sản xuất đồ uống và thực phẩm đóng gói nhiều năm.</p><h3>2. Nhà Máy &amp; Dây Chuyền Hiện Đại</h3><p>Kiểm soát chất lượng xuyên suốt từng lô sản xuất.</p><h3>3. Tiêu Chuẩn An Toàn Thực Phẩm</h3><p>Tuân thủ quy định vệ sinh an toàn thực phẩm và kiểm soát chất lượng.</p><h3>4. Kinh Nghiệm Xuất Khẩu</h3><p>Hỗ trợ quy cách đóng gói và chứng từ phục vụ xuất khẩu.</p><h2>Câu Hỏi Thường Gặp (FAQs)</h2><p>Giải đáp nhanh các thắc mắc phổ biến khi đặt gia công cà phê nhãn riêng.</p><h3>1. Cà phê nhãn riêng (Private Label Coffee) là gì?</h3><p>Là sản phẩm do nhà máy sản xuất theo công thức/tiêu chuẩn và mang thương hiệu riêng của đối tác.</p><h3>2. Tôi có thể dùng logo và thiết kế bao bì riêng không?</h3><p>Có, đối tác sử dụng logo, thiết kế và nhận diện thương hiệu riêng của mình.</p><h3>3. MOQ cho sản xuất cà phê nhãn riêng là bao nhiêu?</h3><p>MOQ phụ thuộc vào quy cách lon/chai và yêu cầu bao bì; liên hệ để nhận báo giá chi tiết.</p><h3>4. Bắt đầu dự án cùng Châu Giang Food như thế nào?</h3><p>Gửi yêu cầu hương vị, sản lượng dự kiến và thị trường mục tiêu qua trang Liên hệ để được tư vấn.</p><h2>Bắt Đầu Dòng Cà Phê Nhãn Riêng Cùng Châu Giang Food</h2><p>Liên hệ đội ngũ Châu Giang Food để trao đổi mẫu thử, MOQ và kế hoạch sản xuất.</p>','<h2>Discover Chau Giang Beverage’s Private Label Coffee Collection</h2><p>Chau Giang Food develops ready-to-drink coffee lines tailored for convenience and export markets.</p><h3>1. Inspired by Vietnamese Coffee Culture</h3><p>Rich coffee character crafted with modern processing controls.</p><h3>2. Diverse Coffee Flavors for Different Consumer Preferences</h3><p>Adjustable sweetness, crema/milk balance, and roast intensity.</p><h3>3. Convenient Ready-to-Drink Format</h3><p>Ideal for retail shelves, convenience stores, and global distribution.</p><h3>4. Designed for Private Label Branding</h3><p>Built to showcase your own brand identity on shelf.</p><h2>Private Label Coffee Customization Options</h2><p>Flexible customization across recipe formulation and packaging formats.</p><h3>1. Customize Your Coffee Flavors</h3><p>Fine-tune flavor profiles to match target consumer preferences.</p><h3>2. Create Your Own Coffee Packaging</h3><p>Support for can/bottle specs, cartons, and market labeling.</p><h3>3. Build a Consistent Coffee Brand Identity</h3><p>Cohesive product presentation aligned with your brand guidelines.</p><h2>From Product Concept to Finished Coffee: OEM/ODM Process</h2><p>Step-by-step support from sample development and quality checks to mass production.</p><h2>Why Partner with Chau Giang Food as Your Private Label Coffee Manufacturer?</h2><p>Focused on batch consistency, reliable lead times, and B2B partner support.</p><h3>1. Experienced Beverage Manufacturing Partner</h3><p>Practical experience producing and packing beverage lines.</p><h3>2. Advanced Manufacturing Facilities</h3><p>Structured production and quality inspection workflows.</p><h3>3. International Quality Standards</h3><p>Aligned with food safety and quality assurance practices.</p><h3>4. Global Export Experience</h3><p>Familiar with export packaging and documentation requirements.</p><h2>FAQs</h2><p>Common questions about private label coffee production.</p><h3>1. What is private label coffee?</h3><p>Coffee produced by a manufacturer and sold under your own brand name.</p><h3>2. Can I use my own brand logo and packaging design?</h3><p>Yes, your brand logo and packaging artwork are used for private label runs.</p><h3>3. What is the MOQ for private label coffee production?</h3><p>MOQ depends on packaging format and customization; contact us for a quote.</p><h3>4. How can I start a private label coffee project with Chau Giang Food?</h3><p>Reach out via the Contact page with your target flavor, volume, and destination market.</p><h2>Create Your Own Private Label Coffee with Chau Giang Beverage</h2><p>Connect with Chau Giang Food to discuss samples, MOQ, and production timelines.</p>','/uploads/news/coffee-private-label.jpg',NULL,'Cà Phê Đóng Lon Nhãn Riêng OEM/ODM | Châu Giang Food','Private Label Canned Coffee OEM/ODM | Chau Giang Food','Gia công cà phê đóng lon nhãn riêng, tùy chỉnh hương vị và bao bì cùng Châu Giang Food.','Private label ready-to-drink coffee manufacturing with custom flavor and packaging.','NEWS','PUBLISHED',1,'2026-12-10 09:00:00',3,3,'2026-12-12 13:09:00','2026-12-14 07:30:41',NULL);
/*!40000 ALTER TABLE `news` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news_categories`
--

DROP TABLE IF EXISTS `news_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news_categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `name_en` varchar(255) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `description` text,
  `description_en` text,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_news_categories_slug` (`slug`),
  KEY `idx_news_categories_active_sort` (`is_active`,`sort_order`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news_categories`
--

LOCK TABLES `news_categories` WRITE;
/*!40000 ALTER TABLE `news_categories` DISABLE KEYS */;
INSERT INTO `news_categories` VALUES (1,'Tin Tức Công Ty','Company News','tin-tuc-cong-ty','Hoạt động sản xuất, nâng cấp dây chuyền và thông báo từ Châu Giang Food.','Production milestones, facility upgrades, and announcements from Chau Giang Food.',1,1,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `news_categories` VALUES (2,'Sự Kiện & Triển Lãm','Events & Exhibitions','su-kien-trien-lam','Các hội chợ ngành thực phẩm, đồ uống và sự kiện kết nối đối tác.','Food and beverage trade shows, exhibitions, and partner networking events.',2,1,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `news_categories` VALUES (3,'aa','aa','aa',NULL,NULL,0,1,'2026-12-12 15:23:41','2026-12-12 15:23:41');
/*!40000 ALTER TABLE `news_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news_images`
--

DROP TABLE IF EXISTS `news_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news_images` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `news_id` bigint unsigned NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `caption` varchar(255) DEFAULT NULL,
  `caption_en` varchar(255) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_news_images_order` (`news_id`,`sort_order`),
  CONSTRAINT `fk_news_images_news` FOREIGN KEY (`news_id`) REFERENCES `news` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news_images`
--

LOCK TABLES `news_images` WRITE;
/*!40000 ALTER TABLE `news_images` DISABLE KEYS */;
INSERT INTO `news_images` VALUES (1,1,'/uploads/news/export-line-1.jpg','Kiểm tra chất lượng lô hàng xuất khẩu','Export batch quality inspection',1,'2026-12-12 13:07:16');
INSERT INTO `news_images` VALUES (2,1,'/uploads/news/export-line-2.jpg','Khu vực đóng gói thành phẩm đạt chuẩn','Standardized finished goods packaging area',2,'2026-12-12 13:07:16');
/*!40000 ALTER TABLE `news_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(100) NOT NULL,
  `name` varchar(150) NOT NULL,
  `module` varchar(80) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_permissions_code` (`code`),
  KEY `idx_permissions_module` (`module`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES (1,'DASHBOARD_VIEW','Xem trang tổng quan','DASHBOARD','Truy cập dashboard quản trị');
INSERT INTO `permissions` VALUES (2,'USER_VIEW','Xem tài khoản','USERS','Xem danh sách tài khoản quản trị');
INSERT INTO `permissions` VALUES (3,'USER_CREATE','Tạo tài khoản','USERS','Tạo tài khoản quản trị');
INSERT INTO `permissions` VALUES (4,'USER_UPDATE','Cập nhật tài khoản','USERS','Cập nhật tài khoản quản trị');
INSERT INTO `permissions` VALUES (5,'USER_DELETE','Khóa tài khoản','USERS','Khóa hoặc vô hiệu hóa tài khoản');
INSERT INTO `permissions` VALUES (6,'ROLE_MANAGE','Quản lý vai trò và quyền','RBAC','Quản lý role và permission');
INSERT INTO `permissions` VALUES (7,'PRODUCT_VIEW','Xem sản phẩm','PRODUCTS','Xem danh sách sản phẩm');
INSERT INTO `permissions` VALUES (8,'PRODUCT_CREATE','Thêm sản phẩm','PRODUCTS','Tạo sản phẩm');
INSERT INTO `permissions` VALUES (9,'PRODUCT_UPDATE','Sửa sản phẩm','PRODUCTS','Cập nhật sản phẩm');
INSERT INTO `permissions` VALUES (10,'PRODUCT_DELETE','Xóa sản phẩm','PRODUCTS','Xóa hoặc ẩn sản phẩm');
INSERT INTO `permissions` VALUES (11,'CATEGORY_MANAGE','Quản lý danh mục','CATEGORIES','Quản lý danh mục sản phẩm');
INSERT INTO `permissions` VALUES (12,'SERVICE_MANAGE','Quản lý dịch vụ','SERVICES','Thêm, sửa, xóa, xuất bản dịch vụ');
INSERT INTO `permissions` VALUES (13,'NEWS_VIEW','Xem tin tức','NEWS','Xem danh sách tin tức và sự kiện');
INSERT INTO `permissions` VALUES (14,'NEWS_CREATE','Thêm tin tức','NEWS','Tạo tin tức và sự kiện');
INSERT INTO `permissions` VALUES (15,'NEWS_UPDATE','Sửa tin tức','NEWS','Cập nhật tin tức và sự kiện');
INSERT INTO `permissions` VALUES (16,'NEWS_DELETE','Xóa tin tức','NEWS','Xóa hoặc ẩn tin tức');
INSERT INTO `permissions` VALUES (17,'RECRUITMENT_MANAGE','Quản lý tuyển dụng','RECRUITMENT','Quản lý vị trí tuyển dụng');
INSERT INTO `permissions` VALUES (18,'APPLICATION_MANAGE','Quản lý hồ sơ ứng tuyển','APPLICATIONS','Xem và xử lý hồ sơ ứng tuyển');
INSERT INTO `permissions` VALUES (19,'CUSTOMER_MANAGE','Quản lý liên hệ & đối tác','CUSTOMERS','Xem và phản hồi yêu cầu liên hệ B2B');
INSERT INTO `permissions` VALUES (20,'SITE_CONTENT_MANAGE','Quản lý nội dung website','SITE_CONTENTS','Quản lý banner và nội dung trang public');
INSERT INTO `permissions` VALUES (21,'SITE_SETTINGS_MANAGE','Quản lý cấu hình website','SITE_SETTINGS','Quản lý thông tin cấu hình');
INSERT INTO `permissions` VALUES (22,'ACTIVITY_LOG_VIEW','Xem nhật ký hoạt động','ACTIVITY_LOGS','Theo dõi thao tác quản trị');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_category_mappings`
--

DROP TABLE IF EXISTS `product_category_mappings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_category_mappings` (
  `product_id` bigint unsigned NOT NULL,
  `category_id` bigint unsigned NOT NULL,
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `primary_product_id` bigint unsigned GENERATED ALWAYS AS ((case when (`is_primary` = true) then `product_id` else NULL end)) VIRTUAL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`product_id`,`category_id`),
  UNIQUE KEY `uq_pcm_one_primary` (`primary_product_id`),
  KEY `idx_pcm_category` (`category_id`),
  KEY `idx_pcm_primary` (`product_id`,`is_primary`),
  CONSTRAINT `fk_pcm_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pcm_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_category_mappings`
--

LOCK TABLES `product_category_mappings` WRITE;
/*!40000 ALTER TABLE `product_category_mappings` DISABLE KEYS */;
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (1,1,1,'2026-12-14 07:39:55');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (2,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (3,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (4,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (5,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (6,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (7,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (8,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (9,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (10,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (11,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (12,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (13,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (14,1,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (15,2,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (16,2,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (17,2,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (18,2,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (19,2,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (20,2,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (21,3,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (22,3,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (23,3,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (24,5,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (25,4,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (26,6,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (27,7,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (28,8,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (29,9,1,'2026-12-12 13:07:16');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (31,1,1,'2026-12-14 14:01:43');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (32,1,1,'2026-12-14 13:20:30');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (33,1,1,'2026-12-14 13:26:44');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (34,1,1,'2026-12-14 13:30:24');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (35,1,1,'2026-12-14 13:32:28');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (36,1,1,'2026-12-14 13:56:35');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (37,1,1,'2026-12-14 13:56:46');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (38,1,1,'2026-12-14 13:57:00');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (39,1,1,'2026-12-14 13:57:07');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (40,1,1,'2026-12-14 13:57:13');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (41,1,1,'2026-12-14 13:57:18');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (42,1,1,'2026-12-14 13:57:23');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (43,1,1,'2026-12-14 13:57:27');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (44,1,1,'2026-12-14 13:57:33');
INSERT INTO `product_category_mappings` (`product_id`, `category_id`, `is_primary`, `created_at`) VALUES (45,1,1,'2026-12-14 13:57:39');
/*!40000 ALTER TABLE `product_category_mappings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_certifications`
--

DROP TABLE IF EXISTS `product_certifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_certifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `cert_code` varchar(50) NOT NULL,
  `cert_name` varchar(150) NOT NULL,
  `issued_by` varchar(255) DEFAULT NULL,
  `certificate_number` varchar(100) DEFAULT NULL,
  `issued_date` date DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `certificate_url` varchar(500) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_product_cert` (`product_id`,`cert_code`),
  KEY `idx_product_cert_code` (`cert_code`),
  CONSTRAINT `fk_product_cert_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_certifications`
--

LOCK TABLES `product_certifications` WRITE;
/*!40000 ALTER TABLE `product_certifications` DISABLE KEYS */;
INSERT INTO `product_certifications` VALUES (10,1,'SAFETY','HACCP Food Safety Management, ISO 22000 Food Safety Management, HACCP Food Safety Management, ISO 22000 Food Safety Management',NULL,NULL,NULL,NULL,NULL,'2026-12-14 07:39:55');
INSERT INTO `product_certifications` VALUES (15,31,'SAFETY','ISO 22000 Food Safety Management',NULL,NULL,NULL,NULL,NULL,'2026-12-14 14:01:43');
/*!40000 ALTER TABLE `product_certifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_images` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `alt_text` varchar(255) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_primary` tinyint(1) NOT NULL DEFAULT '0',
  `primary_product_id` bigint unsigned GENERATED ALWAYS AS ((case when (`is_primary` = true) then `product_id` else NULL end)) VIRTUAL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_images_one_primary` (`primary_product_id`),
  KEY `idx_product_images_order` (`product_id`,`sort_order`),
  KEY `idx_product_images_primary` (`product_id`,`is_primary`),
  CONSTRAINT `fk_product_images_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=98 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (2,2,'/uploads/products/coconut 490ml nđ.png','Nước Dừa Thạch Dừa 490ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (3,3,'/uploads/products/coconut chocolate.png','Nước Dừa Vị Sô-cô-la 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (4,4,'/uploads/products/coconut choco490.png','Nước Dừa Vị Sô-cô-la 490ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (5,5,'/uploads/products/coconut mango.png','Nước Dừa Vị Xoài 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (6,6,'/uploads/products/coconut matcha.png','Nước Dừa Vị Matcha 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (7,7,'/uploads/products/coconut matcha490.png','Nước Dừa Vị Matcha 490ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (8,8,'/uploads/products/coconut passionfruit.png','Nước Dừa Chanh Dây 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (9,9,'/uploads/products/coconut pineapple.png','Nước Dừa Vị Dứa 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (10,10,'/uploads/products/coconut pistachio.png','Nước Dừa Hạt Dẻ Cười 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (11,11,'/uploads/products/coconut watermelon.png','Nước Dừa Dưa Hấu 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (12,12,'/uploads/products/TC.png','Nước Dừa Đóng Lon TC 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (13,13,'/uploads/products/TD.png','Nước Dừa Đóng Lon TD 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (14,14,'/uploads/products/TXM.png','Nước Dừa Đóng Lon TXM 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (15,15,'/uploads/products/Sparkling-mango.png','Nước Trái Cây Có Ga Vị Xoài 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (16,16,'/uploads/products/Sparkling-passionfruit.png','Nước Trái Cây Có Ga Vị Chanh Dây 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (17,17,'/uploads/products/Sparkling-pineapple.png','Nước Trái Cây Có Ga Vị Dứa 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (18,18,'/uploads/products/Sparkling-soursop.png','Nước Trái Cây Có Ga Vị Mãng Cầu 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (19,19,'/uploads/products/Sparkling-tamarind.png','Nước Trái Cây Có Ga Vị Me 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (20,20,'/uploads/products/Sparkling-watermelon.png','Nước Trái Cây Có Ga Vị Dưa Hấu 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (21,21,'/uploads/products/dau Pet bottle 500ml.png','Nước Ép Dâu Chai PET 500ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (22,22,'/uploads/products/dua hau Pet bottle 500ml.png','Nước Ép Dưa Hấu Chai PET 500ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (23,23,'/uploads/products/Passion Pet bottle 500ml.png','Nước Ép Chanh Dây Chai PET 500ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (24,24,'/uploads/products/aloe Pet bottle 500ml.png','Nước Nha Đam Nguyên Miếng 500ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (25,25,'/uploads/products/2.png','Thức Uống Sữa Tiệt Trùng 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (26,26,'/uploads/products/6.png','Nước Tăng Lực Vitamin 250ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (27,27,'/uploads/products/8.png','Cà Phê Sữa Đóng Lon 250ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (28,28,'/uploads/products/9.png','Trà Lên Men Kombucha 330ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (29,29,'/uploads/products/10.png','Nước Yến Chưng Đường Phèn 240ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (30,30,'/uploads/products/11.png','Nước Hạt Chia & Hạt É 290ml',1,1,'2026-12-12 13:07:16');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (54,1,'/uploads/products/coconut 490ml.png','Nước Dừa 490ml',1,1,'2026-12-14 07:39:55');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (55,1,'/uploads/products/7682a4f6-c6c6-4db4-85e9-151747dbde6a.png','Nước Dừa 490ml',2,0,'2026-12-14 07:39:55');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (56,1,'/uploads/products/54d13198-3aeb-4e26-befb-d59a39bd891d.png','Nước Dừa 490ml',3,0,'2026-12-14 07:39:55');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (57,1,'/uploads/products/91770677-a93d-4d4e-aab9-060126f3531a.png','Nước Dừa 490ml',4,0,'2026-12-14 07:39:55');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (58,1,'/uploads/products/16876fc7-d071-4036-99e1-52ef77b99a81.png','Nước Dừa 490ml',5,0,'2026-12-14 07:39:55');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (59,1,'/uploads/products/26dea48c-bdbd-4c7d-871d-cca7a5d3d268.png','Nước Dừa 490ml',6,0,'2026-12-14 07:39:55');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (69,32,'/uploads/products/d8f088c5-4db0-4c04-b42d-5871382744d4.png','Nước dừa nguyên chất 490ml, lon nhôm.',1,1,'2026-12-14 13:20:30');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (70,33,'/uploads/products/c96efc0d-5664-4fdf-b805-c612ff5f1eb5.png','Nước dừa vị hạt dẻ cười, lon 490ml',1,1,'2026-12-14 13:26:44');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (72,34,'/uploads/products/ba835652-7da6-49d9-8117-298dead611ef.png','Nước dừa vị trà xanh Matcha, lon 490ml',1,1,'2026-12-14 13:30:24');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (73,35,'/uploads/products/36ab64f2-7edc-49f4-b4a4-d7a4521854b3.png','Nước Dừa Vị Socola, lon 490ml',1,1,'2026-12-14 13:32:28');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (86,36,'/uploads/products/d812ff1d-6001-4501-944e-9b0824887ff8.png','Nước Dừa Có Thịt, lon 320ml',1,1,'2026-12-14 13:56:35');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (87,37,'/uploads/products/379400c3-966e-4fd3-877a-815e495a8892.png','Nước Dừa Có Thịt, lon 325ml',1,1,'2026-12-14 13:56:46');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (88,38,'/uploads/products/a2d49c1c-a993-4660-850e-b3e37825e57e.png','Nước Dừa Vị Dứa, Lon 330ml',1,1,'2026-12-14 13:57:00');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (89,39,'/uploads/products/3241139e-a23a-4138-baa6-2c90645ef99d.png','Nước Dừa Vị Xoài 330ml',1,1,'2026-12-14 13:57:07');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (90,40,'/uploads/products/e2ae4a3b-4a28-42dc-a3d7-797d70a4c706.png','Nước Dừa Vị Chanh Dây, Lon 330ml',1,1,'2026-12-14 13:57:13');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (91,41,'/uploads/products/fbc49135-9932-47a6-8f43-75f92beed3f6.png','Nước Dừa Có Ga, Lon nhôm 320ml',1,1,'2026-12-14 13:57:18');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (92,42,'/uploads/products/39a33e70-a167-4936-862a-f44011f62c81.png','Nước Dừa Có Ga Vị Vải, Lon 330ml',1,1,'2026-12-14 13:57:23');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (93,43,'/uploads/products/42bf8e7f-74ce-4a5e-a2b9-2ac5337b52e1.png','Nước Dừa Có Ga Vị Việt Quất, Lon 330ml',1,1,'2026-12-14 13:57:27');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (94,44,'/uploads/products/b32fdd99-7533-45cf-a778-72bf2a2d1de0.png','Nước Dừa Có Ga Vị Dưa Hấu, Lon 330ml',1,1,'2026-12-14 13:57:33');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (95,45,'/uploads/products/07bf4ee4-d311-4ec3-a7d8-411e57f886ae.png','Nước Dừa Có Ga Vị Dứa, Lon 330ml',1,1,'2026-12-14 13:57:39');
INSERT INTO `product_images` (`id`, `product_id`, `image_url`, `alt_text`, `sort_order`, `is_primary`, `created_at`) VALUES (97,31,'/uploads/products/7baf68d2-bed1-41d8-96fd-e9bf6a657458.png','Nước dừa nguyên chất 490ml trong chai nhựa PET',1,1,'2026-12-14 14:01:43');
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `sku` varchar(100) NOT NULL,
  `name` varchar(255) NOT NULL,
  `name_en` varchar(255) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `short_description` text,
  `short_description_en` text,
  `description` longtext,
  `description_en` longtext,
  `manufacturer` varchar(255) DEFAULT NULL,
  `raw_materials` text,
  `raw_materials_en` text,
  `volume_ml` int unsigned DEFAULT NULL,
  `packing_specification` varchar(255) DEFAULT NULL,
  `packing_specification_en` varchar(255) DEFAULT NULL,
  `place_of_origin` varchar(255) DEFAULT NULL,
  `place_of_origin_en` varchar(255) DEFAULT NULL,
  `shelf_life_months` smallint unsigned DEFAULT NULL,
  `sales_locations` varchar(255) DEFAULT NULL,
  `sales_locations_en` varchar(255) DEFAULT NULL,
  `selling_points` text,
  `selling_points_en` text,
  `payment_terms` varchar(500) DEFAULT NULL,
  `moq_quantity` int unsigned DEFAULT NULL,
  `moq_unit` varchar(50) DEFAULT NULL,
  `thumbnail_url` varchar(500) DEFAULT NULL,
  `is_featured` tinyint(1) NOT NULL DEFAULT '0',
  `status` enum('DRAFT','ACTIVE','INACTIVE','OUT_OF_STOCK') NOT NULL DEFAULT 'DRAFT',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_products_sku` (`sku`),
  UNIQUE KEY `uq_products_slug` (`slug`),
  KEY `fk_products_created_by` (`created_by`),
  KEY `fk_products_updated_by` (`updated_by`),
  KEY `idx_products_status_created` (`status`,`created_at`),
  KEY `idx_products_featured` (`is_featured`,`status`),
  KEY `idx_products_volume` (`volume_ml`),
  KEY `idx_products_name` (`name`),
  FULLTEXT KEY `ft_products_search` (`name`,`name_en`,`short_description`,`short_description_en`,`description`,`description_en`),
  CONSTRAINT `fk_products_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_products_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_products_moq` CHECK (((`moq_quantity` is null) or (`moq_quantity` > 0))),
  CONSTRAINT `chk_products_shelf_life` CHECK (((`shelf_life_months` is null) or (`shelf_life_months` > 0))),
  CONSTRAINT `chk_products_volume` CHECK (((`volume_ml` is null) or (`volume_ml` > 0)))
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'CGF-COC-490-001','Nước Dừa 490ml','Coconut Drink 490ml','coconut-490ml','Nước dừa tự nhiên đóng chai/lon 490ml thanh mát.','Refreshing natural coconut drink 490ml.','<h2>Tổng Quan Dòng Sản Phẩm</h2><p>Châu Giang Food phát triển dòng nước dừa đóng chai/lon 490ml từ nguồn dừa tươi chọn lọc, giữ vị thanh mát tự nhiên và giàu chất điện giải.</p><h3>1. Hương Vị &amp; Trải Nghiệm</h3><p>Vị ngọt thanh dịu tự nhiên, dễ uống lạnh, phù hợp cho nhu cầu giải khát hằng ngày và phân phối đa kênh.</p><h3>2. Quy Cách &amp; Tiêu Chuẩn</h3><p>Đóng thùng 24 chai/lon, hạn sử dụng 18 tháng, đáp ứng yêu cầu phân phối nội địa và xuất khẩu.</p><h2>Giải Pháp Gia Công OEM / ODM</h2><p>Hỗ trợ tùy chỉnh công thức, độ ngọt, hương vị trái cây, thiết kế bao bì nhãn riêng và sản xuất theo MOQ linh hoạt.</p><h3>1. Tùy Chỉnh Công Thức &amp; Bao Bì</h3><p>Điều chỉnh công thức theo khẩu vị từng thị trường và thiết kế nhận diện thương hiệu đồng bộ.</p><h3>2. Quy Trình Sản Xuất &amp; Xuất Khẩu</h3><p>Kiểm soát chất lượng xuyên suốt từ nguyên liệu đến đóng gói và hỗ trợ chứng từ xuất khẩu.</p>','<h2>Product Overview</h2><p>Chau Giang Food crafts the 490ml coconut beverage line from selected fresh coconuts, preserving natural hydration and clean tropical sweetness.</p><h3>1. Flavor &amp; Drinking Experience</h3><p>Crisp, naturally refreshing taste served chilled for everyday hydration across retail and foodservice channels.</p><h3>2. Packaging &amp; Standards</h3><p>Packed 24 units per carton with an 18-month shelf life, built for both domestic distribution and export.</p><h2>OEM / ODM Private Label Solutions</h2><p>Flexible support from flavor and sweetness tuning to custom packaging and private label manufacturing.</p><h3>1. Formula &amp; Packaging Customization</h3><p>Tailor taste profiles for target markets and align packaging design with your brand identity.</p><h3>2. Production &amp; Export Support</h3><p>Consistent quality checks across production runs along with export documentation support.</p>','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa tươi, đường mía tự nhiên.','Fresh coconut water, natural cane sugar.',490,'24 chai / thùng carton',NULL,'Việt Nam',NULL,18,'Nội địa & Xuất khẩu',NULL,'Giàu điện giải tự nhiên; hỗ trợ OEM/ODM.','Rich in natural electrolytes; OEM/ODM supported.','T/T 30/70',500,NULL,'/uploads/products/coconut 490ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:12','2026-12-14 13:06:12');
INSERT INTO `products` VALUES (2,'CGF-COC-490-002','Nước Dừa Thạch Dừa 490ml','Coconut Drink with Nata de Coco 490ml','coconut-490ml-nd','Nước dừa kèm thạch dừa giòn mát 490ml.','Coconut drink with chewy nata de coco 490ml.','Kết hợp nước dừa thanh mát và thạch dừa giòn dai tự nhiên.','Combines refreshing coconut water with chewy nata de coco.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, thạch dừa, đường mía.','Coconut water, nata de coco, cane sugar.',490,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Thạch dừa giòn ngon; hỗ trợ OEM/ODM.','Crunchy nata de coco; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut 490ml nđ.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:14','2026-12-14 13:06:14');
INSERT INTO `products` VALUES (3,'CGF-COC-330-003','Nước Dừa Vị Sô-cô-la 330ml','Coconut Chocolate 330ml','coconut-chocolate','Thức uống dừa vị sô-cô-la đậm đà 330ml.','Rich chocolate coconut drink 330ml.','Hòa quyện vị dừa béo nhẹ cùng hương sô-cô-la thơm ngon.','Blends creamy coconut with smooth chocolate flavor.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước cốt dừa, bột cacao, đường.','Coconut milk, cocoa powder, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Hương vị mới lạ; hỗ trợ OEM/ODM.','Unique flavor profile; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut chocolate.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:15','2026-12-14 13:06:15');
INSERT INTO `products` VALUES (4,'CGF-COC-490-004','Nước Dừa Vị Sô-cô-la 490ml','Coconut Chocolate 490ml','coconut-choco490','Thức uống dừa vị sô-cô-la dung tích lớn 490ml.','Coconut chocolate drink 490ml bottle.','Phiên bản 490ml tiện lợi cho nhu cầu giải khát suốt ngày dài.','Convenient 490ml format for all-day refreshment.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước cốt dừa, bột cacao, đường.','Coconut milk, cocoa powder, sugar.',490,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Dung tích 490ml tiết kiệm; hỗ trợ OEM/ODM.','Value 490ml size; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut choco490.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:15','2026-12-14 13:06:15');
INSERT INTO `products` VALUES (5,'CGF-COC-330-005','Nước Dừa Vị Xoài 330ml','Coconut Mango 330ml','coconut-mango','Nước dừa kết hợp hương xoài nhiệt đới 330ml.','Tropical mango coconut drink 330ml.','Vị dừa thanh mát hòa quyện nước ép xoài thơm dịu.','Refreshing coconut paired with fragrant mango juice.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, nước ép xoài, đường.','Coconut water, mango juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Hương xoài nhiệt đới tự nhiên; hỗ trợ OEM/ODM.','Natural tropical mango aroma; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut mango.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:15','2026-12-14 13:06:15');
INSERT INTO `products` VALUES (6,'CGF-COC-330-006','Nước Dừa Vị Matcha 330ml','Coconut Matcha 330ml','coconut-matcha','Thức uống dừa kết hợp trà xanh matcha 330ml.','Coconut drink blended with green tea matcha 330ml.','Vị matcha thanh chát nhẹ cân bằng cùng nước dừa dịu ngọt.','Subtle matcha notes balanced with naturally sweet coconut.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, bột trà xanh matcha, đường.','Coconut drink, matcha green tea powder, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Xu hướng matcha dừa hiện đại; hỗ trợ OEM/ODM.','Modern coconut-matcha blend; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut matcha.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:17','2026-12-14 13:06:17');
INSERT INTO `products` VALUES (7,'CGF-COC-490-007','Nước Dừa Vị Matcha 490ml','Coconut Matcha 490ml','coconut-matcha490','Thức uống dừa vị matcha dung tích 490ml.','Coconut matcha drink 490ml.','Sự kết hợp hài hòa giữa nước dừa và matcha trong chai 490ml.','Harmonious blend of coconut and matcha in a 490ml pack.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, bột trà xanh matcha, đường.','Coconut drink, matcha green tea powder, sugar.',490,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Dung tích 490ml; hỗ trợ OEM/ODM.','490ml pack; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut matcha490.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:18','2026-12-14 13:06:18');
INSERT INTO `products` VALUES (8,'CGF-COC-330-008','Nước Dừa Chanh Dây 330ml','Coconut Passionfruit 330ml','coconut-passionfruit','Nước dừa chanh dây chua ngọt thanh mát 330ml.','Tangy-sweet passionfruit coconut drink 330ml.','Chanh dây thơm nồng kết hợp nước dừa giải nhiệt cực đã.','Aromatic passionfruit combined with cooling coconut water.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, nước ép chanh dây, đường.','Coconut water, passionfruit juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Chua ngọt hài hòa; hỗ trợ OEM/ODM.','Balanced tangy-sweet taste; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut passionfruit.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:18','2026-12-14 13:06:18');
INSERT INTO `products` VALUES (9,'CGF-COC-330-009','Nước Dừa Vị Dứa 330ml','Coconut Pineapple 330ml','coconut-pineapple','Nước dừa vị dứa (thơm) nhiệt đới 330ml.','Tropical pineapple coconut drink 330ml.','Hương vị Piña Colada nhiệt đới từ nước dừa và nước ép dứa.','Tropical coconut and pineapple flavor combination.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, nước ép dứa, đường.','Coconut water, pineapple juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Hương dứa thơm mát; hỗ trợ OEM/ODM.','Refreshing pineapple aroma; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut pineapple.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:19','2026-12-14 13:06:19');
INSERT INTO `products` VALUES (10,'CGF-COC-330-010','Nước Dừa Hạt Dẻ Cười 330ml','Coconut Pistachio 330ml','coconut-pistachio','Thức uống dừa hương hạt dẻ cười béo bùi 330ml.','Nutty pistachio coconut drink 330ml.','Kết hợp nước cốt dừa dịu nhẹ và hương hạt dẻ cười đặc trưng.','Combines smooth coconut with rich pistachio notes.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước cốt dừa, chiết xuất hạt dẻ cười, đường.','Coconut milk, pistachio extract, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Hương hạt dẻ cười độc đáo; hỗ trợ OEM/ODM.','Distinctive pistachio flavor; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut pistachio.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:19','2026-12-14 13:06:19');
INSERT INTO `products` VALUES (11,'CGF-COC-330-011','Nước Dừa Dưa Hấu 330ml','Coconut Watermelon 330ml','coconut-watermelon','Nước dừa dưa hấu thanh ngọt giải nhiệt 330ml.','Cooling watermelon coconut drink 330ml.','Nước dừa kết hợp nước ép dưa hấu tươi mát cho ngày nắng nóng.','Coconut water blended with refreshing watermelon juice.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa, nước ép dưa hấu, đường.','Coconut water, watermelon juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Giải nhiệt nhanh; hỗ trợ OEM/ODM.','Instant hydration; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/coconut watermelon.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:19','2026-12-14 13:06:19');
INSERT INTO `products` VALUES (12,'CGF-COC-330-012','Nước Dừa Đóng Lon TC 330ml','Coconut Drink TC 330ml','tc','Nước dừa đóng lon dòng TC 330ml.','TC line canned coconut drink 330ml.','Dòng sản phẩm nước dừa tiêu chuẩn xuất khẩu.','Export-standard coconut beverage line.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa tươi, đường mía.','Fresh coconut water, cane sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Quy cách chuẩn xuất khẩu; hỗ trợ OEM/ODM.','Export-ready packaging; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/TC.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:20','2026-12-14 13:06:20');
INSERT INTO `products` VALUES (13,'CGF-COC-330-013','Nước Dừa Đóng Lon TD 330ml','Coconut Drink TD 330ml','td','Nước dừa đóng lon dòng TD 330ml.','TD line canned coconut drink 330ml.','Dòng sản phẩm nước dừa thanh mát phục vụ phân phối sỉ và xuất khẩu.','Refreshing coconut drink for wholesale and export.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa tươi, đường mía.','Fresh coconut water, cane sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Hương vị tự nhiên; hỗ trợ OEM/ODM.','Natural flavor; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/TD.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:20','2026-12-14 13:06:20');
INSERT INTO `products` VALUES (14,'CGF-COC-330-014','Nước Dừa Đóng Lon TXM 330ml','Coconut Drink TXM 330ml','txm','Nước dừa đóng lon dòng TXM 330ml.','TXM line canned coconut drink 330ml.','Nước dừa tươi đóng lon tiện lợi, giữ trọn vị thanh khiết.','Convenient canned coconut water preserving pure taste.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước dừa tươi, đường mía.','Fresh coconut water, cane sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Lon 330ml tiện lợi; hỗ trợ OEM/ODM.','Convenient 330ml can; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/TXM.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:21','2026-12-14 13:06:21');
INSERT INTO `products` VALUES (15,'CGF-SPK-330-015','Nước Trái Cây Có Ga Vị Xoài 330ml','Sparkling Mango 330ml','sparkling-mango','Nước trái cây có ga vị xoài 330ml.','Sparkling mango fruit drink 330ml.','Bọt ga sảng khoái kết hợp hương xoài chín nhiệt đới.','Crisp carbonation paired with ripe tropical mango flavor.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước bão hòa CO2, nước ép xoài, đường.','Carbonated water, mango juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Ga mịn sảng khoái; hỗ trợ OEM/ODM.','Fine refreshing fizz; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Sparkling-mango.png',1,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (16,'CGF-SPK-330-016','Nước Trái Cây Có Ga Vị Chanh Dây 330ml','Sparkling Passionfruit 330ml','sparkling-passionfruit','Nước trái cây có ga vị chanh dây 330ml.','Sparkling passionfruit drink 330ml.','Hương chanh dây chua thanh kết hợp ga mát lạnh.','Tangy passionfruit aroma with chilled carbonation.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước bão hòa CO2, nước ép chanh dây, đường.','Carbonated water, passionfruit juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Vị chanh dây tự nhiên; hỗ trợ OEM/ODM.','Natural passionfruit notes; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Sparkling-passionfruit.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (17,'CGF-SPK-330-017','Nước Trái Cây Có Ga Vị Dứa 330ml','Sparkling Pineapple 330ml','sparkling-pineapple','Nước trái cây có ga vị dứa 330ml.','Sparkling pineapple drink 330ml.','Vị dứa nhiệt đới tươi mát cùng bọt ga sảng khoái.','Fresh tropical pineapple taste with lively carbonation.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước bão hòa CO2, nước ép dứa, đường.','Carbonated water, pineapple juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Sảng khoái tức thì; hỗ trợ OEM/ODM.','Instant refreshment; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Sparkling-pineapple.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (18,'CGF-SPK-330-018','Nước Trái Cây Có Ga Vị Mãng Cầu 330ml','Sparkling Soursop 330ml','sparkling-soursop','Nước trái cây có ga vị mãng cầu xiêm 330ml.','Sparkling soursop drink 330ml.','Hương mãng cầu xiêm đặc trưng miền Nam hòa quyện bọt ga nhẹ.','Signature southern soursop flavor with crisp bubbles.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước bão hòa CO2, nước ép mãng cầu, đường.','Carbonated water, soursop juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Hương mãng cầu độc đáo; hỗ trợ OEM/ODM.','Unique soursop profile; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Sparkling-soursop.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (19,'CGF-SPK-330-019','Nước Trái Cây Có Ga Vị Me 330ml','Sparkling Tamarind 330ml','sparkling-tamarind','Nước trái cây có ga vị me 330ml.','Sparkling tamarind drink 330ml.','Vị me chua ngọt hài hòa kết hợp bọt ga kích thích vị giác.','Balanced sweet-and-sour tamarind with sparkling fizz.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước bão hòa CO2, chiết xuất me, đường.','Carbonated water, tamarind extract, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Chua ngọt kích thích vị giác; hỗ trợ OEM/ODM.','Zesty sweet-sour taste; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Sparkling-tamarind.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (20,'CGF-SPK-330-020','Nước Trái Cây Có Ga Vị Dưa Hấu 330ml','Sparkling Watermelon 330ml','sparkling-watermelon','Nước trái cây có ga vị dưa hấu 330ml.','Sparkling watermelon drink 330ml.','Hương dưa hấu thanh mát kết hợp ga nhẹ giải khát mùa hè.','Refreshing watermelon notes with light carbonation.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước bão hòa CO2, nước ép dưa hấu, đường.','Carbonated water, watermelon juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Giải nhiệt sảng khoái; hỗ trợ OEM/ODM.','Cooling fizz; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Sparkling-watermelon.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (21,'CGF-FJU-500-021','Nước Ép Dâu Chai PET 500ml','Strawberry Juice PET 500ml','dau-pet-bottle-500ml','Nước ép dâu chai PET 500ml thơm ngọt tự nhiên.','Strawberry juice in 500ml PET bottle.','Nước ép dâu tây thanh ngọt đóng chai PET 500ml tiện lợi.','Sweet strawberry juice packed in a convenient 500ml PET bottle.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, nước ép dâu cô đặc, đường.','Water, concentrated strawberry juice, sugar.',500,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Chai PET 500ml tiện mang theo; hỗ trợ OEM/ODM.','Convenient 500ml PET bottle; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/dau Pet bottle 500ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (22,'CGF-FJU-500-022','Nước Ép Dưa Hấu Chai PET 500ml','Watermelon Juice PET 500ml','dua-hau-pet-bottle-500ml','Nước ép dưa hấu chai PET 500ml thanh mát.','Watermelon juice in 500ml PET bottle.','Giữ trọn hương vị dưa hấu tươi mát trong chai PET 500ml.','Preserves fresh watermelon taste in a 500ml PET bottle.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, nước ép dưa hấu cô đặc, đường.','Water, concentrated watermelon juice, sugar.',500,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Giải nhiệt hiệu quả; hỗ trợ OEM/ODM.','Great daily hydration; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/dua hau Pet bottle 500ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (23,'CGF-FJU-500-023','Nước Ép Chanh Dây Chai PET 500ml','Passionfruit Juice PET 500ml','passion-pet-bottle-500ml','Nước ép chanh dây chai PET 500ml chua ngọt dịu nhẹ.','Passionfruit juice in 500ml PET bottle.','Thức uống chanh dây thơm mát đóng chai PET 500ml.','Refreshing passionfruit drink in a 500ml PET bottle.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, nước ép chanh dây cô đặc, đường.','Water, concentrated passionfruit juice, sugar.',500,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Giàu vitamin C; hỗ trợ OEM/ODM.','Rich in vitamin C; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/Passion Pet bottle 500ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (24,'CGF-ALO-500-024','Nước Nha Đam Nguyên Miếng 500ml','Aloe Vera Drink 500ml','aloe-pet-bottle-500ml','Nước nha đam nguyên miếng chai PET 500ml.','Aloe vera drink with real chunks in 500ml PET bottle.','Nước nha đam thanh mát kết hợp thịt nha đam cắt hạt lựu giòn ngon.','Refreshing aloe vera drink with crunchy diced aloe chunks.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, thịt nha đam (20%), đường.','Water, aloe vera chunks (20%), sugar.',500,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Thịt nha đam giòn tự nhiên; hỗ trợ OEM/ODM.','Naturally crunchy aloe chunks; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/aloe Pet bottle 500ml.png',1,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (25,'CGF-MLK-330-025','Thức Uống Sữa Tiệt Trùng 330ml','Milk Drink 330ml','milk-drink-2','Thức uống sữa đóng lon 330ml béo nhẹ thơm ngon.','Smooth ready-to-drink milk beverage 330ml.','Thức uống sữa tiệt trùng đóng lon tiện lợi cho mọi lứa tuổi.','Convenient sterilized canned milk beverage for all ages.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, sữa bột, đường, chất ổn định.','Water, milk powder, sugar, stabilizer.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',15,'Nội địa & Xuất khẩu','Domestic & Export','Vị sữa êm dịu; hỗ trợ OEM/ODM.','Mild creamy taste; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/2.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (26,'CGF-ENG-250-026','Nước Tăng Lực Vitamin 250ml','Energy Drink 250ml','energy-drink-6','Nước tăng lực bổ sung năng lượng 250ml.','Revitalizing energy drink 250ml.','Bổ sung taurine và vitamin giúp tỉnh táo, tràn đầy năng lượng.','Formulated with taurine and vitamins for an energy boost.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, đường, taurine, vitamin nhóm B.','Water, sugar, taurine, B vitamins.',250,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Tăng lực nhanh; hỗ trợ OEM/ODM.','Quick vitality boost; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/6.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (27,'CGF-COF-250-027','Cà Phê Sữa Đóng Lon 250ml','Coffee Drink 250ml','coffee-drink-8','Cà phê sữa đóng lon 250ml đậm đà tiện lợi.','Ready-to-drink canned coffee 250ml.','Hương cà phê rang xay hài hòa vị sữa dịu nhẹ, mở lon uống ngay.','Balanced roasted coffee and smooth milk in a ready-to-drink can.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, chiết xuất cà phê, sữa bột, đường.','Water, coffee extract, milk powder, sugar.',250,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',15,'Nội địa & Xuất khẩu','Domestic & Export','Đậm vị cà phê; hỗ trợ OEM/ODM.','Rich coffee aroma; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/8.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (28,'CGF-KMB-330-028','Trà Lên Men Kombucha 330ml','Kombucha 330ml','kombucha-9','Trà lên men Kombucha thanh mát 330ml.','Fermented Kombucha tea drink 330ml.','Thức uống trà lên men chua ngọt cân bằng, dễ uống mỗi ngày.','Balanced tangy-sweet fermented tea beverage for daily refreshment.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, dịch lên men trà kombucha, nước ép trái cây, đường.','Water, kombucha ferment, fruit juice, sugar.',330,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Thức uống lên men hiện đại; hỗ trợ OEM/ODM.','Modern fermented tea; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/9.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (29,'CGF-BND-240-029','Nước Yến Chưng Đường Phèn 240ml','Bird Nest Drink 240ml','bird-nest-drink-10','Nước yến chưng thanh đạm 240ml.','Nourishing bird nest drink 240ml.','Thức uống yến chưng bồi bổ sức khỏe, đóng gói sang trọng tiện dụng.','Nourishing bird nest beverage in neat, convenient packaging.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, tổ yến chưng, đường phèn.','Water, cooked bird nest, rock sugar.',240,'24 lon / thùng carton','24 cans / carton','Việt Nam','Vietnam',18,'Nội địa & Xuất khẩu','Domestic & Export','Phù hợp biếu tặng & chăm sóc sức khỏe; hỗ trợ OEM/ODM.','Ideal for gifting & wellness; OEM/ODM supported.','T/T 30/70',400,'CARTON','/uploads/products/10.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `products` VALUES (30,'CGF-CBS-290-030','Nước Hạt Chia & Hạt É 290ml','Chia and Basil Seed Drink 290ml','chia-basil-seed-11','Nước hạt chia và hạt é thanh mát 290ml.','Refreshing chia and basil seed drink 290ml.','Kết hợp hạt chia và hạt é giàu chất xơ, giải nhiệt hiệu quả.','Combines dietary-fiber-rich chia and basil seeds for cooling hydration.','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang','Nước, hạt chia, hạt é, đường, hương trái cây.','Water, chia seeds, basil seeds, sugar, fruit flavor.',290,'24 chai / thùng carton','24 bottles / carton','Việt Nam','Vietnam',12,'Nội địa & Xuất khẩu','Domestic & Export','Giàu chất xơ tự nhiên; hỗ trợ OEM/ODM.','Rich in natural fiber; OEM/ODM supported.','T/T 30/70',500,'CARTON','/uploads/products/11.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 10:12:44','2026-12-14 10:12:44');
INSERT INTO `products` VALUES (31,'CGF-COC-490-015','Nước dừa nguyên chất 490ml trong chai nhựa PET','Pure Coconut Water 490ml PET Bottle','pet-bottle',NULL,NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/7baf68d2-bed1-41d8-96fd-e9bf6a657458.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:08:29','2026-12-14 14:01:43',NULL);
INSERT INTO `products` VALUES (32,'CGF-COC-490-016','Nước dừa nguyên chất 490ml, lon nhôm.','Pure Coconut Water 490ml Aluminium Can','Aluminium Can',NULL,NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/d8f088c5-4db0-4c04-b42d-5871382744d4.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:15:18','2026-12-14 13:20:30',NULL);
INSERT INTO `products` VALUES (33,'CGF-COC-490-017','Nước dừa vị hạt dẻ cười, lon 490ml','Coconut Water with Pistachio 490mll Can','aluminium-can',NULL,NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/c96efc0d-5664-4fdf-b805-c612ff5f1eb5.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:26:44','2026-12-14 13:26:44',NULL);
INSERT INTO `products` VALUES (34,'CGF-COC-490-018','Nước dừa vị trà xanh Matcha, lon 490ml','Coconut Water with Matcha 490ml Can','nuoc-dua-vi-tra-xanh-matcha-lon-490ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/ba835652-7da6-49d9-8117-298dead611ef.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:28:51','2026-12-14 13:28:51',NULL);
INSERT INTO `products` VALUES (35,'CGF-COC-490-019','Nước Dừa Vị Socola, lon 490ml','Coconut Water with Chocolate 490ml Can','nuoc-dua-vi-socola-lon-490ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/36ab64f2-7edc-49f4-b4a4-d7a4521854b3.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:32:28','2026-12-14 13:32:28',NULL);
INSERT INTO `products` VALUES (36,'CGF-COC-320-020','Nước Dừa Có Thịt, lon 320ml','Coconut Water withPulp 320ml Can','nuoc-dua-co-thit-lon-320ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,320,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/d812ff1d-6001-4501-944e-9b0824887ff8.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:34:52','2026-12-14 13:56:35',NULL);
INSERT INTO `products` VALUES (37,'CGF-COC-325-021','Nước Dừa Có Thịt, lon 325ml','Coconut Water with Pulp 325ml Can','nuoc-dua-co-thit-lon-325ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,325,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/379400c3-966e-4fd3-877a-815e495a8892.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:37:42','2026-12-14 13:56:46',NULL);
INSERT INTO `products` VALUES (38,'CGF-COC-330-022','Nước Dừa Vị Dứa, Lon 330ml','Coconut Water with Pineapple 330ml Can','nuoc-dua-vi-dua-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/a2d49c1c-a993-4660-850e-b3e37825e57e.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:39:56','2026-12-14 13:57:00',NULL);
INSERT INTO `products` VALUES (39,'CGF-COC-330-023','Nước Dừa Vị Xoài 330ml','Coconut Water with Mango 330ml Can','nuoc-dua-vi-xoai-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/3241139e-a23a-4138-baa6-2c90645ef99d.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:41:32','2026-12-14 13:57:07',NULL);
INSERT INTO `products` VALUES (40,'CGF-COC-330-024','Nước Dừa Vị Chanh Dây, Lon 330ml','Coconut Water with Passionfruit 330ml Can','nuoc-dua-vi-chanh-day-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/e2ae4a3b-4a28-42dc-a3d7-797d70a4c706.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:43:19','2026-12-14 13:57:13',NULL);
INSERT INTO `products` VALUES (41,'CGF-COC-330-025','Nước Dừa Có Ga, Lon nhôm 320ml','Sparkling Coconut Water 320ml Aluminium Can','nuoc-dua-co-ga-lon-nhom-320ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,320,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/fbc49135-9932-47a6-8f43-75f92beed3f6.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:47:22','2026-12-14 13:57:18',NULL);
INSERT INTO `products` VALUES (42,'CGF-COC-330-026','Nước Dừa Có Ga Vị Vải, Lon 330ml','Sparkling Coconut Waterwith Lychee 330ml Can','nuoc-dua-co-ga-vi-vai-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/39a33e70-a167-4936-862a-f44011f62c81.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:50:29','2026-12-14 13:57:23',NULL);
INSERT INTO `products` VALUES (43,'CGF-COC-330-027','Nước Dừa Có Ga Vị Việt Quất, Lon 330ml','Sparkling Coconut Waterwith Blueberry 330ml Can','nuoc-dua-co-ga-vi-viet-quat-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/42bf8e7f-74ce-4a5e-a2b9-2ac5337b52e1.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:52:28','2026-12-14 13:57:27',NULL);
INSERT INTO `products` VALUES (44,'CGF-COC-330-028','Nước Dừa Có Ga Vị Dưa Hấu, Lon 330ml','Sparkling Coconut Waterwith Watermelon 330ml Can','nuoc-dua-co-ga-vi-dua-hau-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/b32fdd99-7533-45cf-a778-72bf2a2d1de0.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:54:33','2026-12-14 13:57:33',NULL);
INSERT INTO `products` VALUES (45,'CGF-COC-330-029','Nước Dừa Có Ga Vị Dứa, Lon 330ml','Sparkling Coconut Water with Pineapple 330ml Can','nuoc-dua-co-ga-vi-dua-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/07bf4ee4-d311-4ec3-a7d8-411e57f886ae.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:55:57','2026-12-14 13:57:39',NULL);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recruitment`
--

DROP TABLE IF EXISTS `recruitment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recruitment` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `position_code` varchar(50) NOT NULL,
  `position_name` varchar(255) NOT NULL,
  `position_name_en` varchar(255) DEFAULT NULL,
  `department` varchar(150) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `employment_type` enum('FULL_TIME','PART_TIME','CONTRACT','INTERN') NOT NULL DEFAULT 'FULL_TIME',
  `quantity` int unsigned NOT NULL DEFAULT '1',
  `requirements` longtext NOT NULL,
  `requirements_en` longtext,
  `benefits` longtext NOT NULL,
  `benefits_en` longtext,
  `salary_min` decimal(15,2) DEFAULT NULL,
  `salary_max` decimal(15,2) DEFAULT NULL,
  `deadline` date DEFAULT NULL,
  `status` enum('DRAFT','OPEN','CLOSED') NOT NULL DEFAULT 'DRAFT',
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_recruitment_position_code` (`position_code`),
  KEY `fk_recruitment_created_by` (`created_by`),
  KEY `fk_recruitment_updated_by` (`updated_by`),
  KEY `idx_recruitment_status_deadline` (`status`,`deadline`),
  CONSTRAINT `fk_recruitment_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_recruitment_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `chk_recruitment_salary` CHECK ((((`salary_min` is null) or (`salary_min` >= 0)) and ((`salary_max` is null) or (`salary_max` >= 0)) and ((`salary_min` is null) or (`salary_max` is null) or (`salary_max` >= `salary_min`))))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recruitment`
--

LOCK TABLES `recruitment` WRITE;
/*!40000 ALTER TABLE `recruitment` DISABLE KEYS */;
INSERT INTO `recruitment` VALUES (1,'QC-2026-01','Nhân Viên Kiểm Soát Chất Lượng (QC)','Quality Control (QC) Specialist','Quality Assurance & Control','KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh','FULL_TIME',2,'Tốt nghiệp chuyên ngành Công nghệ thực phẩm hoặc liên quan; cẩn thận, nắm cơ bản về vệ sinh an toàn thực phẩm.','Degree in Food Technology or related field; detail-oriented with basic food safety knowledge.','Lương thỏa thuận theo năng lực, phụ cấp cơm trưa, bảo hiểm đầy đủ theo quy định.','Competitive salary, lunch allowance, full statutory insurance.',10000000.00,14000000.00,'2026-12-31','OPEN',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `recruitment` VALUES (2,'EXP-2026-02','Nhân Viên Xuất Nhập Khẩu & Chứng Từ','Import-Export & Documentation Executive','Supply Chain & Export','TP. Hồ Chí Minh','FULL_TIME',1,'Biết đọc hiểu chứng từ xuất khẩu cơ bản, giao tiếp tiếng Anh ở mức làm việc được, kỹ năng phối hợp tốt.','Familiar with basic export documents, working-level English, strong coordination skills.','Thưởng hiệu quả công việc, môi trường làm việc năng động, cơ hội gắn bó lâu dài.','Performance bonus, collaborative environment, long-term career growth.',12000000.00,16000000.00,'2027-01-15','OPEN',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `recruitment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `recruitment_applications`
--

DROP TABLE IF EXISTS `recruitment_applications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `recruitment_applications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `recruitment_id` bigint unsigned NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `email` varchar(190) NOT NULL,
  `phone` varchar(25) NOT NULL,
  `cover_letter` text,
  `cv_url` varchar(500) DEFAULT NULL,
  `status` enum('NEW','REVIEWING','INTERVIEW','ACCEPTED','REJECTED','WITHDRAWN') NOT NULL DEFAULT 'NEW',
  `internal_note` text,
  `reviewed_by` bigint unsigned DEFAULT NULL,
  `reviewed_at` datetime DEFAULT NULL,
  `applied_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_applications_reviewer` (`reviewed_by`),
  KEY `idx_applications_job_status` (`recruitment_id`,`status`),
  KEY `idx_applications_applied_at` (`applied_at`),
  CONSTRAINT `fk_applications_recruitment` FOREIGN KEY (`recruitment_id`) REFERENCES `recruitment` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_applications_reviewer` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `recruitment_applications`
--

LOCK TABLES `recruitment_applications` WRITE;
/*!40000 ALTER TABLE `recruitment_applications` DISABLE KEYS */;
INSERT INTO `recruitment_applications` VALUES (1,1,'Phạm Minh Anh','minhanh.qc@example.com','0912345678','Em có 1 năm kinh nghiệm kiểm tra cảm quan và hồ sơ lô hàng thực phẩm.','/uploads/cv/pham-minh-anh-cv.pdf','REVIEWING','Hồ sơ phù hợp vị trí QC, hẹn lịch trao đổi.',3,'2026-12-05 10:15:00','2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `recruitment_applications` VALUES (2,2,'Nguyễn Nguyễn Văn','vn14122006@gmail.com','+84909715746','Kinh nghiệm: Mới tốt nghiệp / Dưới 1 năm','8252594a-e1cf-4b44-af32-b6f59077c11e.pdf','REJECTED','',NULL,'2026-12-12 14:18:06','2026-12-12 14:16:58','2026-12-12 14:18:06');
/*!40000 ALTER TABLE `recruitment_applications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `role_id` bigint unsigned NOT NULL,
  `permission_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`permission_id`),
  KEY `fk_role_permissions_permission` (`permission_id`),
  CONSTRAINT `fk_role_permissions_permission` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_role_permissions_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES (1,1);
INSERT INTO `role_permissions` VALUES (2,1);
INSERT INTO `role_permissions` VALUES (3,1);
INSERT INTO `role_permissions` VALUES (1,2);
INSERT INTO `role_permissions` VALUES (2,2);
INSERT INTO `role_permissions` VALUES (1,3);
INSERT INTO `role_permissions` VALUES (1,4);
INSERT INTO `role_permissions` VALUES (1,5);
INSERT INTO `role_permissions` VALUES (1,6);
INSERT INTO `role_permissions` VALUES (1,7);
INSERT INTO `role_permissions` VALUES (2,7);
INSERT INTO `role_permissions` VALUES (3,7);
INSERT INTO `role_permissions` VALUES (1,8);
INSERT INTO `role_permissions` VALUES (2,8);
INSERT INTO `role_permissions` VALUES (3,8);
INSERT INTO `role_permissions` VALUES (1,9);
INSERT INTO `role_permissions` VALUES (2,9);
INSERT INTO `role_permissions` VALUES (3,9);
INSERT INTO `role_permissions` VALUES (1,10);
INSERT INTO `role_permissions` VALUES (2,10);
INSERT INTO `role_permissions` VALUES (1,11);
INSERT INTO `role_permissions` VALUES (2,11);
INSERT INTO `role_permissions` VALUES (3,11);
INSERT INTO `role_permissions` VALUES (1,12);
INSERT INTO `role_permissions` VALUES (2,12);
INSERT INTO `role_permissions` VALUES (3,12);
INSERT INTO `role_permissions` VALUES (1,13);
INSERT INTO `role_permissions` VALUES (2,13);
INSERT INTO `role_permissions` VALUES (3,13);
INSERT INTO `role_permissions` VALUES (1,14);
INSERT INTO `role_permissions` VALUES (2,14);
INSERT INTO `role_permissions` VALUES (3,14);
INSERT INTO `role_permissions` VALUES (1,15);
INSERT INTO `role_permissions` VALUES (2,15);
INSERT INTO `role_permissions` VALUES (3,15);
INSERT INTO `role_permissions` VALUES (1,16);
INSERT INTO `role_permissions` VALUES (2,16);
INSERT INTO `role_permissions` VALUES (1,17);
INSERT INTO `role_permissions` VALUES (2,17);
INSERT INTO `role_permissions` VALUES (1,18);
INSERT INTO `role_permissions` VALUES (2,18);
INSERT INTO `role_permissions` VALUES (1,19);
INSERT INTO `role_permissions` VALUES (2,19);
INSERT INTO `role_permissions` VALUES (1,20);
INSERT INTO `role_permissions` VALUES (2,20);
INSERT INTO `role_permissions` VALUES (3,20);
INSERT INTO `role_permissions` VALUES (1,21);
INSERT INTO `role_permissions` VALUES (2,21);
INSERT INTO `role_permissions` VALUES (1,22);
INSERT INTO `role_permissions` VALUES (2,22);
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_system` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'SUPER_ADMIN','Super Administrator','Toàn quyền quản trị hệ thống',1,'2026-12-12 08:50:31','2026-12-12 08:50:31');
INSERT INTO `roles` VALUES (2,'ADMIN','Administrator','Quản lý các chức năng vận hành được cấp quyền',1,'2026-12-12 08:50:31','2026-12-12 08:50:31');
INSERT INTO `roles` VALUES (3,'EDITOR','Content Editor','Biên tập nội dung website',1,'2026-12-12 08:50:31','2026-12-12 08:50:31');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_images`
--

DROP TABLE IF EXISTS `service_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_images` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `service_id` bigint unsigned NOT NULL,
  `image_url` varchar(500) NOT NULL,
  `alt_text` varchar(255) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_service_images_order` (`service_id`,`sort_order`),
  CONSTRAINT `fk_service_images_service` FOREIGN KEY (`service_id`) REFERENCES `services` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_images`
--

LOCK TABLES `service_images` WRITE;
/*!40000 ALTER TABLE `service_images` DISABLE KEYS */;
INSERT INTO `service_images` VALUES (1,1,'/uploads/services/production-line-1.jpg','Dây chuyền đóng gói tại nhà máy',1);
/*!40000 ALTER TABLE `service_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `services`
--

DROP TABLE IF EXISTS `services`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `services` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `title_en` varchar(255) DEFAULT NULL,
  `slug` varchar(255) NOT NULL,
  `short_description` text,
  `short_description_en` text,
  `content` longtext,
  `content_en` longtext,
  `thumbnail_url` varchar(500) DEFAULT NULL,
  `status` enum('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
  `sort_order` int NOT NULL DEFAULT '0',
  `published_at` datetime DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_services_slug` (`slug`),
  KEY `fk_services_created_by` (`created_by`),
  KEY `fk_services_updated_by` (`updated_by`),
  KEY `idx_services_status_published` (`status`,`published_at`),
  CONSTRAINT `fk_services_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_services_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `services`
--

LOCK TABLES `services` WRITE;
/*!40000 ALTER TABLE `services` DISABLE KEYS */;
INSERT INTO `services` VALUES (1,'Gia Công Thực Phẩm & Đồ Uống OEM / ODM','OEM / ODM Food & Beverage Manufacturing','gia-cong-thuc-pham-do-uong-oem-odm','Đồng hành cùng doanh nghiệp từ ý tưởng hương vị, thiết kế bao bì đến sản xuất hàng loạt.','Supporting partner brands from flavor concept and packaging design to full-scale production.','Châu Giang Food cung cấp giải pháp sản xuất trọn gói theo tiêu chuẩn an toàn thực phẩm, hỗ trợ linh hoạt theo nhu cầu thị trường nội địa và xuất khẩu.','Chau Giang Food provides end-to-end manufacturing solutions under food safety standards for domestic and export markets.','/uploads/services/oem-odm-service.jpg','PUBLISHED',1,'2026-11-15 09:00:00',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `services` VALUES (2,'Cung Ứng & Xuất Khẩu Hàng Tiêu Dùng','FMCG Supply & Export Distribution','cung-ung-xuat-khau-hang-tieu-dung','Đáp ứng chứng từ, quy cách đóng gói và lịch giao hàng ổn định cho nhà phân phối.','Reliable documentation, export packaging, and delivery schedules for distributors.','Hỗ trợ chuẩn bị hồ sơ chất lượng, đóng container tiêu chuẩn và điều phối giao hàng đúng tiến độ cho đối tác.','Supports quality documentation, standard container loading, and on-time delivery coordination for partners.','/uploads/services/export-service.jpg','PUBLISHED',2,'2026-11-20 10:00:00',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `services` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_banners`
--

DROP TABLE IF EXISTS `site_banners`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_banners` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `placement` varchar(80) NOT NULL DEFAULT 'HOME_HERO',
  `tag` varchar(100) DEFAULT NULL,
  `tag_en` varchar(100) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `title_en` varchar(255) DEFAULT NULL,
  `description` text,
  `description_en` text,
  `image_url` varchar(500) NOT NULL,
  `mobile_image_url` varchar(500) DEFAULT NULL,
  `button_text` varchar(100) DEFAULT NULL,
  `button_text_en` varchar(100) DEFAULT NULL,
  `button_url` varchar(500) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `start_at` datetime DEFAULT NULL,
  `end_at` datetime DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_site_banners_updater` (`updated_by`),
  KEY `idx_site_banners_placement_active` (`placement`,`is_active`,`sort_order`),
  CONSTRAINT `fk_site_banners_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_banners`
--

LOCK TABLES `site_banners` WRITE;
/*!40000 ALTER TABLE `site_banners` DISABLE KEYS */;
INSERT INTO `site_banners` VALUES (1,'HOME_HERO','CHÂU GIANG BEVERAGE','CHAU GIANG BEVERAGE','Hương Vị Nhiệt Đới Trong Từng Giọt','Tropical Vibes in Every Sip','Nhà sản xuất nước dừa, nước ép trái cây và đối tác gia công OEM/ODM uy tín tại Việt Nam.','Trusted coconut water, fruit juice manufacturer & OEM/ODM private label partner in Vietnam.','/uploads/banners/hero-banner-1.jpg',NULL,'Khám phá sản phẩm','Explore Products','/products',1,1,NULL,NULL,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
INSERT INTO `site_banners` VALUES (2,'NEWS_HERO','TIN TỨC & SỰ KIỆN','NEWS & EVENTS','Cập Nhật Hoạt Động & Triển Lãm Quốc Tế','Latest Updates & International Exhibitions','Theo dõi hành trình vươn ra thị trường toàn cầu của Châu Giang Food.','Follow Chau Giang Food on our journey to global markets.','/uploads/banners/news-banner-1.jpg',NULL,'Xem bài viết','Read Articles','/news',1,1,NULL,NULL,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `site_banners` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_contents`
--

DROP TABLE IF EXISTS `site_contents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_contents` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `section_key` varchar(100) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `title_en` varchar(255) DEFAULT NULL,
  `subtitle` text,
  `subtitle_en` text,
  `content` longtext,
  `content_en` longtext,
  `media_url` varchar(500) DEFAULT NULL,
  `button_text` varchar(100) DEFAULT NULL,
  `button_text_en` varchar(100) DEFAULT NULL,
  `button_url` varchar(500) DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_site_contents_section_key` (`section_key`),
  KEY `fk_site_contents_updater` (`updated_by`),
  KEY `idx_site_contents_active_sort` (`is_active`,`sort_order`),
  CONSTRAINT `fk_site_contents_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_contents`
--

LOCK TABLES `site_contents` WRITE;
/*!40000 ALTER TABLE `site_contents` DISABLE KEYS */;
INSERT INTO `site_contents` VALUES (1,'home_about','Về Châu Giang Food','About Chau Giang Food','Uy tín - Chất lượng - Đồng hành phát triển','Trust - Quality - Sustainable Partnership','Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang tập trung phát triển các dòng sản phẩm đồ uống và thực phẩm đáp ứng tiêu chuẩn chất lượng cao.','Chau Giang Food Processing Trade Co., Ltd focuses on developing beverage and food products that meet high quality standards.','/uploads/sections/about-us.jpg','Tìm hiểu thêm','Learn More','/about',1,1,3,'2026-12-12 13:07:16','2026-12-12 13:07:16');
/*!40000 ALTER TABLE `site_contents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `site_settings`
--

DROP TABLE IF EXISTS `site_settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `site_settings` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text,
  `setting_type` enum('TEXT','NUMBER','BOOLEAN','JSON','URL') NOT NULL DEFAULT 'TEXT',
  `description` varchar(255) DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_site_settings_key` (`setting_key`),
  KEY `fk_site_settings_updater` (`updated_by`),
  CONSTRAINT `fk_site_settings_updater` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `site_settings`
--

LOCK TABLES `site_settings` WRITE;
/*!40000 ALTER TABLE `site_settings` DISABLE KEYS */;
INSERT INTO `site_settings` VALUES (1,'contact_email','chaugiangfood@gmail.com','TEXT','Email liên hệ',3,'2026-12-12 13:07:16');
INSERT INTO `site_settings` VALUES (2,'contact_phone','+(84) 903 722 771','TEXT','Số điện thoại liên hệ',3,'2026-12-12 13:07:16');
INSERT INTO `site_settings` VALUES (3,'contact_address','KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh','TEXT','Địa chỉ công ty',3,'2026-12-12 13:07:16');
INSERT INTO `site_settings` VALUES (4,'website_url','https://chaugiangfood.com','URL','Website chính thức',3,'2026-12-12 13:07:16');
/*!40000 ALTER TABLE `site_settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_roles`
--

DROP TABLE IF EXISTS `user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_roles` (
  `user_id` bigint unsigned NOT NULL,
  `role_id` bigint unsigned NOT NULL,
  `assigned_by` bigint unsigned DEFAULT NULL,
  `assigned_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `fk_user_roles_role` (`role_id`),
  KEY `fk_user_roles_assigner` (`assigned_by`),
  CONSTRAINT `fk_user_roles_assigner` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_user_roles_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_user_roles_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_roles`
--

LOCK TABLES `user_roles` WRITE;
/*!40000 ALTER TABLE `user_roles` DISABLE KEYS */;
INSERT INTO `user_roles` VALUES (1,1,1,'2026-12-12 13:07:16');
INSERT INTO `user_roles` VALUES (2,2,1,'2026-12-12 13:07:16');
INSERT INTO `user_roles` VALUES (3,2,1,'2026-12-12 13:07:16');
INSERT INTO `user_roles` VALUES (4,3,3,'2026-12-12 13:07:16');
/*!40000 ALTER TABLE `user_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `full_name` varchar(255) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `phone` varchar(25) DEFAULT NULL,
  `position` varchar(150) DEFAULT NULL,
  `avatar_url` varchar(500) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `must_change_password` tinyint(1) NOT NULL DEFAULT '1',
  `last_login_at` datetime DEFAULT NULL,
  `created_by` bigint unsigned DEFAULT NULL,
  `updated_by` bigint unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `fk_users_created_by` (`created_by`),
  KEY `fk_users_updated_by` (`updated_by`),
  KEY `idx_users_active` (`is_active`),
  KEY `idx_users_deleted_at` (`deleted_at`),
  CONSTRAINT `fk_users_created_by` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_users_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Nguyễn Văn Quản Trị','superadmin@chaugiangfood.com','$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW','0903722771','System Administrator','/uploads/avatars/super-admin.jpg',1,1,NULL,NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `users` VALUES (2,'Nguyễn Văn Nguyễn','Vn14122006@gmail.com','$2b$12$Jkyt4NxzwbtjoA/9uJooKO7skQ4/51LqEfQBTixHc1Ud1DlvKNJxK','0903722771','System Administrator','/uploads/avatars/super-admin.jpg',1,1,'2026-12-14 12:50:03',NULL,NULL,'2026-12-12 13:07:16','2026-12-14 12:50:03',NULL);
INSERT INTO `users` VALUES (3,'Trần Minh Khoa','admin@chaugiangfood.com','$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW','0353960786','Operations & Export Manager','/uploads/avatars/admin-khoa.jpg',1,1,NULL,NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
INSERT INTO `users` VALUES (4,'Lê Thu Thảo','editor@chaugiangfood.com','$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW','0908112233','Content & Marketing Editor','/uploads/avatars/editor-thao.jpg',1,1,NULL,NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'chaugiang_food'
--

--
-- Dumping routines for database 'chaugiang_food'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-14 16:59:20
