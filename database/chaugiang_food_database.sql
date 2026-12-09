-- ============================================================
-- CHAUGIANG FOOD - DATABASE
-- Stack: Java Spring Boot + Vue.js 3 + MySQL 8.0+
-- Charset: utf8mb4 | Engine: InnoDB
-- ============================================================

CREATE DATABASE IF NOT EXISTS chaugiang_food
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE chaugiang_food;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- Drop tables in dependency-safe order (uncomment only when rebuilding)
-- DROP TABLE IF EXISTS activity_logs;
-- DROP TABLE IF EXISTS site_settings;
-- DROP TABLE IF EXISTS site_contents;
-- DROP TABLE IF EXISTS recruitment_applications;
-- DROP TABLE IF EXISTS recruitment;
-- DROP TABLE IF EXISTS customers;
-- DROP TABLE IF EXISTS news;
-- DROP TABLE IF EXISTS news_categories;
-- DROP TABLE IF EXISTS service_images;
-- DROP TABLE IF EXISTS services;
-- DROP TABLE IF EXISTS product_images;
-- DROP TABLE IF EXISTS product_category_mappings;
-- DROP TABLE IF EXISTS products;
-- DROP TABLE IF EXISTS categories;
-- DROP TABLE IF EXISTS role_permissions;
-- DROP TABLE IF EXISTS permissions;
-- DROP TABLE IF EXISTS user_roles;
-- DROP TABLE IF EXISTS roles;
-- DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 1. USERS & RBAC
-- SUPER_ADMIN is the highest system role.
-- Enforce "only SUPER_ADMIN can manage manager accounts" in
-- Spring Security/service layer, not only in the Vue interface.
-- ============================================================

CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(190) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(25) NULL,
    position VARCHAR(150) NULL,
    avatar_url VARCHAR(500) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    last_login_at DATETIME NULL,
    created_by BIGINT UNSIGNED NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT fk_users_created_by FOREIGN KEY (created_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_users_updated_by FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_users_active (is_active),
    INDEX idx_users_deleted_at (deleted_at)
) ENGINE=InnoDB;

CREATE TABLE roles (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(255) NULL,
    is_system BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_roles_code UNIQUE (code)
) ENGINE=InnoDB;

CREATE TABLE permissions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(100) NOT NULL,
    name VARCHAR(150) NOT NULL,
    module VARCHAR(80) NOT NULL,
    description VARCHAR(255) NULL,
    CONSTRAINT uq_permissions_code UNIQUE (code),
    INDEX idx_permissions_module (module)
) ENGINE=InnoDB;

CREATE TABLE user_roles (
    user_id BIGINT UNSIGNED NOT NULL,
    role_id BIGINT UNSIGNED NOT NULL,
    assigned_by BIGINT UNSIGNED NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id) REFERENCES roles(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_user_roles_assigner FOREIGN KEY (assigned_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE role_permissions (
    role_id BIGINT UNSIGNED NOT NULL,
    permission_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_role_permissions_role FOREIGN KEY (role_id) REFERENCES roles(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_role_permissions_permission FOREIGN KEY (permission_id) REFERENCES permissions(id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 2. PRODUCT CATEGORIES & PRODUCTS
-- A product can belong to multiple categories.
-- ============================================================

CREATE TABLE categories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    description TEXT NULL,
    description_en TEXT NULL,
    image_url VARCHAR(500) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_by BIGINT UNSIGNED NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_categories_slug UNIQUE (slug),
    CONSTRAINT fk_categories_created_by FOREIGN KEY (created_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_categories_updated_by FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_categories_active_sort (is_active, sort_order)
) ENGINE=InnoDB;

CREATE TABLE products (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(100) NOT NULL,
    name VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    short_description TEXT NULL,
    short_description_en TEXT NULL,
    description LONGTEXT NULL,
    description_en LONGTEXT NULL,
    price DECIMAL(15,2) NULL,
    stock_quantity INT UNSIGNED NOT NULL DEFAULT 0,
    manufacturer VARCHAR(255) NULL,
    raw_materials TEXT NULL,
    raw_materials_en TEXT NULL,
    volume VARCHAR(100) NULL,
    packing_specification VARCHAR(255) NULL,
    safety_certificate VARCHAR(500) NULL,
    place_of_origin VARCHAR(255) NULL,
    shelf_life VARCHAR(150) NULL,
    sales_locations TEXT NULL,
    selling_points TEXT NULL,
    selling_points_en TEXT NULL,
    payment_terms VARCHAR(500) NULL,
    moq VARCHAR(100) NULL,
    thumbnail_url VARCHAR(500) NULL,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    status ENUM('DRAFT','ACTIVE','INACTIVE','OUT_OF_STOCK') NOT NULL DEFAULT 'DRAFT',
    created_by BIGINT UNSIGNED NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    CONSTRAINT uq_products_sku UNIQUE (sku),
    CONSTRAINT uq_products_slug UNIQUE (slug),
    CONSTRAINT fk_products_created_by FOREIGN KEY (created_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_products_updated_by FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_products_price CHECK (price IS NULL OR price >= 0),
    INDEX idx_products_status_created (status, created_at),
    INDEX idx_products_featured (is_featured, status),
    INDEX idx_products_name (name),
    FULLTEXT INDEX ft_products_search (name, name_en, short_description, short_description_en, description, description_en)
) ENGINE=InnoDB;

CREATE TABLE product_category_mappings (
    product_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    category_name VARCHAR(255) NULL,
    category_name_en VARCHAR(255) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id, category_id),
    CONSTRAINT fk_pcm_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pcm_category FOREIGN KEY (category_id) REFERENCES categories(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_pcm_category (category_id)
) ENGINE=InnoDB;

CREATE TABLE product_images (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_product_images_order (product_id, sort_order)
) ENGINE=InnoDB;

-- ============================================================
-- 3. SERVICES
-- ============================================================

CREATE TABLE services (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    title_en VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    short_description TEXT NULL,
    short_description_en TEXT NULL,
    content LONGTEXT NULL,
    content_en LONGTEXT NULL,
    thumbnail_url VARCHAR(500) NULL,
    status ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
    sort_order INT NOT NULL DEFAULT 0,
    published_at DATETIME NULL,
    created_by BIGINT UNSIGNED NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_services_slug UNIQUE (slug),
    CONSTRAINT fk_services_created_by FOREIGN KEY (created_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_services_updated_by FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_services_status_published (status, published_at)
) ENGINE=InnoDB;

CREATE TABLE service_images (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    service_id BIGINT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_service_images_service FOREIGN KEY (service_id) REFERENCES services(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_service_images_order (service_id, sort_order)
) ENGINE=InnoDB;

-- ============================================================
-- 4. NEWS CATEGORIES, NEWS & EVENTS
-- One news article belongs to zero or one news category.
-- ============================================================

CREATE TABLE news_categories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    description TEXT NULL,
    description_en TEXT NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_news_categories_slug UNIQUE (slug),
    INDEX idx_news_categories_active_sort (is_active, sort_order)
) ENGINE=InnoDB;

CREATE TABLE news (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    news_category_id BIGINT UNSIGNED NULL,
    author_id BIGINT UNSIGNED NULL,
    title VARCHAR(255) NOT NULL,
    title_en VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    summary TEXT NULL,
    summary_en TEXT NULL,
    content LONGTEXT NOT NULL,
    content_en LONGTEXT NULL,
    image_url VARCHAR(500) NULL,
    video_url VARCHAR(500) NULL,
    event_type ENUM('NEWS','EVENT') NOT NULL DEFAULT 'NEWS',
    status ENUM('DRAFT','PUBLISHED','ARCHIVED') NOT NULL DEFAULT 'DRAFT',
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    published_at DATETIME NULL,
    created_by BIGINT UNSIGNED NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,
    CONSTRAINT uq_news_slug UNIQUE (slug),
    CONSTRAINT fk_news_category FOREIGN KEY (news_category_id) REFERENCES news_categories(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_news_author FOREIGN KEY (author_id) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_news_created_by FOREIGN KEY (created_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_news_updated_by FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_news_publication (status, published_at),
    INDEX idx_news_category (news_category_id),
    INDEX idx_news_type (event_type),
    FULLTEXT INDEX ft_news_search (title, title_en, summary, summary_en, content, content_en)
) ENGINE=InnoDB;

-- ============================================================
-- 5. RECRUITMENT & APPLICATIONS
-- ============================================================

CREATE TABLE recruitment (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    position_code VARCHAR(50) NOT NULL,
    position_name VARCHAR(255) NOT NULL,
    position_name_en VARCHAR(255) NULL,
    department VARCHAR(150) NULL,
    location VARCHAR(255) NULL,
    employment_type ENUM('FULL_TIME','PART_TIME','CONTRACT','INTERN') NOT NULL DEFAULT 'FULL_TIME',
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    requirements LONGTEXT NOT NULL,
    requirements_en LONGTEXT NULL,
    benefits LONGTEXT NOT NULL,
    benefits_en LONGTEXT NULL,
    salary_min DECIMAL(15,2) NULL,
    salary_max DECIMAL(15,2) NULL,
    deadline DATE NULL,
    status ENUM('DRAFT','OPEN','CLOSED') NOT NULL DEFAULT 'DRAFT',
    created_by BIGINT UNSIGNED NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_recruitment_position_code UNIQUE (position_code),
    CONSTRAINT fk_recruitment_created_by FOREIGN KEY (created_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_recruitment_updated_by FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT chk_recruitment_salary CHECK (
        (salary_min IS NULL OR salary_min >= 0) AND
        (salary_max IS NULL OR salary_max >= 0) AND
        (salary_min IS NULL OR salary_max IS NULL OR salary_max >= salary_min)
    ),
    INDEX idx_recruitment_status_deadline (status, deadline)
) ENGINE=InnoDB;

CREATE TABLE recruitment_applications (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    recruitment_id BIGINT UNSIGNED NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(190) NOT NULL,
    phone VARCHAR(25) NOT NULL,
    cover_letter TEXT NULL,
    cv_url VARCHAR(500) NULL,
    status ENUM('NEW','REVIEWING','INTERVIEW','ACCEPTED','REJECTED','WITHDRAWN')
        NOT NULL DEFAULT 'NEW',
    internal_note TEXT NULL,
    reviewed_by BIGINT UNSIGNED NULL,
    reviewed_at DATETIME NULL,
    applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_applications_recruitment FOREIGN KEY (recruitment_id) REFERENCES recruitment(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_applications_reviewer FOREIGN KEY (reviewed_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_applications_job_status (recruitment_id, status),
    INDEX idx_applications_applied_at (applied_at)
) ENGINE=InnoDB;

-- ============================================================
-- 6. CUSTOMER CONTACT / SUPPORT REQUESTS
-- ============================================================

CREATE TABLE customers (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(25) NOT NULL,
    email VARCHAR(190) NULL,
    subject VARCHAR(255) NULL,
    support_info TEXT NOT NULL,
    source_page VARCHAR(255) NULL,
    status ENUM('UNANSWERED','PROCESSING','ANSWERED','CLOSED')
        NOT NULL DEFAULT 'UNANSWERED',
    response_note TEXT NULL,
    responded_by BIGINT UNSIGNED NULL,
    sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responded_at DATETIME NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_customers_responder FOREIGN KEY (responded_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_customers_status_sent (status, sent_at),
    INDEX idx_customers_phone (phone),
    INDEX idx_customers_email (email)
) ENGINE=InnoDB;

-- ============================================================
-- 7. PUBLIC WEBSITE CONTENT: banners, about, contact, sections
-- ============================================================

CREATE TABLE site_contents (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    section_key VARCHAR(100) NOT NULL,
    title VARCHAR(255) NULL,
    title_en VARCHAR(255) NULL,
    subtitle TEXT NULL,
    subtitle_en TEXT NULL,
    content LONGTEXT NULL,
    content_en LONGTEXT NULL,
    media_url VARCHAR(500) NULL,
    button_text VARCHAR(100) NULL,
    button_text_en VARCHAR(100) NULL,
    button_url VARCHAR(500) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_site_contents_section_key UNIQUE (section_key),
    CONSTRAINT fk_site_contents_updater FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_site_contents_active_sort (is_active, sort_order)
) ENGINE=InnoDB;

CREATE TABLE site_settings (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) NOT NULL,
    setting_value TEXT NULL,
    setting_type ENUM('TEXT','NUMBER','BOOLEAN','JSON','URL') NOT NULL DEFAULT 'TEXT',
    description VARCHAR(255) NULL,
    updated_by BIGINT UNSIGNED NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_site_settings_key UNIQUE (setting_key),
    CONSTRAINT fk_site_settings_updater FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 8. ADMIN ACTIVITY LOG
-- Record important manager actions for traceability.
-- ============================================================

CREATE TABLE activity_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(100) NULL,
    entity_id BIGINT UNSIGNED NULL,
    description TEXT NULL,
    ip_address VARCHAR(45) NULL,
    user_agent VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_activity_logs_user FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_activity_user_created (user_id, created_at),
    INDEX idx_activity_entity (entity_type, entity_id),
    INDEX idx_activity_created (created_at)
) ENGINE=InnoDB;

-- ============================================================
-- 9. INITIAL RBAC DATA
-- Create the first SUPER_ADMIN user separately and securely.
-- Never insert a plain-text password into password_hash.
-- ============================================================

INSERT INTO roles (code, name, description, is_system) VALUES
('SUPER_ADMIN', 'Super Administrator', 'Toàn quyền quản trị hệ thống', TRUE),
('ADMIN', 'Administrator', 'Quản lý các chức năng được cấp quyền', TRUE),
('EDITOR', 'Content Editor', 'Biên tập nội dung website', TRUE);

INSERT INTO permissions (code, name, module, description) VALUES
('DASHBOARD_VIEW', 'Xem trang tổng quan', 'DASHBOARD', 'Truy cập dashboard quản trị'),
('USER_VIEW', 'Xem tài khoản', 'USERS', 'Xem danh sách tài khoản quản trị'),
('USER_CREATE', 'Tạo tài khoản', 'USERS', 'Tạo tài khoản quản trị'),
('USER_UPDATE', 'Cập nhật tài khoản', 'USERS', 'Cập nhật tài khoản quản trị'),
('USER_DELETE', 'Khóa tài khoản', 'USERS', 'Khóa hoặc vô hiệu hóa tài khoản'),
('ROLE_MANAGE', 'Quản lý vai trò và quyền', 'RBAC', 'Quản lý role và permission'),
('PRODUCT_VIEW', 'Xem sản phẩm', 'PRODUCTS', 'Xem danh sách sản phẩm'),
('PRODUCT_CREATE', 'Thêm sản phẩm', 'PRODUCTS', 'Tạo sản phẩm'),
('PRODUCT_UPDATE', 'Sửa sản phẩm', 'PRODUCTS', 'Cập nhật sản phẩm'),
('PRODUCT_DELETE', 'Xóa sản phẩm', 'PRODUCTS', 'Xóa hoặc ẩn sản phẩm'),
('CATEGORY_MANAGE', 'Quản lý danh mục', 'CATEGORIES', 'Quản lý danh mục sản phẩm'),
('SERVICE_MANAGE', 'Quản lý dịch vụ', 'SERVICES', 'Thêm, sửa, xóa, xuất bản dịch vụ'),
('NEWS_VIEW', 'Xem tin tức', 'NEWS', 'Xem danh sách tin tức và sự kiện'),
('NEWS_CREATE', 'Thêm tin tức', 'NEWS', 'Tạo tin tức và sự kiện'),
('NEWS_UPDATE', 'Sửa tin tức', 'NEWS', 'Cập nhật tin tức và sự kiện'),
('NEWS_DELETE', 'Xóa tin tức', 'NEWS', 'Xóa hoặc ẩn tin tức'),
('RECRUITMENT_MANAGE', 'Quản lý tuyển dụng', 'RECRUITMENT', 'Quản lý vị trí tuyển dụng'),
('APPLICATION_MANAGE', 'Quản lý hồ sơ ứng tuyển', 'APPLICATIONS', 'Xem và xử lý hồ sơ ứng tuyển'),
('CUSTOMER_MANAGE', 'Quản lý liên hệ', 'CUSTOMERS', 'Xem và phản hồi yêu cầu liên hệ'),
('SITE_CONTENT_MANAGE', 'Quản lý nội dung website', 'SITE_CONTENTS', 'Quản lý banner và nội dung trang public'),
('SITE_SETTINGS_MANAGE', 'Quản lý cấu hình website', 'SITE_SETTINGS', 'Quản lý thông tin cấu hình'),
('ACTIVITY_LOG_VIEW', 'Xem nhật ký hoạt động', 'ACTIVITY_LOGS', 'Theo dõi thao tác quản trị');

-- SUPER_ADMIN receives every permission.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r CROSS JOIN permissions p
WHERE r.code = 'SUPER_ADMIN';

-- ADMIN gets operational permissions, but not account/role administration.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
    'DASHBOARD_VIEW',
    'USER_VIEW',
    'PRODUCT_VIEW','PRODUCT_CREATE','PRODUCT_UPDATE','PRODUCT_DELETE',
    'CATEGORY_MANAGE','SERVICE_MANAGE',
    'NEWS_VIEW','NEWS_CREATE','NEWS_UPDATE','NEWS_DELETE',
    'RECRUITMENT_MANAGE','APPLICATION_MANAGE','CUSTOMER_MANAGE',
    'SITE_CONTENT_MANAGE','SITE_SETTINGS_MANAGE','ACTIVITY_LOG_VIEW'
)
WHERE r.code = 'ADMIN';

-- EDITOR can manage content, but cannot manage users, roles or settings.
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.code IN (
    'DASHBOARD_VIEW',
    'PRODUCT_VIEW','PRODUCT_CREATE','PRODUCT_UPDATE',
    'CATEGORY_MANAGE','SERVICE_MANAGE',
    'NEWS_VIEW','NEWS_CREATE','NEWS_UPDATE',
    'SITE_CONTENT_MANAGE'
)
WHERE r.code = 'EDITOR';

-- ============================================================
-- 10. OPTIONAL DEFAULT SITE SETTINGS
-- ============================================================

INSERT INTO site_settings (setting_key, setting_value, setting_type, description) VALUES
('site_name', 'Châu Giang Food', 'TEXT', 'Tên website'),
('default_language', 'vi', 'TEXT', 'Ngôn ngữ mặc định'),
('supported_languages', '[\"vi\",\"en\"]', 'JSON', 'Danh sách ngôn ngữ hỗ trợ'),
('contact_email', '', 'TEXT', 'Email liên hệ'),
('contact_phone', '', 'TEXT', 'Số điện thoại liên hệ'),
('contact_address', '', 'TEXT', 'Địa chỉ công ty'),
('facebook_url', '', 'URL', 'Đường dẫn Facebook'),
('youtube_url', '', 'URL', 'Đường dẫn YouTube');

-- ============================================================
-- END
-- ============================================================
