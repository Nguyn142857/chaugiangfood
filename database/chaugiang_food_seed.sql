-- ============================================================
-- SEED DATA: chaugiang_food (v3 — compatible with multilingual schema)
-- Nguồn: 17 file dump cũ + schema mới (VI/EN/ZH)
-- Lưu ý: cột *_zh = NULL (dump cũ không có dữ liệu)
-- ============================================================

USE chaugiang_food;
SET NAMES utf8mb4;
SET @OLD_FOREIGN_KEY_CHECKS = @@FOREIGN_KEY_CHECKS;
SET FOREIGN_KEY_CHECKS = 0;
SET @OLD_UNIQUE_CHECKS = @@UNIQUE_CHECKS;
SET UNIQUE_CHECKS = 0;
SET @OLD_SQL_MODE = @@SQL_MODE;
SET SQL_MODE = 'NO_AUTO_VALUE_ON_ZERO';
SET @OLD_SQL_NOTES = @@SQL_NOTES;
SET SQL_NOTES = 0;

-- ------------------------------------------------------------
-- 1. users
-- ------------------------------------------------------------
INSERT INTO `users`
(`id`,`full_name`,`email`,`password_hash`,`phone`,`position`,`avatar_url`,`is_active`,`must_change_password`,`last_login_at`,`created_by`,`updated_by`,`created_at`,`updated_at`,`deleted_at`)
VALUES
(1,'Nguyễn Văn Quản Trị','superadmin@chaugiangfood.com','$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW','0903722771','System Administrator','/uploads/avatars/super-admin.jpg',1,1,NULL,NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(2,'Nguyễn Văn Nguyễn','vn14122006@gmail.com','$2b$12$Jkyt4NxzwbtjoA/9uJooKO7skQ4/51LqEfQBTixHc1Ud1DlvKNJxK','0903722771','System Administrator','/uploads/avatars/super-admin.jpg',1,1,'2026-12-18 12:41:44',NULL,NULL,'2026-12-12 13:07:16','2026-12-18 12:41:44',NULL),
(3,'Trần Minh Khoa','admin@chaugiangfood.com','$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW','0353960786','Operations & Export Manager','/uploads/avatars/admin-khoa.jpg',1,1,NULL,NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(4,'Lê Thu Thảo','editor@chaugiangfood.com','$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW','0908112233','Content & Marketing Editor','/uploads/avatars/editor-thao.jpg',1,1,NULL,NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL)
ON DUPLICATE KEY UPDATE `full_name`=VALUES(`full_name`);

-- ------------------------------------------------------------
-- 2. user_roles (schema mới có bảng này — dump cũ không có)
-- Suy luận: user 1 = SUPER_ADMIN, 2 = ADMIN, 3 = ADMIN, 4 = EDITOR
-- ------------------------------------------------------------
INSERT INTO `user_roles` (`user_id`,`role_id`,`assigned_by`,`assigned_at`) VALUES
(1,1,NULL,'2026-12-12 13:07:16'),
(2,1,NULL,'2026-12-12 13:07:16'),
(3,2,NULL,'2026-12-12 13:07:16'),
(4,3,NULL,'2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `assigned_at`=VALUES(`assigned_at`);

-- ------------------------------------------------------------
-- 3. categories (schema mới có name_zh/description_zh = NULL)
-- ------------------------------------------------------------
INSERT INTO `categories`
(`id`,`name`,`name_en`,`name_zh`,`slug`,`description`,`description_en`,`description_zh`,`image_url`,`sort_order`,`is_active`,`created_by`,`updated_by`,`created_at`,`updated_at`)
VALUES
(1,'Nước Dừa','Coconut Drink',NULL,'coconut-drink','Các dòng thức uống từ dừa tự nhiên thanh mát, giàu điện giải.','Refreshing natural coconut beverages rich in electrolytes.',NULL,'/uploads/categories/3387d7da-31ac-466f-98f6-2b2ca109ce1d.jpg',0,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:28:16'),
(2,'Nước Trái cây Có Ga','Sparkling fruit Drink',NULL,'sparkling-fruit -drink','Đồ uống có ga trái cây sảng khoái, hương vị nhiệt đới.','Refreshing fruit sparkling beverages with tropical flavors.',NULL,'/uploads/categories/e26b7cb0-8026-4312-8526-32bb23f0d86f.jpg',1,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:28:38'),
(3,'Nước Ép Trái Cây','Fresh Juice',NULL,'fresh-juice','Nước ép trái cây thơm ngon, giữ trọn hương vị tự nhiên.','Flavorful fruit juices retaining natural fruit taste.',NULL,'/uploads/categories/51307f9a-ba41-4000-b0db-149c12ce9658.jpg',3,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:29:18'),
(4,'Thức Uống Sữa','Milk Drink',NULL,'milk-drink','Thức uống sữa và sữa kết hợp hương vị trái cây, ca cao, vani.','Milk beverages blended with fruit, cocoa, or vanilla flavors.',NULL,'/uploads/categories/0e93be09-89a8-4e36-be6c-a0cffa5552a9.jpg',4,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:29:41'),
(5,'Nước Nha Đam','Aloe Vera',NULL,'aloe-vera','Nước nha đam thanh mát kèm thịt nha đam giòn tự nhiên.','Refreshing aloe vera drinks with natural crisp aloe chunks.',NULL,'/uploads/categories/583cafd8-06df-4fa3-94ab-124b3aadb45c.jpg',5,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:29:50'),
(6,'Nước Tăng Lực','Energy Drink',NULL,'energy-drink','Nước tăng lực bổ sung năng lượng và vitamin cho ngày năng động.','Energy drinks formulated with vitality ingredients and vitamins.',NULL,'/uploads/categories/e516f7a4-12e2-4426-840b-5e2f7b5dc0d1.jpg',6,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:30:16'),
(7,'Cà Phê Đóng Lon','Coffee Drink',NULL,'coffee-drink','Thức uống cà phê đóng lon/chai tiện lợi, đậm đà hương vị.','Convenient ready-to-drink coffee beverages with rich aroma.',NULL,'/uploads/categories/01a4d5e1-b1b0-47a0-9941-7600e5aa1d3e.jpg',7,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:30:23'),
(8,'Trà Lên Men Kombucha','Kombucha',NULL,'kombucha','Trà lên men kombucha chua ngọt cân bằng, thanh mát.','Fermented kombucha tea beverages with a balanced tangy-sweet taste.',NULL,'/uploads/categories/08e446ec-cd70-49b3-aa3a-0be80da8b27b.jpg',8,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:30:35'),
(9,'Nước Yến','Bird Nest Drink',NULL,'bird-nest-drink','Nước yến bồi bổ sức khỏe, chế biến chuẩn quy trình an toàn thực phẩm.','Nourishing bird nest drinks produced under food safety standards.',NULL,'/uploads/categories/08b022c5-a05a-4a26-a4d3-9db82f119387.png',9,1,3,3,'2026-12-12 13:07:16','2026-12-18 09:30:51'),
(14,'Nước Có Ga','Sparkling drink',NULL,'sparkling-drink',NULL,NULL,NULL,'/uploads/categories/c4ab0d00-66f5-4981-8890-26e0bb5cc277.jpg',10,1,NULL,NULL,'2026-12-15 10:23:26','2026-12-18 09:31:19'),
(16,'Nước Trà','TEA Drink',NULL,'TEA-Drink',NULL,NULL,NULL,'/uploads/categories/4aad24d2-d834-4443-a099-9bf090c5f488.jpg',2,1,NULL,NULL,'2026-12-15 12:47:40','2026-12-18 09:28:47'),
(17,'tất cả','All',NULL,'All-product',NULL,NULL,NULL,'/uploads/categories/f587544a-5fe2-4153-bae2-441fc34e1c4f.jpg',11,1,NULL,NULL,'2026-12-15 12:50:23','2026-12-18 09:31:33')
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);

-- ------------------------------------------------------------
-- 4. companies
-- ------------------------------------------------------------
INSERT INTO `companies`
(`id`,`company_name`,`tax_code`,`country`,`website`,`business_type`,`notes`,`created_at`,`updated_at`)
VALUES
(1,'Công Ty TNHH Thương Mại Nam Phương','0312345678','Vietnam','https://namphuongtrade.vn','DISTRIBUTOR','Đối tác phân phối kênh siêu thị và đại lý khu vực miền Nam.','2026-12-12 13:07:16','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `company_name`=VALUES(`company_name`);

-- ------------------------------------------------------------
-- 5. company_certifications
-- ------------------------------------------------------------
INSERT INTO `company_certifications`
(`id`,`cert_code`,`cert_name`,`issued_by`,`certificate_number`,`issued_date`,`valid_until`,`certificate_url`,`notes`,`created_at`)
VALUES
(1,'ISO22000','ISO 22000','Tổ chức chứng nhận được công nhận',NULL,NULL,NULL,NULL,'Chỉ cập nhật khi có hồ sơ chứng nhận thực tế của nhà máy.','2026-12-12 13:07:16'),
(2,'HACCP','HACCP','Tổ chức chứng nhận được công nhận',NULL,NULL,NULL,NULL,'Chỉ cập nhật khi có hồ sơ chứng nhận thực tế của nhà máy.','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `cert_name`=VALUES(`cert_name`);

-- ------------------------------------------------------------
-- 6. company_contacts
-- ------------------------------------------------------------
INSERT INTO `company_contacts`
(`id`,`company_id`,`full_name`,`job_title`,`email`,`phone`,`is_primary`,`created_at`,`updated_at`)
VALUES
(1,1,'Trần Quốc Bảo','Trưởng phòng Thu mua','purchasing@namphuongtrade.vn','0909887766',1,'2026-12-12 13:07:16','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `full_name`=VALUES(`full_name`);

-- ------------------------------------------------------------
-- 7. contact_requests
-- ------------------------------------------------------------
INSERT INTO `contact_requests`
(`id`,`company_id`,`company_contact_id`,`inquiry_type`,`full_name`,`company_name`,`phone`,`email`,`subject`,`support_info`,`source_page`,`status`,`response_note`,`responded_by`,`sent_at`,`responded_at`,`updated_at`)
VALUES
(1,1,1,'OEM_ODM','Trần Quốc Bảo','Công Ty TNHH Thương Mại Nam Phương','0909887766','purchasing@namphuongtrade.vn','Yêu cầu báo giá & MOQ Coconut Drink 490ml','Chúng tôi quan tâm dòng Coconut Drink 490ml và chính sách gia công nhãn riêng cho thị trường miền Nam.','/products/coconut-490ml','ANSWERED','Đã gửi bảng giá tham khảo và liên hệ trao đổi trực tiếp qua điện thoại.',3,'2026-12-12 13:07:16','2026-12-05 15:20:00','2026-12-12 13:07:16'),
(2,NULL,NULL,'WHOLESALE','Đặng Hoàng Phúc',NULL,'0938119922','phuc.dang@example.com','Tư vấn sản phẩm Aloe Vera Drink','Cho mình hỏi quy cách thùng và thời gian giao hàng cho đơn thử nghiệm tại TP.HCM.','/contact','ANSWERED','aa',NULL,'2026-12-12 13:07:16','2026-12-12 13:52:21','2026-12-12 13:52:21'),
(3,NULL,NULL,'WHOLESALE','Nguyễn Nguyễn Văn',NULL,'+84909715746','vn14122006@gmail.com','Wholesale & Bulk Distribution','Inquiry type: Wholesale & Bulk Distribution\n\naaaaa','/contact','UNANSWERED',NULL,NULL,'2026-12-12 13:50:13',NULL,'2026-12-12 13:50:13'),
(4,NULL,NULL,'GENERAL','NGUYỄN DUY KHANG',NULL,'+84909715746','khangdzvcl2310@gmail.com','Other Inquiry','Company / Brand: aa\n\nInquiry type: Other Inquiry\n\nssssssss','/contact','UNANSWERED',NULL,NULL,'2026-12-12 13:50:20',NULL,'2026-12-12 13:50:20'),
(5,NULL,NULL,'WHOLESALE','NGUYỄN DUY KHANG',NULL,'+84909715746','khangdzvcl2310@gmail.com','Wholesale & Bulk Distribution','Company / Brand: ádsa\n\nInquiry type: Wholesale & Bulk Distribution\n\nádsa','/contact','UNANSWERED',NULL,NULL,'2026-12-12 13:52:51',NULL,'2026-12-12 13:52:51'),
(6,NULL,NULL,'OEM_ODM','NGUYỄN DUY KHANG',NULL,'+84909715746','khangdzvcl2310@gmail.com','OEM / ODM Private Label','Company / Brand: aa\n\nInquiry type: OEM / ODM Private Label\n\n12345','/contact','PROCESSING','',NULL,'2026-12-12 14:02:49',NULL,'2026-12-16 13:30:51')
ON DUPLICATE KEY UPDATE `full_name`=VALUES(`full_name`);

-- ------------------------------------------------------------
-- 8. services (schema mới có title_zh, short_description_zh, content_zh)
-- ⚠️ File dump services bị cắt ngang → placeholder
-- ------------------------------------------------------------
INSERT INTO `services`
(`id`,`title`,`title_en`,`title_zh`,`slug`,`short_description`,`short_description_en`,`short_description_zh`,`content`,`content_en`,`content_zh`,`thumbnail_url`,`status`,`sort_order`,`published_at`,`created_by`,`updated_by`,`created_at`,`updated_at`)
VALUES
(1,'Gia Công Thực Phẩm & Đồ Uống OEM / ODM','OEM / ODM Food & Beverage Manufacturing',NULL,'gia-cong-thuc-pham-do-uong-oem-odm','Đồng hành cùng doanh nghiệp từ ý tưởng hương vị, thiết kế bao bì đến sản xuất hàng loạt.','Supporting partner brands from flavor concept and packaging design to full-scale production.',NULL,'Châu Giang Food cung cấp giải pháp sản xuất trọn gói...','Chau Giang Food provides full-service private label manufacturing...',NULL,'/uploads/services/oem-odm.jpg','PUBLISHED',0,'2026-12-12 13:07:16',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `title`=VALUES(`title`);

-- ------------------------------------------------------------
-- 9. service_images
-- ------------------------------------------------------------
INSERT INTO `service_images` (`id`,`service_id`,`image_url`,`alt_text`,`sort_order`)
VALUES
(1,1,'/uploads/services/production-line-1.jpg','Dây chuyền đóng gói tại nhà máy',1)
ON DUPLICATE KEY UPDATE `image_url`=VALUES(`image_url`);

-- ------------------------------------------------------------
-- 10. news_categories (schema mới có name_zh, description_zh)
-- ------------------------------------------------------------
INSERT INTO `news_categories`
(`id`,`name`,`name_en`,`name_zh`,`slug`,`description`,`description_en`,`description_zh`,`sort_order`,`is_active`,`created_at`,`updated_at`)
VALUES
(1,'Tin Tức Công Ty','Company News',NULL,'tin-tuc-cong-ty','Hoạt động sản xuất, nâng cấp dây chuyền và thông báo từ Châu Giang Food.','Production milestones, facility upgrades, and announcements from Chau Giang Food.',NULL,1,1,'2026-12-12 13:07:16','2026-12-12 13:07:16'),
(2,'Sự Kiện & Triển Lãm','Events & Exhibitions',NULL,'su-kien-trien-lam','Các hội chợ ngành thực phẩm, đồ uống và sự kiện kết nối đối tác.','Food and beverage trade shows, exhibitions, and partner networking events.',NULL,2,1,'2026-12-12 13:07:16','2026-12-12 13:07:16'),
(3,'aa','aa',NULL,'aa',NULL,NULL,NULL,3,1,'2026-12-12 15:23:41','2026-12-16 13:58:27')
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);

-- ------------------------------------------------------------
-- 11. news (schema mới có title_zh, summary_zh, content_zh,
--            seo_title_zh, seo_description_zh = NULL)
-- ------------------------------------------------------------
INSERT INTO `news`
(`id`,`news_category_id`,`author_id`,`title`,`title_en`,`title_zh`,`slug`,`summary`,`summary_en`,`summary_zh`,`content`,`content_en`,`content_zh`,`image_url`,`video_url`,`seo_title`,`seo_title_en`,`seo_title_zh`,`seo_description`,`seo_description_en`,`seo_description_zh`,`event_type`,`status`,`is_featured`,`published_at`,`created_by`,`updated_by`,`created_at`,`updated_at`,`deleted_at`)
VALUES
(1,1,4,'Châu Giang Food đẩy mạnh chuẩn hóa quy trình sản xuất đồ uống xuất khẩu','Chau Giang Food Strengthens Export Beverage Production Standards',NULL,'chau-giang-food-day-manh-chuan-hoa-quy-trinh-san-xuat-do-uong-xuat-khau','Tập trung kiểm soát chất lượng nguyên liệu đầu vào và đáp ứng yêu cầu thị trường đối tác.','Focusing on raw material quality control and meeting partner market requirements.',NULL,'Châu Giang Food tiếp tục tối ưu quy trình kiểm soát chất lượng, nâng cao năng lực đáp ứng đơn hàng nội địa và xuất khẩu với tiêu chuẩn minh bạch, ổn định.','Chau Giang Food continues to refine quality control processes and strengthen fulfillment for domestic and export orders with consistent standards.',NULL,'/uploads/news/export-standard.jpg',NULL,'Chuẩn hóa quy trình sản xuất đồ uống xuất khẩu | Châu Giang Food','Strengthening Export Beverage Production Standards | Chau Giang Food',NULL,'Châu Giang Food nâng cao tiêu chuẩn sản xuất nước dừa và đồ uống trái cây phục vụ xuất khẩu quốc tế.','Chau Giang Food enhances coconut and fruit beverage manufacturing standards for global export.',NULL,'NEWS','PUBLISHED',1,'2026-11-25 08:00:00',4,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(2,2,4,'Chương trình kết nối đối tác phân phối thực phẩm & đồ uống cuối năm 2026','Year-End 2026 Food & Beverage Distributor Networking Event',NULL,'chuong-trinh-ket-noi-doi-tac-phan-phoi-thuc-pham-do-uong-cuoi-nam-2026','<p>Gặp gỡ, dùng thử sản phẩm và </p><p>trao đổi chính sách hợp tác phân phối, OEM/ODM.</p>','Meet the team, sample products, and discuss distribution and OEM/ODM partnership terms.',NULL,'<h2><a href="https://youtu.be/lYsEiGUrlJY?si=KEqjWK9ETvLbWXMR" rel="noopener noreferrer" target="_blank" style="color: rgb(230, 0, 0);">Sự kiện dành cho các đơn vị phân phối, bán lẻ và</a></h2><h3> thương hiệu</h3><p> có nhu cầu phát triển</p><h2><span style="color: rgb(230, 0, 0);"> dòng sản phẩm đồ uống</span></h2><p>trái cây và nha đam cho m</p><p>ùa cao điểm.</p>','An event for distributors, retailers, and brands looking to develop fruit and aloe beverage lines for peak season.',NULL,'https://www.chaugiangfood.com/images/services/service4.png','https://youtu.be/lYsEiGUrlJY?si=KEqjWK9ETvLbWXMR','Kết nối đối tác phân phối & OEM/ODM cuối năm 2026 | Châu Giang Food','Year-End 2026 Distributor & OEM/ODM Networking | Chau Giang Food',NULL,'Sự kiện kết nối đối tác phân phối sỉ và gia công OEM/ODM cùng Châu Giang Food.','Distributor and OEM/ODM private label networking event hosted by Chau Giang Food.',NULL,'EVENT','PUBLISHED',0,'2026-12-01 14:00:00',4,4,'2026-12-12 13:07:16','2026-12-12 13:43:12',NULL),
(3,1,3,'Khám Phá Bộ Sưu Tập Cà Phê Đóng Lon Nhãn Riêng Của Châu Giang Food','Discover Chau Giang Beverage’s Private Label Coffee Collection',NULL,'kham-pha-bo-suu-tap-ca-phe-dong-lon-nhan-rieng-chau-giang-food','<p>Tìm hiểu dòng cà phê đóng lon tiện lợi, tùy chỉnh hương vị &amp; bao bì OEM/ODM cùng Châu Giang Food.</p>','<p>Explore ready-to-drink private label coffee with custom flavors, packaging, and OEM/ODM manufacturing.</p>',NULL,'<h2>Khám Phá Bộ Sưu Tập Cà Phê Nhãn Riêng</h2><p>Châu Giang Food phát triển các dòng thức uống cà phê đóng lon/chai đáp ứng nhu cầu tiêu dùng nhanh và xuất khẩu.</p><h3>1. Cảm Hứng Từ Văn Hóa Cà Phê Việt</h3><p>Giữ nét đậm đà đặc trưng kết hợp quy trình chế biến khép kín hiện đại.</p><h3>2. Đa Dạng Hương Vị Cho Từng Thị Trường</h3><p>Dễ dàng điều chỉnh độ đậm, độ ngọt và độ béo phù hợp khẩu vị từng khu vực.</p><h3>3. Quy Cách Đóng Lon &amp; Chai Tiện Lợi</h3><p>Phù hợp kênh siêu thị, cửa hàng tiện lợi, chuỗi F&amp;B và phân phối quốc tế.</p><h3>4. Thiết Kế Cho Thương Hiệu Nhãn Riêng</h3><p>Hỗ trợ xây dựng nhận diện riêng giúp thương hiệu nổi bật trên kệ hàng.</p><h2>Tùy Chọn Cá Nhân Hóa Cà Phê OEM / ODM</h2><p>Linh hoạt từ công thức hương vị đến bao bì theo định vị thương hiệu của đối tác.</p><h3>1. Tùy Chỉnh Hương Vị Cà Phê</h3><p>Phối trộn hương vị theo yêu cầu đơn hàng và thị trường mục tiêu.</p><h3>2. Thiết Kế Bao Bì Riêng</h3><p>Hỗ trợ quy cách lon/chai, thùng carton và nhãn mác theo tiêu chuẩn thị trường.</p><h3>3. Đồng Bộ Nhận Diện Thương Hiệu</h3><p>Đảm bảo tính nhất quán từ hình ảnh sản phẩm đến tài liệu trưng bày.</p><h2>Từ Ý Tưởng Đến Thành Phẩm: Quy Trình OEM / ODM</h2><p>Đồng hành từ bước nghiên cứu mẫu thử, kiểm nghiệm chất lượng đến sản xuất hàng loạt và đóng gói xuất khẩu.</p><h2>Vì Sao Chọn Châu Giang Food Làm Đối Tác Sản Xuất?</h2><p>Nhà máy tập trung vào sự ổn định chất lượng, tiến độ giao hàng và hỗ trợ đối tác B2B.</p><h3>1. Kinh Nghiệm Sản Xuất Đồ Uống</h3><p>Vận hành quy trình sản xuất đồ uống và thực phẩm đóng gói nhiều năm.</p><h3>2. Nhà Máy &amp; Dây Chuyền Hiện Đại</h3><p>Kiểm soát chất lượng xuyên suốt từng lô sản xuất.</p><h3>3. Tiêu Chuẩn An Toàn Thực Phẩm</h3><p>Tuân thủ quy định vệ sinh an toàn thực phẩm và kiểm soát chất lượng.</p><h3>4. Kinh Nghiệm Xuất Khẩu</h3><p>Hỗ trợ quy cách đóng gói và chứng từ phục vụ xuất khẩu.</p><h2>Câu Hỏi Thường Gặp (FAQs)</h2><p>Giải đáp nhanh các thắc mắc phổ biến khi đặt gia công cà phê nhãn riêng.</p><h3>1. Cà phê nhãn riêng (Private Label Coffee) là gì?</h3><p>Là sản phẩm do nhà máy sản xuất theo công thức/tiêu chuẩn và mang thương hiệu riêng của đối tác.</p><h3>2. Tôi có thể dùng logo và thiết kế bao bì riêng không?</h3><p>Có, đối tác sử dụng logo, thiết kế và nhận diện thương hiệu riêng của mình.</p><h3>3. MOQ cho sản xuất cà phê nhãn riêng là bao nhiêu?</h3><p>MOQ phụ thuộc vào quy cách lon/chai và yêu cầu bao bì; liên hệ để nhận báo giá chi tiết.</p><h3>4. Bắt đầu dự án cùng Châu Giang Food như thế nào?</h3><p>Gửi yêu cầu hương vị, sản lượng dự kiến và thị trường mục tiêu qua trang Liên hệ để được tư vấn.</p><h2>Bắt Đầu Dòng Cà Phê Nhãn Riêng Cùng Châu Giang Food</h2><p>Liên hệ đội ngũ Châu Giang Food để trao đổi mẫu thử, MOQ và kế hoạch sản xuất.</p>','<h2>Discover Chau Giang Beverage’s Private Label Coffee Collection</h2><p>Chau Giang Food develops ready-to-drink coffee lines tailored for convenience and export markets.</p><h3>1. Inspired by Vietnamese Coffee Culture</h3><p>Rich coffee character crafted with modern processing controls.</p><h3>2. Diverse Coffee Flavors for Different Consumer Preferences</h3><p>Adjustable sweetness, crema/milk balance, and roast intensity.</p><h3>3. Convenient Ready-to-Drink Format</h3><p>Ideal for retail shelves, convenience stores, and global distribution.</p><h3>4. Designed for Private Label Branding</h3><p>Built to showcase your own brand identity on shelf.</p><h2>Private Label Coffee Customization Options</h2><p>Flexible customization across recipe formulation and packaging formats.</p><h3>1. Customize Your Coffee Flavors</h3><p>Fine-tune flavor profiles to match target consumer preferences.</p><h3>2. Create Your Own Coffee Packaging</h3><p>Support for can/bottle specs, cartons, and market labeling.</p><h3>3. Build a Consistent Coffee Brand Identity</h3><p>Cohesive product presentation aligned with your brand guidelines.</p><h2>From Product Concept to Finished Coffee: OEM/ODM Process</h2><p>Step-by-step support from sample development and quality checks to mass production.</p><h2>Why Partner with Chau Giang Food as Your Private Label Coffee Manufacturer?</h2><p>Focused on batch consistency, reliable lead times, and B2B partner support.</p><h3>1. Experienced Beverage Manufacturing Partner</h3><p>Practical experience producing and packing beverage lines.</p><h3>2. Advanced Manufacturing Facilities</h3><p>Structured production and quality inspection workflows.</p><h3>3. International Quality Standards</h3><p>Aligned with food safety and quality assurance practices.</p><h3>4. Global Export Experience</h3><p>Familiar with export packaging and documentation requirements.</p><h2>FAQs</h2><p>Common questions about private label coffee production.</p><h3>1. What is private label coffee?</h3><p>Coffee produced by a manufacturer and sold under your own brand name.</p><h3>2. Can I use my own brand logo and packaging design?</h3><p>Yes, your brand logo and packaging artwork are used for private label runs.</p><h3>3. What is the MOQ for private label coffee production?</h3><p>MOQ depends on packaging format and customization; contact us for a quote.</p><h3>4. How can I start a private label coffee project with Chau Giang Food?</h3><p>Reach out via the Contact page with your target flavor, volume, and destination market.</p><h2>Create Your Own Private Label Coffee with Chau Giang Beverage</h2><p>Connect with Chau Giang Food to discuss samples, MOQ, and production timelines.</p>',NULL,'/uploads/news/coffee-private-label.jpg',NULL,'Cà Phê Đóng Lon Nhãn Riêng OEM/ODM | Châu Giang Food','Private Label Canned Coffee OEM/ODM | Chau Giang Food',NULL,'Gia công cà phê đóng lon nhãn riêng, tùy chỉnh hương vị và bao bì cùng Châu Giang Food.','Private label ready-to-drink coffee manufacturing with custom flavor and packaging.',NULL,'NEWS','PUBLISHED',1,'2026-12-10 09:00:00',3,3,'2026-12-12 13:09:00','2026-12-14 07:30:41',NULL),
(4,3,NULL,'Hướng dẫn thiết kế Mẹo hữu ích để thiết kế bao bì đồ uống nổi bật','Design Guidelines - Useful Tips for Great Beverage Packaging Design',NULL,'Design-Guidelines-Useful-Tips-for-Great-Beverage-Packaging-Design','<p><strong style="color: rgb(140, 197, 64); background-color: rgb(255, 255, 255);">Design Guidelines</strong></p><h2><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Useful Tips for Great Beverage Packaging Design</strong></h2><p><br></p>','<p><strong style="color: rgb(140, 197, 64); background-color: rgb(255, 255, 255);">Design Guidelines</strong></p><h2><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Useful Tips for Great Beverage Packaging Design</strong></h2><p><br></p>',NULL,'<p><strong style="background-color: rgb(255, 255, 255); color: rgb(140, 197, 64);">Hướng dẫn thiết kế</strong></p><h2><strong style="background-color: rgb(255, 255, 255); color: rgb(5, 115, 59);">Mẹo hữu ích để thiết kế bao bì đồ uống nổi bật</strong></h2><p><img src="/uploads/news/2de5bc17-6a2b-4f9b-b458-7db05c72797c.png"></p><h3><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Đảm bảo bạn chọn đúng kiểu dáng bao bì.</strong></h3><p><span style="color: rgb(70, 89, 78); background-color: rgb(255, 255, 255);">Hãy luôn nhớ rằng hình dáng chai hoặc lon ban đầu sẽ tạo nên sự khác biệt rất lớn cho sản phẩm cuối cùng — rất khó để biến một kiểu dáng nhàm chán trở nên thu hút, vì vậy hãy bắt đầu với một mẫu bao bì ấn tượng để quá trình thiết kế dễ dàng hơn nhiều.</span></p><h3><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Tìm hiểu khả năng và giới hạn in ấn trên loại bao bì bạn chọn.</strong></h3><p><span style="color: rgb(70, 89, 78); background-color: rgb(255, 255, 255);">Nhiều loại bao bì đồ uống bị giới hạn về số lượng màu sắc hoặc hiệu ứng bề mặt có thể in lên. Ví dụ, nhiều nhà máy sản xuất lon nước giải khát chỉ có thể in tối đa 6 hoặc 7 màu trên thân lon.</span></p><h3><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Thiết kế Logo thương hiệu rõ ràng, sắc nét.</strong></h3><p><span style="color: rgb(70, 89, 78); background-color: rgb(255, 255, 255);">Xác định rõ giá trị cốt lõi thương hiệu của bạn là gì, nhóm khách hàng mục tiêu bạn muốn hướng tới là ai, thông điệp hay cảm xúc nào bạn muốn truyền tải, cùng mọi yếu tố quan trọng khác gắn với hình ảnh và thông điệp của sản phẩm mới.</span></p><h3><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Xác định thông điệp chính mà thiết kế bao bì muốn truyền tải tới khách hàng.</strong></h3><h3><span style="color: rgb(70, 89, 78); background-color: rgb(255, 255, 255);">Bạn muốn nhấn mạnh rằng sản phẩm của mình là “100% TỰ NHIÊN”? Hãy đặt thông điệp chủ đạo đó ở vị trí trung tâm, nổi bật nhất để khách hàng dễ nhận biết và không bị rối mắt.</span><strong style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Tránh nhồi nhét quá nhiều thông tin lên bao bì và cần sắp xếp bố cục khoa học.</strong></h3><p><span style="color: rgb(70, 89, 78); background-color: rgb(255, 255, 255);">Giữ cho nhãn đồ uống đơn giản và dễ đọc là yếu tố then chốt; nếu cần đưa nhiều thông tin, hãy bố trí hợp lý. Mặt trước bao bì nên tinh gọn, đi thẳng vào trọng tâm, còn các thông tin chi tiết hãy đặt ở mặt bên và mặt sau.</span></p><p><span style="color: rgb(5, 115, 59); background-color: rgb(255, 255, 255);">Nếu bạn muốn thảo luận chi tiết hơn về thiết kế bao bì đồ uống, hãy liên hệ với chúng tôi.</span></p><p><br></p>','<p><strong style="background-color: rgb(255, 255, 255); color: rgb(140, 197, 64);">Design Guidelines</strong></p><h2><strong style="background-color: rgb(255, 255, 255); color: rgb(5, 115, 59);">Useful Tips for Great Beverage Packaging Design</strong></h2><h3><img src="data:image/png;base64,iVBORw0KGgoAAAANSUhEUg..."/></h3>',NULL,'/uploads/news/design-guidelines.jpg',NULL,'Hướng dẫn thiết kế bao bì đồ uống nổi bật | Châu Giang Food','Beverage Packaging Design Guidelines | Chau Giang Food',NULL,'Mẹo thiết kế bao bì đồ uống ấn tượng, dễ đọc và phù hợp in ấn.','Useful tips for great beverage packaging design.',NULL,'NEWS','PUBLISHED',0,'2026-12-12 10:00:00',NULL,NULL,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL)
ON DUPLICATE KEY UPDATE `title`=VALUES(`title`);

-- ------------------------------------------------------------
-- 12. news_images (schema mới có bảng này — dump cũ không có)
-- Suy luận từ news.image_url
-- ------------------------------------------------------------
INSERT INTO `news_images` (`id`,`news_id`,`image_url`,`caption`,`caption_en`,`caption_zh`,`sort_order`,`created_at`) VALUES
(1,1,'/uploads/news/export-standard.jpg','Chuẩn hóa quy trình sản xuất đồ uống xuất khẩu','Strengthening Export Beverage Production Standards',NULL,1,'2026-12-12 13:07:16'),
(2,2,'https://www.chaugiangfood.com/images/services/service4.png','Chương trình kết nối đối tác phân phối','Distributor networking event',NULL,1,'2026-12-12 13:07:16'),
(3,3,'/uploads/news/coffee-private-label.jpg','Cà Phê Đóng Lon Nhãn Riêng','Private Label Canned Coffee',NULL,1,'2026-12-12 13:07:16'),
(4,4,'/uploads/news/design-guidelines.jpg','Hướng dẫn thiết kế bao bì đồ uống','Beverage Packaging Design Guidelines',NULL,1,'2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `image_url`=VALUES(`image_url`);

-- ------------------------------------------------------------
-- 13. products (cột *_zh = NULL; đã bỏ nhà sản xuất, nguyên liệu,
--              xuất xứ, hạn sử dụng, điểm bán — mô hình B2B)
-- ------------------------------------------------------------
INSERT INTO `products`
(`id`,`sku`,`name`,`name_en`,`name_zh`,`slug`,`short_description`,`short_description_en`,`short_description_zh`,`description`,`description_en`,`description_zh`,`volume_ml`,`packing_specification`,`packing_specification_en`,`packing_specification_zh`,`selling_points`,`selling_points_en`,`selling_points_zh`,`moq_quantity`,`moq_unit`,`thumbnail_url`,`is_featured`,`status`,`created_by`,`updated_by`,`created_at`,`updated_at`,`deleted_at`)
VALUES
(1,'CGF-COC-490-001','Nước Dừa 490ml','Coconut Drink 490ml',NULL,'coconut-490ml','Nước dừa tự nhiên đóng chai/lon 490ml thanh mát.','Refreshing natural coconut drink 490ml.',NULL,'<h2>Tổng Quan Dòng Sản Phẩm</h2><p>Châu Giang Food phát triển dòng nước dừa đóng chai/lon 490ml từ nguồn dừa tươi chọn lọc, giữ vị thanh mát tự nhiên và giàu chất điện giải.</p><h3>1. Hương Vị &amp; Trải Nghiệm</h3><p>Vị ngọt thanh dịu tự nhiên, dễ uống lạnh, phù hợp cho nhu cầu giải khát hằng ngày và phân phối đa kênh.</p><h3>2. Quy Cách &amp; Tiêu Chuẩn</h3><p>Đóng thùng 24 chai/lon, hạn sử dụng 18 tháng, đáp ứng yêu cầu phân phối nội địa và xuất khẩu.</p><h2>Giải Pháp Gia Công OEM / ODM</h2><p>Hỗ trợ tùy chỉnh công thức, độ ngọt, hương vị trái cây, thiết kế bao bì nhãn riêng và sản xuất theo MOQ linh hoạt.</p><h3>1. Tùy Chỉnh Công Thức &amp; Bao Bì</h3><p>Điều chỉnh công thức theo khẩu vị từng thị trường và thiết kế nhận diện thương hiệu đồng bộ.</p><h3>2. Quy Trình Sản Xuất &amp; Xuất Khẩu</h3><p>Kiểm soát chất lượng xuyên suốt từ nguyên liệu đến đóng gói và hỗ trợ chứng từ xuất khẩu.</p>','<h2>Product Overview</h2><p>Chau Giang Food crafts the 490ml coconut beverage line from selected fresh coconuts, preserving natural hydration and clean tropical sweetness.</p><h3>1. Flavor &amp; Drinking Experience</h3><p>Crisp, naturally refreshing taste served chilled for everyday hydration across retail and foodservice channels.</p><h3>2. Packaging &amp; Standards</h3><p>Packed 24 units per carton with an 18-month shelf life, built for both domestic distribution and export.</p><h2>OEM / ODM Private Label Solutions</h2><p>Flexible support from flavor and sweetness tuning to custom packaging and private label manufacturing.</p><h3>1. Formula &amp; Packaging Customization</h3><p>Tailor taste profiles for target markets and align packaging design with your brand identity.</p><h3>2. Production &amp; Export Support</h3><p>Consistent quality checks across production runs along with export documentation support.</p>',NULL,490,'24 chai / thùng carton',NULL,NULL,'Giàu điện giải tự nhiên; hỗ trợ OEM/ODM.','Rich in natural electrolytes; OEM/ODM supported.',NULL,500,NULL,'/uploads/products/coconut 490ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:12','2026-12-14 13:06:12'),
(2,'CGF-COC-490-002','Nước Dừa Thạch Dừa 490ml','Coconut Drink with Nata de Coco 490ml',NULL,'coconut-490ml-nd','Nước dừa kèm thạch dừa giòn mát 490ml.','Coconut drink with chewy nata de coco 490ml.',NULL,'Kết hợp nước dừa thanh mát và thạch dừa giòn dai tự nhiên.','Combines refreshing coconut water with chewy nata de coco.',NULL,490,'24 chai / thùng carton','24 bottles / carton',NULL,'Thạch dừa giòn ngon; hỗ trợ OEM/ODM.','Crunchy nata de coco; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut 490ml nđ.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:14','2026-12-14 13:06:14'),
(3,'CGF-COC-330-003','Nước Dừa Vị Sô-cô-la 330ml','Coconut Chocolate 330ml',NULL,'coconut-chocolate','Thức uống dừa vị sô-cô-la đậm đà 330ml.','Rich chocolate coconut drink 330ml.',NULL,'Hòa quyện vị dừa béo nhẹ cùng hương sô-cô-la thơm ngon.','Blends creamy coconut with smooth chocolate flavor.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Hương vị mới lạ; hỗ trợ OEM/ODM.','Unique flavor profile; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut chocolate.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:15','2026-12-14 13:06:15'),
(4,'CGF-COC-490-004','Nước Dừa Vị Sô-cô-la 490ml','Coconut Chocolate 490ml',NULL,'coconut-choco490','Thức uống dừa vị sô-cô-la dung tích lớn 490ml.','Coconut chocolate drink 490ml bottle.',NULL,'Phiên bản 490ml tiện lợi cho nhu cầu giải khát suốt ngày dài.','Convenient 490ml format for all-day refreshment.',NULL,490,'24 chai / thùng carton','24 bottles / carton',NULL,'Dung tích 490ml tiết kiệm; hỗ trợ OEM/ODM.','Value 490ml size; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut choco490.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:15','2026-12-14 13:06:15'),
(5,'CGF-COC-330-005','Nước Dừa Vị Xoài 330ml','Coconut Mango 330ml',NULL,'coconut-mango','Nước dừa kết hợp hương xoài nhiệt đới 330ml.','Tropical mango coconut drink 330ml.',NULL,'Vị dừa thanh mát hòa quyện nước ép xoài thơm dịu.','Refreshing coconut paired with fragrant mango juice.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Hương xoài nhiệt đới tự nhiên; hỗ trợ OEM/ODM.','Natural tropical mango aroma; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut mango.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:15','2026-12-14 13:06:15'),
(6,'CGF-COC-330-006','Nước Dừa Vị Matcha 330ml','Coconut Matcha 330ml',NULL,'coconut-matcha','Thức uống dừa kết hợp trà xanh matcha 330ml.','Coconut drink blended with green tea matcha 330ml.',NULL,'Vị matcha thanh chát nhẹ cân bằng cùng nước dừa dịu ngọt.','Subtle matcha notes balanced with naturally sweet coconut.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Xu hướng matcha dừa hiện đại; hỗ trợ OEM/ODM.','Modern coconut-matcha blend; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut matcha.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:17','2026-12-14 13:06:17'),
(7,'CGF-COC-490-007','Nước Dừa Vị Matcha 490ml','Coconut Matcha 490ml',NULL,'coconut-matcha490','Thức uống dừa vị matcha dung tích 490ml.','Coconut matcha drink 490ml.',NULL,'Sự kết hợp hài hòa giữa nước dừa và matcha trong chai 490ml.','Harmonious blend of coconut and matcha in a 490ml pack.',NULL,490,'24 chai / thùng carton','24 bottles / carton',NULL,'Dung tích 490ml; hỗ trợ OEM/ODM.','490ml pack; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut matcha490.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:18','2026-12-14 13:06:18'),
(8,'CGF-COC-330-008','Nước Dừa Chanh Dây 330ml','Coconut Passionfruit 330ml',NULL,'coconut-passionfruit','Nước dừa chanh dây chua ngọt thanh mát 330ml.','Tangy-sweet passionfruit coconut drink 330ml.',NULL,'Chanh dây thơm nồng kết hợp nước dừa giải nhiệt cực đã.','Aromatic passionfruit combined with cooling coconut water.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Chua ngọt hài hòa; hỗ trợ OEM/ODM.','Balanced tangy-sweet taste; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut passionfruit.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:18','2026-12-14 13:06:18'),
(9,'CGF-COC-330-009','Nước Dừa Vị Dứa 330ml','Coconut Pineapple 330ml',NULL,'coconut-pineapple','Nước dừa vị dứa (thơm) nhiệt đới 330ml.','Tropical pineapple coconut drink 330ml.',NULL,'Hương vị Piña Colada nhiệt đới từ nước dừa và nước ép dứa.','Tropical coconut and pineapple flavor combination.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Hương dứa thơm mát; hỗ trợ OEM/ODM.','Refreshing pineapple aroma; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut pineapple.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:19','2026-12-14 13:06:19'),
(10,'CGF-COC-330-010','Nước Dừa Hạt Dẻ Cười 330ml','Coconut Pistachio 330ml',NULL,'coconut-pistachio','Thức uống dừa hương hạt dẻ cười béo bùi 330ml.','Nutty pistachio coconut drink 330ml.',NULL,'Kết hợp nước cốt dừa dịu nhẹ và hương hạt dẻ cười đặc trưng.','Combines smooth coconut with rich pistachio notes.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Hương hạt dẻ cười độc đáo; hỗ trợ OEM/ODM.','Distinctive pistachio flavor; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut pistachio.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:19','2026-12-14 13:06:19'),
(11,'CGF-COC-330-011','Nước Dừa Dưa Hấu 330ml','Coconut Watermelon 330ml',NULL,'coconut-watermelon','Nước dừa dưa hấu thanh ngọt giải nhiệt 330ml.','Cooling watermelon coconut drink 330ml.',NULL,'Nước dừa kết hợp nước ép dưa hấu tươi mát cho ngày nắng nóng.','Coconut water blended with refreshing watermelon juice.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Giải nhiệt nhanh; hỗ trợ OEM/ODM.','Instant hydration; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/coconut watermelon.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:19','2026-12-14 13:06:19'),
(12,'CGF-COC-330-012','Nước Dừa Đóng Lon TC 330ml','Coconut Drink TC 330ml',NULL,'tc','Nước dừa đóng lon dòng TC 330ml.','TC line canned coconut drink 330ml.',NULL,'Dòng sản phẩm nước dừa tiêu chuẩn xuất khẩu.','Export-standard coconut beverage line.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Quy cách chuẩn xuất khẩu; hỗ trợ OEM/ODM.','Export-ready packaging; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/TC.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:20','2026-12-14 13:06:20'),
(13,'CGF-COC-330-013','Nước Dừa Đóng Lon TD 330ml','Coconut Drink TD 330ml',NULL,'td','Nước dừa đóng lon dòng TD 330ml.','TD line canned coconut drink 330ml.',NULL,'Dòng sản phẩm nước dừa thanh mát phục vụ phân phối sỉ và xuất khẩu.','Refreshing coconut drink for wholesale and export.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Hương vị tự nhiên; hỗ trợ OEM/ODM.','Natural flavor; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/TD.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:20','2026-12-14 13:06:20'),
(14,'CGF-COC-330-014','Nước Dừa Đóng Lon TXM 330ml','Coconut Drink TXM 330ml',NULL,'txm','Nước dừa đóng lon dòng TXM 330ml.','TXM line canned coconut drink 330ml.',NULL,'Nước dừa tươi đóng lon tiện lợi, giữ trọn vị thanh khiết.','Convenient canned coconut water preserving pure taste.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Lon 330ml tiện lợi; hỗ trợ OEM/ODM.','Convenient 330ml can; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/TXM.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 13:06:21','2026-12-14 13:06:21'),
(15,'CGF-SPK-330-015','Nước Trái Cây Có Ga Vị Xoài 330ml','Sparkling Mango 330ml',NULL,'sparkling-mango','Nước trái cây có ga vị xoài 330ml.','Sparkling mango fruit drink 330ml.',NULL,'Bọt ga sảng khoái kết hợp hương xoài chín nhiệt đới.','Crisp carbonation paired with ripe tropical mango flavor.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Ga mịn sảng khoái; hỗ trợ OEM/ODM.','Fine refreshing fizz; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/Sparkling-mango.png',1,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(16,'CGF-SPK-330-016','Nước Trái Cây Có Ga Vị Chanh Dây 330ml','Sparkling Passionfruit 330ml',NULL,'sparkling-passionfruit','Nước trái cây có ga vị chanh dây 330ml.','Sparkling passionfruit drink 330ml.',NULL,'Hương chanh dây chua thanh kết hợp ga mát lạnh.','Tangy passionfruit aroma with chilled carbonation.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Vị chanh dây tự nhiên; hỗ trợ OEM/ODM.','Natural passionfruit notes; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/Sparkling-passionfruit.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(17,'CGF-SPK-330-017','Nước Trái Cây Có Ga Vị Dứa 330ml','Sparkling Pineapple 330ml',NULL,'sparkling-pineapple','Nước trái cây có ga vị dứa 330ml.','Sparkling pineapple drink 330ml.',NULL,'Vị dứa nhiệt đới tươi mát cùng bọt ga sảng khoái.','Fresh tropical pineapple taste with lively carbonation.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Sảng khoái tức thì; hỗ trợ OEM/ODM.','Instant refreshment; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/Sparkling-pineapple.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(18,'CGF-SPK-330-018','Nước Trái Cây Có Ga Vị Mãng Cầu 330ml','Sparkling Soursop 330ml',NULL,'sparkling-soursop','Nước trái cây có ga vị mãng cầu xiêm 330ml.','Sparkling soursop drink 330ml.',NULL,'Hương mãng cầu xiêm đặc trưng miền Nam hòa quyện bọt ga nhẹ.','Signature southern soursop flavor with crisp bubbles.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Hương mãng cầu độc đáo; hỗ trợ OEM/ODM.','Unique soursop profile; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/Sparkling-soursop.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(19,'CGF-SPK-330-019','Nước Trái Cây Có Ga Vị Me 330ml','Sparkling Tamarind 330ml',NULL,'sparkling-tamarind','Nước trái cây có ga vị me 330ml.','Sparkling tamarind drink 330ml.',NULL,'Vị me chua ngọt hài hòa kết hợp bọt ga kích thích vị giác.','Balanced sweet-and-sour tamarind with sparkling fizz.',NULL,330,'24 lon / thùng carton',NULL,NULL,'Chua ngọt kích thích vị giác; hỗ trợ OEM/ODM.','Zesty sweet-sour taste; OEM/ODM supported.',NULL,500,NULL,NULL,0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-18 07:33:44',NULL),
(20,'CGF-SPK-330-020','Nước Trái Cây Có Ga Vị Dưa Hấu 330ml','Sparkling Watermelon 330ml',NULL,'sparkling-watermelon','Nước trái cây có ga vị dưa hấu 330ml.','Sparkling watermelon drink 330ml.',NULL,'Hương dưa hấu thanh mát kết hợp ga nhẹ giải khát mùa hè.','Refreshing watermelon notes with light carbonation.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Giải nhiệt sảng khoái; hỗ trợ OEM/ODM.','Cooling fizz; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/Sparkling-watermelon.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(21,'CGF-FJU-500-021','Nước Ép Dâu Chai PET 500ml','Strawberry Juice PET 500ml',NULL,'dau-pet-bottle-500ml','Nước ép dâu chai PET 500ml thơm ngọt tự nhiên.','Strawberry juice in 500ml PET bottle.',NULL,'Nước ép dâu tây thanh ngọt đóng chai PET 500ml tiện lợi.','Sweet strawberry juice packed in a convenient 500ml PET bottle.',NULL,500,'24 chai / thùng carton','24 bottles / carton',NULL,'Chai PET 500ml tiện mang theo; hỗ trợ OEM/ODM.','Convenient 500ml PET bottle; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/dau Pet bottle 500ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(22,'CGF-FJU-500-022','Nước Ép Dưa Hấu Chai PET 500ml','Watermelon Juice PET 500ml',NULL,'dua-hau-pet-bottle-500ml','Nước ép dưa hấu chai PET 500ml thanh mát.','Watermelon juice in 500ml PET bottle.',NULL,'Giữ trọn hương vị dưa hấu tươi mát trong chai PET 500ml.','Preserves fresh watermelon taste in a 500ml PET bottle.',NULL,500,'24 chai / thùng carton','24 bottles / carton',NULL,'Giải nhiệt hiệu quả; hỗ trợ OEM/ODM.','Great daily hydration; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/dua hau Pet bottle 500ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(23,'CGF-FJU-500-023','Nước Ép Chanh Dây Chai PET 500ml','Passionfruit Juice PET 500ml',NULL,'passion-pet-bottle-500ml','Nước ép chanh dây chai PET 500ml chua ngọt dịu nhẹ.','Passionfruit juice in 500ml PET bottle.',NULL,'Thức uống chanh dây thơm mát đóng chai PET 500ml.','Refreshing passionfruit drink in a 500ml PET bottle.',NULL,500,'24 chai / thùng carton','24 bottles / carton',NULL,'Giàu vitamin C; hỗ trợ OEM/ODM.','Rich in vitamin C; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/Passion Pet bottle 500ml.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(24,'CGF-ALO-500-024','Nước Nha Đam Nguyên Miếng 500ml','Aloe Vera Drink 500ml',NULL,'aloe-pet-bottle-500ml','Nước nha đam nguyên miếng chai PET 500ml.','Aloe vera drink with real chunks in 500ml PET bottle.',NULL,'Nước nha đam thanh mát kết hợp thịt nha đam cắt hạt lựu giòn ngon.','Refreshing aloe vera drink with crunchy diced aloe chunks.',NULL,500,'24 chai / thùng carton','24 bottles / carton',NULL,'Thịt nha đam giòn tự nhiên; hỗ trợ OEM/ODM.','Naturally crunchy aloe chunks; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/aloe Pet bottle 500ml.png',1,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(25,'CGF-MLK-330-025','Thức Uống Sữa Tiệt Trùng 330ml','Milk Drink 330ml',NULL,'milk-drink-2','Thức uống sữa đóng lon 330ml béo nhẹ thơm ngon.','Smooth ready-to-drink milk beverage 330ml.',NULL,'Thức uống sữa tiệt trùng đóng lon tiện lợi cho mọi lứa tuổi.','Convenient sterilized canned milk beverage for all ages.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Vị sữa êm dịu; hỗ trợ OEM/ODM.','Mild creamy taste; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/2.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(26,'CGF-ENG-250-026','Nước Tăng Lực Vitamin 250ml','Energy Drink 250ml',NULL,'energy-drink-6','Nước tăng lực bổ sung năng lượng 250ml.','Revitalizing energy drink 250ml.',NULL,'Bổ sung taurine và vitamin giúp tỉnh táo, tràn đầy năng lượng.','Formulated with taurine and vitamins for an energy boost.',NULL,250,'24 lon / thùng carton','24 cans / carton',NULL,'Tăng lực nhanh; hỗ trợ OEM/ODM.','Quick vitality boost; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/6.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(27,'CGF-COF-250-027','Cà Phê Sữa Đóng Lon 250ml','Coffee Drink 250ml',NULL,'coffee-drink-8','Cà phê sữa đóng lon 250ml đậm đà tiện lợi.','Ready-to-drink canned coffee 250ml.',NULL,'Hương cà phê rang xay hài hòa vị sữa dịu nhẹ, mở lon uống ngay.','Balanced roasted coffee and smooth milk in a ready-to-drink can.',NULL,250,'24 lon / thùng carton','24 cans / carton',NULL,'Đậm vị cà phê; hỗ trợ OEM/ODM.','Rich coffee aroma; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/8.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(28,'CGF-KMB-330-028','Trà Lên Men Kombucha 330ml','Kombucha 330ml',NULL,'kombucha-9','Trà lên men Kombucha thanh mát 330ml.','Fermented Kombucha tea drink 330ml.',NULL,'Thức uống trà lên men chua ngọt cân bằng, dễ uống mỗi ngày.','Balanced tangy-sweet fermented tea beverage for daily refreshment.',NULL,330,'24 lon / thùng carton','24 cans / carton',NULL,'Thức uống lên men hiện đại; hỗ trợ OEM/ODM.','Modern fermented tea; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/9.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(29,'CGF-BND-240-029','Nước Yến Chưng Đường Phèn 240ml','Bird Nest Drink 240ml',NULL,'bird-nest-drink-10','Nước yến chưng thanh đạm 240ml.','Nourishing bird nest drink 240ml.',NULL,'Thức uống yến chưng bồi bổ sức khỏe, đóng gói sang trọng tiện dụng.','Nourishing bird nest beverage in neat, convenient packaging.',NULL,240,'24 lon / thùng carton','24 cans / carton',NULL,'Phù hợp biếu tặng & chăm sóc sức khỏe; hỗ trợ OEM/ODM.','Ideal for gifting & wellness; OEM/ODM supported.',NULL,400,'CARTON','/uploads/products/10.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-12 13:07:16',NULL),
(30,'CGF-CBS-290-030','Nước Hạt Chia & Hạt É 290ml','Chia and Basil Seed Drink 290ml',NULL,'chia-basil-seed-11','Nước hạt chia và hạt é thanh mát 290ml.','Refreshing chia and basil seed drink 290ml.',NULL,'Kết hợp hạt chia và hạt é giàu chất xơ, giải nhiệt hiệu quả.','Combines dietary-fiber-rich chia and basil seeds for cooling hydration.',NULL,290,'24 chai / thùng carton','24 bottles / carton',NULL,'Giàu chất xơ tự nhiên; hỗ trợ OEM/ODM.','Rich in natural fiber; OEM/ODM supported.',NULL,500,'CARTON','/uploads/products/11.png',0,'ACTIVE',3,3,'2026-12-12 13:07:16','2026-12-14 10:12:44','2026-12-14 10:12:44'),
(31,'CGF-COC-490-015','Nước dừa nguyên chất 490ml trong chai nhựa PET','Pure Coconut Water 490ml PET Bottle',NULL,'pet-bottle',NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/efca61d1-6d0c-438b-b3ed-d15084a0cfbf.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:08:29','2026-12-18 09:34:22',NULL),
(32,'CGF-COC-490-016','Nước dừa nguyên chất 490ml, lon nhôm.','Pure Coconut Water 490ml Aluminium Can',NULL,'aluminium-can-2',NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/67847f0f-a439-410c-8290-f5220d2eeaf7.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:15:18','2026-12-18 09:35:05',NULL),
(33,'CGF-COC-490-017','Nước dừa vị hạt dẻ cười, lon 490ml','Coconut Water with Pistachio 490mll Can',NULL,'aluminium-can',NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/44c4c149-51df-4391-8b0b-456e9b8206ee.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:26:44','2026-12-18 09:35:23',NULL),
(34,'CGF-COC-490-018','Nước dừa vị trà xanh Matcha, lon 490ml','Coconut Water with Matcha 490ml Can',NULL,'nuoc-dua-vi-tra-xanh-matcha-lon-490ml',NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/aa9edac8-9f40-4407-9d42-4c34dbdb1824.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:28:51','2026-12-18 09:35:36',NULL),
(35,'CGF-COC-490-019','Nước Dừa Vị Socola, lon 490ml','Coconut Water with Chocolate 490ml Can',NULL,'nuoc-dua-vi-socola-lon-490ml',NULL,NULL,NULL,NULL,NULL,NULL,490,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/89ae4153-fd98-41df-b112-d03973c80c3e.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:32:28','2026-12-18 09:35:48',NULL),
(36,'CGF-COC-320-020','Nước Dừa Có Cơm Dừa, lon 320ml','Coconut Water with  Pulp 320ml Can',NULL,'nuoc-dua-co-com-dua-lon-320ml',NULL,NULL,NULL,NULL,NULL,NULL,320,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/df5f7b0c-c343-4cd0-bccf-36c2cb6d703b.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:34:52','2026-12-18 09:36:11',NULL),
(37,'CGF-COC-325-021','Nước Dừa Có Cơm Dừa, lon 325ml','Coconut Water with Pulp 325ml Can',NULL,'nuoc-dua-co-com-dua-lon-325ml',NULL,NULL,NULL,NULL,NULL,NULL,325,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/626379b4-61ff-4c2b-b338-1010ac91fda2.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:37:42','2026-12-18 12:42:53',NULL),
(38,'CGF-COC-330-022','Nước Dừa Vị Dứa, Lon 330ml','Coconut Water with Pineapple 330ml Can',NULL,'nuoc-dua-vi-dua-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/790a71ca-711b-439e-9df5-01583a49c963.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:39:56','2026-12-18 09:36:28',NULL),
(39,'CGF-COC-330-023','Nước Dừa Vị Xoài 330ml','Coconut Water with Mango 330ml Can',NULL,'nuoc-dua-vi-xoai-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/863d658b-8c55-44ee-a7a9-a7f9db830a33.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:41:32','2026-12-18 09:36:50',NULL),
(40,'CGF-COC-330-024','Nước Dừa Vị Chanh Dây, Lon 330ml','Coconut Water with Passionfruit 330ml Can',NULL,'nuoc-dua-vi-chanh-day-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/c4fcafd3-d72f-41c6-be66-e4f14b0c0dd0.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:43:19','2026-12-18 09:37:08',NULL),
(41,'CGF-COC-330-025','Nước Dừa Có Ga, Lon nhôm 320ml','Sparkling Coconut Water 320ml Aluminium Can',NULL,'nuoc-dua-co-ga-lon-nhom-320ml',NULL,NULL,NULL,NULL,NULL,NULL,320,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/aa5b1b82-ecd7-43dd-9e12-7124a9f9da5f.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:47:22','2026-12-18 09:37:37',NULL),
(42,'CGF-COC-330-026','Nước Dừa Có Ga Vị Vải, Lon 330ml','Sparkling Coconut Water with Lychee 330ml Can',NULL,'nuoc-dua-co-ga-vi-vai-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/dc373eaa-53b6-4d48-8492-c0ec09e0d047.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:50:29','2026-12-18 09:37:50',NULL),
(43,'CGF-COC-330-027','Nước Dừa Có Ga Vị Việt Quất, Lon 330ml','Sparkling Coconut Water with Blueberry 330ml Can',NULL,'nuoc-dua-co-ga-vi-viet-quat-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/b4400d28-7b96-458a-92b6-0bb4d4dca680.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:52:28','2026-12-18 09:38:01',NULL),
(44,'CGF-COC-330-028','Nước Dừa Có Ga Vị Dưa Hấu, Lon 330ml','Sparkling Coconut Water with Watermelon 330ml Can',NULL,'nuoc-dua-co-ga-vi-dua-hau-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/db1430a9-af3f-4eec-8d5e-0ebfdae8342e.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:54:33','2026-12-18 09:38:12',NULL),
(45,'CGF-COC-330-029','Nước Dừa Có Ga Vị Dứa, Lon 330ml','Sparkling Coconut Water with Pineapple 330ml Can',NULL,'nuoc-dua-co-ga-vi-dua-lon-330ml',NULL,NULL,NULL,NULL,NULL,NULL,330,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'/uploads/products/fba05d62-b27a-49b6-997a-b7248c161453.png',0,'ACTIVE',NULL,NULL,'2026-12-14 13:55:57','2026-12-18 09:38:23',NULL)
ON DUPLICATE KEY UPDATE `name`=VALUES(`name`);

-- ------------------------------------------------------------
-- 14. product_images (schema mới giống dump cũ)
-- ------------------------------------------------------------
INSERT INTO `product_images`
(`id`,`product_id`,`image_url`,`alt_text`,`sort_order`,`is_primary`,`created_at`)
VALUES
(2,2,'/uploads/products/coconut 490ml nđ.png','Nước Dừa Thạch Dừa 490ml',1,1,'2026-12-12 13:07:16'),
(3,3,'/uploads/products/coconut chocolate.png','Nước Dừa Vị Sô-cô-la 330ml',1,1,'2026-12-12 13:07:16'),
(4,4,'/uploads/products/coconut choco490.png','Nước Dừa Vị Sô-cô-la 490ml',1,1,'2026-12-12 13:07:16'),
(5,5,'/uploads/products/coconut mango.png','Nước Dừa Vị Xoài 330ml',1,1,'2026-12-12 13:07:16'),
(6,6,'/uploads/products/coconut matcha.png','Nước Dừa Vị Matcha 330ml',1,1,'2026-12-12 13:07:16'),
(7,7,'/uploads/products/coconut matcha490.png','Nước Dừa Vị Matcha 490ml',1,1,'2026-12-12 13:07:16'),
(8,8,'/uploads/products/coconut passionfruit.png','Nước Dừa Chanh Dây 330ml',1,1,'2026-12-12 13:07:16'),
(9,9,'/uploads/products/coconut pineapple.png','Nước Dừa Vị Dứa 330ml',1,1,'2026-12-12 13:07:16'),
(10,10,'/uploads/products/coconut pistachio.png','Nước Dừa Hạt Dẻ Cười 330ml',1,1,'2026-12-12 13:07:16'),
(11,11,'/uploads/products/coconut watermelon.png','Nước Dừa Dưa Hấu 330ml',1,1,'2026-12-12 13:07:16'),
(12,12,'/uploads/products/TC.png','Nước Dừa Đóng Lon TC 330ml',1,1,'2026-12-12 13:07:16'),
(13,13,'/uploads/products/TD.png','Nước Dừa Đóng Lon TD 330ml',1,1,'2026-12-12 13:07:16'),
(14,14,'/uploads/products/TXM.png','Nước Dừa Đóng Lon TXM 330ml',1,1,'2026-12-12 13:07:16'),
(15,15,'/uploads/products/Sparkling-mango.png','Nước Trái Cây Có Ga Vị Xoài 330ml',1,1,'2026-12-12 13:07:16'),
(16,16,'/uploads/products/Sparkling-passionfruit.png','Nước Trái Cây Có Ga Vị Chanh Dây 330ml',1,1,'2026-12-12 13:07:16'),
(17,17,'/uploads/products/Sparkling-pineapple.png','Nước Trái Cây Có Ga Vị Dứa 330ml',1,1,'2026-12-12 13:07:16'),
(18,18,'/uploads/products/Sparkling-soursop.png','Nước Trái Cây Có Ga Vị Mãng Cầu 330ml',1,1,'2026-12-12 13:07:16'),
(20,20,'/uploads/products/Sparkling-watermelon.png','Nước Trái Cây Có Ga Vị Dưa Hấu 330ml',1,1,'2026-12-12 13:07:16'),
(21,21,'/uploads/products/dau Pet bottle 500ml.png','Nước Ép Dâu Chai PET 500ml',1,1,'2026-12-12 13:07:16'),
(22,22,'/uploads/products/dua hau Pet bottle 500ml.png','Nước Ép Dưa Hấu Chai PET 500ml',1,1,'2026-12-12 13:07:16'),
(23,23,'/uploads/products/Passion Pet bottle 500ml.png','Nước Ép Chanh Dây Chai PET 500ml',1,1,'2026-12-12 13:07:16'),
(24,24,'/uploads/products/aloe Pet bottle 500ml.png','Nước Nha Đam Nguyên Miếng 500ml',1,1,'2026-12-12 13:07:16'),
(25,25,'/uploads/products/2.png','Thức Uống Sữa Tiệt Trùng 330ml',1,1,'2026-12-12 13:07:16'),
(26,26,'/uploads/products/6.png','Nước Tăng Lực Vitamin 250ml',1,1,'2026-12-12 13:07:16'),
(27,27,'/uploads/products/8.png','Cà Phê Sữa Đóng Lon 250ml',1,1,'2026-12-12 13:07:16'),
(28,28,'/uploads/products/9.png','Trà Lên Men Kombucha 330ml',1,1,'2026-12-12 13:07:16'),
(29,29,'/uploads/products/10.png','Nước Yến Chưng Đường Phèn 240ml',1,1,'2026-12-12 13:07:16'),
(30,30,'/uploads/products/11.png','Nước Hạt Chia & Hạt É 290ml',1,1,'2026-12-12 13:07:16'),
(54,1,'/uploads/products/coconut 490ml.png','Nước Dừa 490ml',1,1,'2026-12-14 07:39:55'),
(55,1,'/uploads/products/7682a4f6-c6c6-4db4-85e9-151747dbde6a.png','Nước Dừa 490ml',2,0,'2026-12-14 07:39:55'),
(56,1,'/uploads/products/54d13198-3aeb-4e26-befb-d59a39bd891d.png','Nước Dừa 490ml',3,0,'2026-12-14 07:39:55'),
(57,1,'/uploads/products/91770677-a93d-4d4e-aab9-060126f3531a.png','Nước Dừa 490ml',4,0,'2026-12-14 07:39:55'),
(58,1,'/uploads/products/16876fc7-d071-4036-99e1-52ef77b99a81.png','Nước Dừa 490ml',5,0,'2026-12-14 07:39:55'),
(59,1,'/uploads/products/26dea48c-bdbd-4c7d-871d-cca7a5d3d268.png','Nước Dừa 490ml',6,0,'2026-12-14 07:39:55'),
(117,31,'/uploads/products/efca61d1-6d0c-438b-b3ed-d15084a0cfbf.png','Nước dừa nguyên chất 490ml trong chai nhựa PET',1,1,'2026-12-18 09:34:22'),
(118,32,'/uploads/products/67847f0f-a439-410c-8290-f5220d2eeaf7.png','Nước dừa nguyên chất 490ml, lon nhôm.',1,1,'2026-12-18 09:35:05'),
(119,33,'/uploads/products/44c4c149-51df-4391-8b0b-456e9b8206ee.png','Nước dừa vị hạt dẻ cười, lon 490ml',1,1,'2026-12-18 09:35:23'),
(120,34,'/uploads/products/aa9edac8-9f40-4407-9d42-4c34dbdb1824.png','Nước dừa vị trà xanh Matcha, lon 490ml',1,1,'2026-12-18 09:35:36'),
(121,35,'/uploads/products/89ae4153-fd98-41df-b112-d03973c80c3e.png','Nước Dừa Vị Socola, lon 490ml',1,1,'2026-12-18 09:35:48'),
(122,36,'/uploads/products/df5f7b0c-c343-4cd0-bccf-36c2cb6d703b.png','Nước Dừa Có Cơm Dừa, lon 320ml',1,1,'2026-12-18 09:36:11'),
(123,38,'/uploads/products/790a71ca-711b-439e-9df5-01583a49c963.png','Nước Dừa Vị Dứa, Lon 330ml',1,1,'2026-12-18 09:36:28'),
(124,39,'/uploads/products/863d658b-8c55-44ee-a7a9-a7f9db830a33.png','Nước Dừa Vị Xoài 330ml',1,1,'2026-12-18 09:36:50'),
(125,40,'/uploads/products/c4fcafd3-d72f-41c6-be66-e4f14b0c0dd0.png','Nước Dừa Vị Chanh Dây, Lon 330ml',1,1,'2026-12-18 09:37:08'),
(126,41,'/uploads/products/aa5b1b82-ecd7-43dd-9e12-7124a9f9da5f.png','Nước Dừa Có Ga, Lon nhôm 320ml',1,1,'2026-12-18 09:37:37'),
(127,42,'/uploads/products/dc373eaa-53b6-4d48-8492-c0ec09e0d047.png','Nước Dừa Có Ga Vị Vải, Lon 330ml',1,1,'2026-12-18 09:37:50'),
(128,43,'/uploads/products/b4400d28-7b96-458a-92b6-0bb4d4dca680.png','Nước Dừa Có Ga Vị Việt Quất, Lon 330ml',1,1,'2026-12-18 09:38:01'),
(129,44,'/uploads/products/db1430a9-af3f-4eec-8d5e-0ebfdae8342e.png','Nước Dừa Có Ga Vị Dưa Hấu, Lon 330ml',1,1,'2026-12-18 09:38:12'),
(130,45,'/uploads/products/fba05d62-b27a-49b6-997a-b7248c161453.png','Nước Dừa Có Ga Vị Dứa, Lon 330ml',1,1,'2026-12-18 09:38:23'),
(131,37,'/uploads/products/626379b4-61ff-4c2b-b338-1010ac91fda2.png','Nước Dừa Có Cơm Dừa, lon 325ml',1,1,'2026-12-18 12:42:53')
ON DUPLICATE KEY UPDATE `image_url`=VALUES(`image_url`);

-- ------------------------------------------------------------
-- 15. product_certifications
-- ------------------------------------------------------------
-- (Không còn chứng nhận riêng: sản phẩm chọn chứng nhận từ thư viện, xem mục 15b.)

-- ------------------------------------------------------------
-- 15b. product_certificate_links (gắn mọi chứng nhận trong thư viện cho các sản phẩm,
--      giữ đúng cách hiển thị cũ: trước đây mọi sản phẩm đều hiện toàn bộ chứng nhận công ty)
-- ------------------------------------------------------------
INSERT IGNORE INTO `product_certificate_links` (`product_id`,`company_certification_id`,`sort_order`)
SELECT p.`id`, c.`id`,
       ROW_NUMBER() OVER (PARTITION BY p.`id` ORDER BY c.`id`)
FROM `products` p
CROSS JOIN `company_certifications` c
WHERE p.`deleted_at` IS NULL;

-- ------------------------------------------------------------
-- 16. product_category_mappings
-- ------------------------------------------------------------
INSERT INTO `product_category_mappings` (`product_id`,`category_id`,`is_primary`,`created_at`) VALUES
(1,1,1,'2026-12-14 07:39:55'),(2,1,1,'2026-12-12 13:07:16'),(3,1,1,'2026-12-12 13:07:16'),(4,1,1,'2026-12-12 13:07:16'),(5,1,1,'2026-12-12 13:07:16'),(6,1,1,'2026-12-12 13:07:16'),(7,1,1,'2026-12-12 13:07:16'),(8,1,1,'2026-12-12 13:07:16'),(9,1,1,'2026-12-12 13:07:16'),(10,1,1,'2026-12-12 13:07:16'),(11,1,1,'2026-12-12 13:07:16'),(12,1,1,'2026-12-12 13:07:16'),(13,1,1,'2026-12-12 13:07:16'),(14,1,1,'2026-12-12 13:07:16'),(15,2,1,'2026-12-12 13:07:16'),(16,2,1,'2026-12-12 13:07:16'),(17,2,1,'2026-12-12 13:07:16'),(18,2,1,'2026-12-12 13:07:16'),(19,2,1,'2026-12-18 07:33:44'),(20,2,1,'2026-12-12 13:07:16'),(21,3,1,'2026-12-12 13:07:16'),(22,3,1,'2026-12-12 13:07:16'),(23,3,1,'2026-12-12 13:07:16'),(24,5,1,'2026-12-12 13:07:16'),(25,4,1,'2026-12-12 13:07:16'),(26,6,1,'2026-12-12 13:07:16'),(27,7,1,'2026-12-12 13:07:16'),(28,8,1,'2026-12-12 13:07:16'),(29,9,1,'2026-12-12 13:07:16'),(31,1,1,'2026-12-18 09:34:22'),(32,1,1,'2026-12-18 09:35:05'),(33,1,1,'2026-12-18 09:35:23'),(34,1,1,'2026-12-18 09:35:36'),(35,1,1,'2026-12-18 09:35:48'),(36,1,1,'2026-12-18 09:36:11'),(37,1,1,'2026-12-18 12:42:53'),(38,1,1,'2026-12-18 09:36:28'),(39,1,1,'2026-12-18 09:36:50'),(40,1,1,'2026-12-18 09:37:08'),(41,1,1,'2026-12-18 09:37:37'),(42,1,1,'2026-12-18 09:37:50'),(43,1,1,'2026-12-18 09:38:01'),(44,1,1,'2026-12-18 09:38:12'),(45,1,1,'2026-12-18 09:38:23')
ON DUPLICATE KEY UPDATE `is_primary`=VALUES(`is_primary`);

-- ------------------------------------------------------------
-- 17. recruitment (schema mới có position_name_zh, requirements_zh, benefits_zh)
-- ------------------------------------------------------------
INSERT INTO `recruitment`
(`id`,`position_code`,`position_name`,`position_name_en`,`position_name_zh`,`department`,`location`,`employment_type`,`quantity`,`requirements`,`requirements_en`,`requirements_zh`,`benefits`,`benefits_en`,`benefits_zh`,`salary_min`,`salary_max`,`deadline`,`status`,`created_by`,`updated_by`,`created_at`,`updated_at`)
VALUES
(1,'QC-2026-01','Nhân Viên Kiểm Soát Chất Lượng (QC)','Quality Control (QC) Specialist',NULL,'Quality Assurance & Control','KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh','FULL_TIME',2,'Tốt nghiệp chuyên ngành Công nghệ thực phẩm hoặc liên quan; cẩn thận, nắm cơ bản về vệ sinh an toàn thực phẩm.','Degree in Food Technology or related field; detail-oriented with basic food safety knowledge.',NULL,'Lương thỏa thuận theo năng lực, phụ cấp cơm trưa, bảo hiểm đầy đủ theo quy định.','Competitive salary, lunch allowance, full statutory insurance.',NULL,10000000.00,14000000.00,'2026-12-31','CLOSED',3,3,'2026-12-12 13:07:16','2026-12-16 11:26:06'),
(2,'EXP-2026-02','Nhân Viên Xuất Nhập Khẩu & Chứng Từ','Import-Export & Documentation Executive',NULL,'Supply Chain & Export','TP. Hồ Chí Minh','FULL_TIME',1,'Biết đọc hiểu chứng từ xuất khẩu cơ bản, giao tiếp tiếng Anh ở mức làm việc được, kỹ năng phối hợp tốt.','Familiar with basic export documents, working-level English, strong coordination skills.',NULL,'Thưởng hiệu quả công việc, môi trường làm việc năng động, cơ hội gắn bó lâu dài.','Performance bonus, collaborative environment, long-term career growth.',NULL,12000000.00,16000000.00,'2027-01-15','CLOSED',3,3,'2026-12-12 13:07:16','2026-12-18 16:00:18')
ON DUPLICATE KEY UPDATE `position_name`=VALUES(`position_name`);

-- ------------------------------------------------------------
-- 18. recruitment_applications
-- ------------------------------------------------------------
INSERT INTO `recruitment_applications`
(`id`,`recruitment_id`,`full_name`,`email`,`phone`,`cover_letter`,`cv_url`,`status`,`internal_note`,`reviewed_by`,`reviewed_at`,`applied_at`,`updated_at`)
VALUES
(1,1,'Phạm Minh Anh','minhanh.qc@example.com','0912345678','Em có 1 năm kinh nghiệm kiểm tra cảm quan và hồ sơ lô hàng thực phẩm.','/uploads/cv/pham-minh-anh-cv.pdf','REVIEWING','Hồ sơ phù hợp vị trí QC, hẹn lịch trao đổi.',3,'2026-12-05 10:15:00','2026-12-12 13:07:16','2026-12-12 13:07:16'),
(2,2,'Nguyễn Nguyễn Văn','vn14122006@gmail.com','+84909715746','Kinh nghiệm: Mới tốt nghiệp / Dưới 1 năm','8252594a-e1cf-4b44-af32-b6f59077c11e.pdf','REJECTED','',NULL,'2026-12-12 14:18:06','2026-12-12 14:16:58','2026-12-12 14:18:06')
ON DUPLICATE KEY UPDATE `full_name`=VALUES(`full_name`);

-- ------------------------------------------------------------
-- 19. site_contents (schema mới — dump cũ không có)
-- Seed mẫu dựa trên ngữ cảnh website
-- ------------------------------------------------------------
INSERT INTO `site_contents`
(`id`,`section_key`,`title`,`title_en`,`title_zh`,`subtitle`,`subtitle_en`,`subtitle_zh`,`content`,`content_en`,`content_zh`,`media_url`,`button_text`,`button_text_en`,`button_text_zh`,`button_url`,`sort_order`,`is_active`,`updated_by`,`created_at`,`updated_at`)
VALUES
(1,'home_hero','Châu Giang Food — Nhà sản xuất đồ uống & thực phẩm đóng gói','Chau Giang Food — Beverage & Packaged Food Manufacturer',NULL,'Giải pháp OEM/ODM trọn gói cho thương hiệu của bạn','End-to-end OEM/ODM solutions for your brand',NULL,NULL,NULL,NULL,'/uploads/site/hero.jpg','Liên hệ tư vấn','Contact Us',NULL,'/contact',0,1,3,'2026-12-12 13:07:16','2026-12-12 13:07:16'),
(2,'home_about','Về Châu Giang Food','About Chau Giang Food',NULL,'Kinh nghiệm sản xuất đồ uống & thực phẩm đóng gói','Experience in beverage & packaged food manufacturing',NULL,'<p>Châu Giang Food chuyên sản xuất và gia công các dòng đồ uống: nước dừa, nước trái cây, nha đam, cà phê đóng lon, kombucha, nước yến...</p>','<p>Chau Giang Food specializes in manufacturing and private-label production of coconut water, fruit juices, aloe vera, canned coffee, kombucha, bird nest drinks...</p>',NULL,'/uploads/site/about.jpg','Xem thêm','Learn More',NULL,'/about',1,1,3,'2026-12-12 13:07:16','2026-12-12 13:07:16'),
(3,'home_services','Dịch vụ của chúng tôi','Our Services',NULL,'Gia công OEM/ODM, sản xuất nhãn riêng','OEM/ODM manufacturing, private label production',NULL,NULL,NULL,NULL,'/uploads/site/services.jpg','Xem dịch vụ','View Services',NULL,'/services',2,1,3,'2026-12-12 13:07:16','2026-12-12 13:07:16'),
(4,'home_news','Tin tức & Sự kiện','News & Events',NULL,'Cập nhật hoạt động và sự kiện của Châu Giang Food','Updates on Chau Giang Food activities and events',NULL,NULL,NULL,NULL,'/uploads/site/news.jpg','Xem tất cả','View All',NULL,'/news',3,1,3,'2026-12-12 13:07:16','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `title`=VALUES(`title`);

-- ------------------------------------------------------------
-- 20. site_banners (schema mới — dump cũ không có)
-- ------------------------------------------------------------
INSERT INTO `site_banners`
(`id`,`placement`,`tag`,`tag_en`,`tag_zh`,`title`,`title_en`,`title_zh`,`description`,`description_en`,`description_zh`,`image_url`,`mobile_image_url`,`button_text`,`button_text_en`,`button_text_zh`,`button_url`,`sort_order`,`is_active`,`start_at`,`end_at`,`updated_by`,`created_at`,`updated_at`)
VALUES
(1,'HOME_HERO','NHÀ SẢN XUẤT ĐỒ UỐNG','BEVERAGE MANUFACTURER',NULL,'Châu Giang Food','Chau Giang Food',NULL,'Giải pháp OEM/ODM trọn gói cho thương hiệu của bạn','End-to-end OEM/ODM solutions for your brand',NULL,'/uploads/banners/hero-1.jpg','/uploads/banners/hero-1-mobile.jpg','Liên hệ ngay','Contact Now',NULL,'/contact',0,1,NULL,NULL,3,'2026-12-12 13:07:16','2026-12-12 13:07:16'),
(2,'HOME_HERO','GIA CÔNG NHÃN RIÊNG','PRIVATE LABEL',NULL,'Đồng hành cùng thương hiệu của bạn','Partner with your brand',NULL,'Từ ý tưởng đến sản phẩm hoàn chỉnh','From concept to finished product',NULL,'/uploads/banners/hero-2.jpg',NULL,'Tìm hiểu thêm','Learn More',NULL,'/services',1,1,NULL,NULL,3,'2026-12-12 13:07:16','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `title`=VALUES(`title`);

-- ------------------------------------------------------------
-- 21. site_settings (schema mới đã seed sẵn 8 dòng — bổ sung thêm)
-- ------------------------------------------------------------
INSERT INTO `site_settings` (`setting_key`,`setting_value`,`setting_type`,`description`) VALUES
('site_name','Châu Giang Food','TEXT','Tên website'),
('default_language','vi','TEXT','Ngôn ngữ mặc định'),
('supported_languages','["vi","en","zh"]','JSON','Danh sách ngôn ngữ hỗ trợ'),
('contact_email','info@chaugiangfood.com','TEXT','Email liên hệ'),
('contact_phone','0903722771','TEXT','Số điện thoại liên hệ'),
('contact_address','KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh','TEXT','Địa chỉ công ty'),
('facebook_url','https://facebook.com/chaugiangfood','URL','Đường dẫn Facebook'),
('youtube_url','https://youtube.com/@chaugiangfood','URL','Đường dẫn YouTube'),
('seo_default_title','Châu Giang Food — Nhà sản xuất đồ uống & thực phẩm đóng gói','TEXT','SEO title mặc định'),
('seo_default_description','Châu Giang Food chuyên sản xuất và gia công đồ uống: nước dừa, nước trái cây, nha đam, cà phê đóng lon, kombucha.','TEXT','SEO description mặc định')
ON DUPLICATE KEY UPDATE `setting_value`=VALUES(`setting_value`);

-- ------------------------------------------------------------
-- 22. activity_logs
-- ------------------------------------------------------------
INSERT INTO `activity_logs`
(`id`,`user_id`,`action`,`entity_type`,`entity_id`,`description`,`ip_address`,`user_agent`,`created_at`)
VALUES
(1,3,'CREATE_PRODUCT','products',1,'Tạo sản phẩm Nước Dừa 490ml (CGF-COC-490-001)','127.0.0.1','Mozilla/5.0 SeedScript','2026-12-12 13:07:16')
ON DUPLICATE KEY UPDATE `description`=VALUES(`description`);

-- ------------------------------------------------------------
-- Restore settings
-- ------------------------------------------------------------
SET SQL_MODE = @OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS = @OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS = @OLD_UNIQUE_CHECKS;
SET SQL_NOTES = @OLD_SQL_NOTES;

-- ============================================================
-- HOÀN TẤT
-- ============================================================