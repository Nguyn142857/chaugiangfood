-- ============================================================
-- CHAUGIANG FOOD - DEVELOPMENT RESET SCRIPT
-- CẢNH BÁO: Xóa toàn bộ dữ liệu mẫu. Tuyệt đối KHÔNG chạy trên Production!
-- ============================================================

USE chaugiang_food;
SET NAMES utf8mb4;

SET SQL_SAFE_UPDATES = 0;
SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM activity_logs;
DELETE FROM site_settings;
DELETE FROM site_banners;
DELETE FROM site_contents;
DELETE FROM contact_requests;
DELETE FROM company_contacts;
DELETE FROM companies;
DELETE FROM recruitment_applications;
DELETE FROM recruitment;
DELETE FROM news_images;
DELETE FROM news;
DELETE FROM news_categories;
DELETE FROM service_images;
DELETE FROM services;
DELETE FROM product_certificate_links;
DELETE FROM company_certifications;  -- bảng mới
DELETE FROM product_certifications;
DELETE FROM product_images;
DELETE FROM product_category_mappings;
DELETE FROM products;
DELETE FROM categories;
DELETE FROM user_roles;
DELETE FROM users;

-- Chỉ reset AUTO_INCREMENT cho bảng có cột AUTO_INCREMENT
ALTER TABLE activity_logs AUTO_INCREMENT = 1;
ALTER TABLE site_settings AUTO_INCREMENT = 1;
ALTER TABLE site_banners AUTO_INCREMENT = 1;
ALTER TABLE site_contents AUTO_INCREMENT = 1;
ALTER TABLE contact_requests AUTO_INCREMENT = 1;
ALTER TABLE company_contacts AUTO_INCREMENT = 1;
ALTER TABLE companies AUTO_INCREMENT = 1;
ALTER TABLE recruitment_applications AUTO_INCREMENT = 1;
ALTER TABLE recruitment AUTO_INCREMENT = 1;
ALTER TABLE news_images AUTO_INCREMENT = 1;
ALTER TABLE news AUTO_INCREMENT = 1;
ALTER TABLE news_categories AUTO_INCREMENT = 1;
ALTER TABLE service_images AUTO_INCREMENT = 1;
ALTER TABLE services AUTO_INCREMENT = 1;
ALTER TABLE company_certifications AUTO_INCREMENT = 1;
ALTER TABLE product_certifications AUTO_INCREMENT = 1;
ALTER TABLE product_images AUTO_INCREMENT = 1;
ALTER TABLE products AUTO_INCREMENT = 1;
ALTER TABLE categories AUTO_INCREMENT = 1;
ALTER TABLE users AUTO_INCREMENT = 1;

SET FOREIGN_KEY_CHECKS = 1;
SET SQL_SAFE_UPDATES = 1;