-- ============================================================
-- CHAUGIANG FOOD - DATABASE SCHEMA (VI, EN, ZH)
-- Yêu cầu: MySQL 8.0.19+ (dùng row alias cho INSERT ... ON DUPLICATE KEY UPDATE)
-- Stack: Java Spring Boot + Vue.js 3 + MySQL 8.0+
-- Charset: utf8mb4 | Engine: InnoDB
-- ============================================================

DROP DATABASE IF EXISTS chaugiang_food;

CREATE DATABASE chaugiang_food
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE chaugiang_food;

SET NAMES utf8mb4;

-- ============================================================
-- 1. IDENTITY & RBAC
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
    must_change_password BOOLEAN NOT NULL DEFAULT TRUE,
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
-- 2. PRODUCT MANAGEMENT
-- ============================================================

CREATE TABLE categories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    name_zh VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    description TEXT NULL,
    description_en TEXT NULL,
    description_zh TEXT NULL,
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
    name_zh VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    short_description TEXT NULL,
    short_description_en TEXT NULL,
    short_description_zh TEXT NULL,
    description LONGTEXT NULL,
    description_en LONGTEXT NULL,
    description_zh LONGTEXT NULL,
    volume_ml INT UNSIGNED NULL,
    packing_specification VARCHAR(255) NULL,
    packing_specification_en VARCHAR(255) NULL,
    packing_specification_zh VARCHAR(255) NULL,
    selling_points TEXT NULL,
    selling_points_en TEXT NULL,
    selling_points_zh TEXT NULL,
    packaging_type VARCHAR(30) NULL COMMENT 'Loai lon/chai B2B, VD CAN_330_SLEEK; quyet dinh quy cach dong goi va MOQ',
    production_model VARCHAR(20) NULL COMMENT 'Nguyen lieu: OEM, ODM hoac OEM_ODM',
    shelf_life_months INT UNSIGNED NULL COMMENT 'Han su dung: 12, 18 hoac 24 thang',
    moq_quantity INT UNSIGNED NULL,
    moq_unit VARCHAR(50) NULL,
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
    CONSTRAINT chk_products_volume CHECK (volume_ml IS NULL OR volume_ml > 0),
    CONSTRAINT chk_products_moq CHECK (moq_quantity IS NULL OR moq_quantity > 0),
    INDEX idx_products_status_created (status, created_at),
    INDEX idx_products_featured (is_featured, status),
    INDEX idx_products_volume (volume_ml),
    INDEX idx_products_name (name),
    FULLTEXT INDEX ft_products_search (
        name, name_en, name_zh,
        short_description, short_description_en, short_description_zh,
        description, description_en, description_zh
    )
) ENGINE=InnoDB;

CREATE TABLE product_category_mappings (
    product_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    primary_product_id BIGINT UNSIGNED
    GENERATED ALWAYS AS (CASE WHEN is_primary = TRUE THEN product_id ELSE NULL END) VIRTUAL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id, category_id),
    UNIQUE KEY uq_pcm_one_primary (primary_product_id),
    CONSTRAINT fk_pcm_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pcm_category FOREIGN KEY (category_id) REFERENCES categories(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_pcm_category (category_id),
    INDEX idx_pcm_primary (product_id, is_primary)
) ENGINE=InnoDB;

CREATE TABLE product_images (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    primary_product_id BIGINT UNSIGNED
        GENERATED ALWAYS AS (CASE WHEN is_primary = TRUE THEN product_id ELSE NULL END) VIRTUAL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_images_one_primary (primary_product_id),
    CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_product_images_order (product_id, sort_order),
    INDEX idx_product_images_primary (product_id, is_primary)
) ENGINE=InnoDB;

CREATE TABLE product_certifications (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT UNSIGNED NOT NULL,
    cert_code VARCHAR(50) NOT NULL,
    cert_name VARCHAR(150) NOT NULL,
    issued_by VARCHAR(255) NULL,
    certificate_number VARCHAR(100) NULL,
    issued_date DATE NULL,
    valid_until DATE NULL,
    certificate_url VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_product_cert UNIQUE (product_id, cert_code),
    CONSTRAINT fk_product_cert_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_product_cert_code (cert_code)
) ENGINE=InnoDB;

CREATE TABLE company_certifications (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cert_code VARCHAR(50) NOT NULL,
    cert_name VARCHAR(150) NOT NULL,
    issued_by VARCHAR(255) NULL,
    certificate_number VARCHAR(100) NULL,
    issued_date DATE NULL,
    valid_until DATE NULL,
    certificate_url VARCHAR(500) NULL,
    notes VARCHAR(500) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_company_cert UNIQUE (cert_code, certificate_number)
) ENGINE=InnoDB;

-- Thư viện chứng nhận: sản phẩm chọn chứng nhận có sẵn (ảnh chỉ tải lên một lần ở company_certifications)
CREATE TABLE product_certificate_links (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id BIGINT UNSIGNED NOT NULL,
    company_certification_id BIGINT UNSIGNED NOT NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_product_certificate_link UNIQUE (product_id, company_certification_id),
    CONSTRAINT fk_product_certificate_link_product FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_product_certificate_link_cert FOREIGN KEY (company_certification_id)
        REFERENCES company_certifications(id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_product_certificate_link_cert (company_certification_id)
) ENGINE=InnoDB;

-- ============================================================
-- 3. SERVICE MANAGEMENT
-- ============================================================

CREATE TABLE services (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    title_en VARCHAR(255) NULL,
    title_zh VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    short_description TEXT NULL,
    short_description_en TEXT NULL,
    short_description_zh TEXT NULL,
    content LONGTEXT NULL,
    content_en LONGTEXT NULL,
    content_zh LONGTEXT NULL,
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
-- 4. NEWS & EVENTS
-- ============================================================

CREATE TABLE news_categories (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    name_en VARCHAR(255) NULL,
    name_zh VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    description TEXT NULL,
    description_en TEXT NULL,
    description_zh TEXT NULL,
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
    title_zh VARCHAR(255) NULL,
    slug VARCHAR(255) NOT NULL,
    summary TEXT NULL,
    summary_en TEXT NULL,
    summary_zh TEXT NULL,
    content LONGTEXT NOT NULL,
    content_en LONGTEXT NULL,
    content_zh LONGTEXT NULL,
    image_url VARCHAR(500) NULL,
    video_url VARCHAR(500) NULL,
    seo_title VARCHAR(255) NULL,
    seo_title_en VARCHAR(255) NULL,
    seo_title_zh VARCHAR(255) NULL,
    seo_description VARCHAR(500) NULL,
    seo_description_en VARCHAR(500) NULL,
    seo_description_zh VARCHAR(500) NULL,
    event_type VARCHAR(20) NOT NULL DEFAULT 'NEWS' COMMENT 'Ma loai noi dung (news_content_types.code)',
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
    FULLTEXT INDEX ft_news_search (
        title, title_en, title_zh,
        summary, summary_en, summary_zh,
        content, content_en, content_zh
    )
) ENGINE=InnoDB;

CREATE TABLE news_images (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    news_id BIGINT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    caption VARCHAR(255) NULL,
    caption_en VARCHAR(255) NULL,
    caption_zh VARCHAR(255) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_news_images_news FOREIGN KEY (news_id) REFERENCES news(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_news_images_order (news_id, sort_order)
) ENGINE=InnoDB;

-- ============================================================
-- 5. RECRUITMENT & APPLICATIONS
-- ============================================================

CREATE TABLE recruitment (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    position_code VARCHAR(50) NOT NULL,
    position_name VARCHAR(255) NOT NULL,
    position_name_en VARCHAR(255) NULL,
    position_name_zh VARCHAR(255) NULL,
    department VARCHAR(150) NULL,
    location VARCHAR(255) NULL,
    employment_type ENUM('FULL_TIME','PART_TIME','CONTRACT','INTERN') NOT NULL DEFAULT 'FULL_TIME',
    quantity INT UNSIGNED NOT NULL DEFAULT 1,
    requirements LONGTEXT NOT NULL,
    requirements_en LONGTEXT NULL,
    requirements_zh LONGTEXT NULL,
    benefits LONGTEXT NOT NULL,
    benefits_en LONGTEXT NULL,
    benefits_zh LONGTEXT NULL,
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
-- 6. B2B PARTNERS & CONTACT REQUESTS
-- ============================================================

CREATE TABLE companies (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    tax_code VARCHAR(50) NULL,
    country VARCHAR(100) NULL DEFAULT 'Vietnam',
    website VARCHAR(255) NULL,
    business_type ENUM('DISTRIBUTOR','OEM_ODM','RETAIL','EXPORT_PARTNER','OTHER') NOT NULL DEFAULT 'OTHER',
    notes TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_companies_name (company_name),
    INDEX idx_companies_country (country)
) ENGINE=InnoDB;

CREATE TABLE company_contacts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id BIGINT UNSIGNED NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    job_title VARCHAR(150) NULL,
    email VARCHAR(190) NULL,
    phone VARCHAR(25) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_company_contacts_company FOREIGN KEY (company_id) REFERENCES companies(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_company_contacts_email (email),
    INDEX idx_company_contacts_phone (phone)
) ENGINE=InnoDB;

CREATE TABLE contact_requests (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    company_id BIGINT UNSIGNED NULL,
    company_contact_id BIGINT UNSIGNED NULL,
    inquiry_type ENUM('GENERAL','WHOLESALE','OEM_ODM','CATALOG_SAMPLE') NOT NULL DEFAULT 'GENERAL',
    full_name VARCHAR(255) NOT NULL,
    company_name VARCHAR(255) NULL,
    phone VARCHAR(25) NOT NULL,
    email VARCHAR(190) NULL,
    subject VARCHAR(255) NULL,
    support_info TEXT NOT NULL,
    source_page VARCHAR(255) NULL,
    status ENUM('UNANSWERED','PROCESSING','ANSWERED','CLOSED') NOT NULL DEFAULT 'UNANSWERED',
    response_note TEXT NULL,
    responded_by BIGINT UNSIGNED NULL,
    sent_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responded_at DATETIME NULL,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_contact_requests_company FOREIGN KEY (company_id) REFERENCES companies(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_contact_requests_contact FOREIGN KEY (company_contact_id) REFERENCES company_contacts(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_contact_requests_responder FOREIGN KEY (responded_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_contact_requests_status_sent (status, sent_at),
    INDEX idx_contact_requests_type (inquiry_type),
    INDEX idx_contact_requests_phone (phone),
    INDEX idx_contact_requests_email (email)
) ENGINE=InnoDB;

-- ============================================================
-- 7. WEBSITE CONFIGURATION & BANNERS
-- ============================================================

CREATE TABLE site_contents (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    section_key VARCHAR(100) NOT NULL,
    title VARCHAR(255) NULL,
    title_en VARCHAR(255) NULL,
    title_zh VARCHAR(255) NULL,
    subtitle TEXT NULL,
    subtitle_en TEXT NULL,
    subtitle_zh TEXT NULL,
    content LONGTEXT NULL,
    content_en LONGTEXT NULL,
    content_zh LONGTEXT NULL,
    media_url VARCHAR(500) NULL,
    button_text VARCHAR(100) NULL,
    button_text_en VARCHAR(100) NULL,
    button_text_zh VARCHAR(100) NULL,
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

CREATE TABLE site_banners (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    placement VARCHAR(80) NOT NULL DEFAULT 'HOME_HERO',
    tag VARCHAR(100) NULL,
    tag_en VARCHAR(100) NULL,
    tag_zh VARCHAR(100) NULL,
    title VARCHAR(255) NULL,
    title_en VARCHAR(255) NULL,
    title_zh VARCHAR(255) NULL,
    description TEXT NULL,
    description_en TEXT NULL,
    description_zh TEXT NULL,
    image_url VARCHAR(500) NOT NULL,
    mobile_image_url VARCHAR(500) NULL,
    button_text VARCHAR(100) NULL,
    button_text_en VARCHAR(100) NULL,
    button_text_zh VARCHAR(100) NULL,
    button_url VARCHAR(500) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    start_at DATETIME NULL,
    end_at DATETIME NULL,
    updated_by BIGINT UNSIGNED NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_site_banners_updater FOREIGN KEY (updated_by) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_site_banners_placement_active (placement, is_active, sort_order)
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
-- 8. SYSTEM ADMINISTRATION & AUDIT LOG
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
-- 9. INITIAL RBAC DATA & SITE SETTINGS
-- ============================================================

INSERT INTO roles (code, name, description, is_system) VALUES
('SUPER_ADMIN', 'Super Administrator', 'Toàn quyền quản trị hệ thống', TRUE),
('ADMIN', 'Administrator', 'Quản lý các chức năng vận hành được cấp quyền', TRUE),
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
('CUSTOMER_MANAGE', 'Quản lý liên hệ & đối tác', 'CUSTOMERS', 'Xem và phản hồi yêu cầu liên hệ B2B'),
('SITE_CONTENT_MANAGE', 'Quản lý nội dung website', 'SITE_CONTENTS', 'Quản lý banner và nội dung trang public'),
('SITE_SETTINGS_MANAGE', 'Quản lý cấu hình website', 'SITE_SETTINGS', 'Quản lý thông tin cấu hình'),
('ACTIVITY_LOG_VIEW', 'Xem nhật ký hoạt động', 'ACTIVITY_LOGS', 'Theo dõi thao tác quản trị');

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r CROSS JOIN permissions p
WHERE r.code = 'SUPER_ADMIN';

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r
JOIN permissions p ON p.code IN (
    'DASHBOARD_VIEW',
    'USER_VIEW',
    'PRODUCT_VIEW','PRODUCT_CREATE','PRODUCT_UPDATE','PRODUCT_DELETE',
    'CATEGORY_MANAGE','SERVICE_MANAGE',
    'NEWS_VIEW','NEWS_CREATE','NEWS_UPDATE','NEWS_DELETE',
    'RECRUITMENT_MANAGE','APPLICATION_MANAGE','CUSTOMER_MANAGE',
    'SITE_CONTENT_MANAGE','SITE_SETTINGS_MANAGE','ACTIVITY_LOG_VIEW'
) WHERE r.code = 'ADMIN';

INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id FROM roles r
JOIN permissions p ON p.code IN (
    'DASHBOARD_VIEW',
    'PRODUCT_VIEW','PRODUCT_CREATE','PRODUCT_UPDATE',
    'CATEGORY_MANAGE','SERVICE_MANAGE',
    'NEWS_VIEW','NEWS_CREATE','NEWS_UPDATE',
    'SITE_CONTENT_MANAGE'
) WHERE r.code = 'EDITOR';

INSERT INTO site_settings (setting_key, setting_value, setting_type, description) VALUES
('site_name', 'Châu Giang Food', 'TEXT', 'Tên website'),
('default_language', 'vi', 'TEXT', 'Ngôn ngữ mặc định'),
('supported_languages', '["vi","en","zh"]', 'JSON', 'Danh sách ngôn ngữ hỗ trợ'),
('contact_email', '', 'TEXT', 'Email liên hệ'),
('contact_phone', '', 'TEXT', 'Số điện thoại liên hệ'),
('contact_address', '', 'TEXT', 'Địa chỉ công ty'),
('facebook_url', '', 'URL', 'Đường dẫn Facebook'),
('youtube_url', '', 'URL', 'Đường dẫn YouTube');

-- ============================================================
-- LOẠI VỎ (Lon, Chai PET, ...) — packaging_types.kind lưu mã
-- ============================================================
CREATE TABLE IF NOT EXISTS packaging_kinds (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NULL,
    name_zh VARCHAR(100) NULL,
    unit VARCHAR(30) NOT NULL,
    unit_en VARCHAR(30) NULL,
    unit_zh VARCHAR(30) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_packaging_kinds_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO packaging_kinds (code, name, name_en, name_zh, unit, unit_en, unit_zh, sort_order) VALUES
    ('can', 'Lon', 'can', '罐', 'lon', 'cans', '罐', 10),
    ('bottle', 'Chai', 'bottle', '瓶', 'chai', 'bottles', '瓶', 20)
ON DUPLICATE KEY UPDATE code = code;

-- Chất liệu (thuộc loại vỏ) và kiểu (thuộc chất liệu)
CREATE TABLE IF NOT EXISTS packaging_materials (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL,
    kind_code VARCHAR(20) NOT NULL COMMENT 'Ma loai vo (packaging_kinds.code)',
    name VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NULL,
    name_zh VARCHAR(100) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_packaging_materials_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS packaging_styles (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL,
    material_code VARCHAR(20) NOT NULL COMMENT 'Ma chat lieu (packaging_materials.code)',
    name VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NULL,
    name_zh VARCHAR(100) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_packaging_styles_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO packaging_materials (code, kind_code, name, name_en, name_zh, sort_order) VALUES
    ('aluminium', 'can', 'nhôm', 'aluminium', '铝', 10),
    ('pet', 'bottle', 'PET', 'PET', 'PET', 20)
ON DUPLICATE KEY UPDATE code = code;

INSERT INTO packaging_styles (code, material_code, name, name_en, name_zh, sort_order) VALUES
    ('slim', 'aluminium', 'Slim', 'Slim', '细高罐', 10),
    ('standard', 'aluminium', 'Standard', 'Standard', '标准罐', 20),
    ('sleek', 'aluminium', 'Sleek', 'Sleek', '时尚罐', 30),
    ('square', 'pet', 'Vuông', 'Square', '方瓶', 40)
ON DUPLICATE KEY UPDATE code = code;


-- ============================================================
-- LOẠI LON / CHAI (quy cách đóng gói B2B + MOQ), quản lý trong admin
-- products.packaging_type lưu mã (packaging_types.code)
-- ============================================================
CREATE TABLE IF NOT EXISTS packaging_types (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    kind VARCHAR(20) NOT NULL COMMENT 'Ma loai vo (packaging_kinds.code)',
    material VARCHAR(20) NOT NULL COMMENT 'Ma chat lieu (packaging_materials.code)',
    size_ml INT NOT NULL,
    style VARCHAR(20) NULL COMMENT 'slim | standard | sleek | square',
    container_feet INT NULL COMMENT '20 hoac 40; NULL khi chua co so lieu container',
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_packaging_types_code UNIQUE (code),
    CONSTRAINT chk_packaging_types_size CHECK (size_ml > 0),
    CONSTRAINT chk_packaging_types_container CHECK (container_feet IS NULL OR container_feet IN (20, 40))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

CREATE TABLE IF NOT EXISTS packaging_type_options (
    packaging_type_id BIGINT UNSIGNED NOT NULL,
    sort_order INT NOT NULL,
    units_per_carton INT NOT NULL,
    cartons_per_container INT NULL,
    PRIMARY KEY (packaging_type_id, sort_order),
    CONSTRAINT fk_packaging_type_options_type FOREIGN KEY (packaging_type_id)
        REFERENCES packaging_types (id) ON DELETE CASCADE,
    CONSTRAINT chk_packaging_type_options_units CHECK (units_per_carton > 0),
    CONSTRAINT chk_packaging_type_options_cartons CHECK (cartons_per_container IS NULL OR cartons_per_container > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

INSERT INTO packaging_types (code, kind, material, size_ml, style, container_feet, sort_order) VALUES
    ('CAN_250_SLIM',     'can', 'aluminium', 250, 'slim',     20, 10),
    ('CAN_330_STANDARD', 'can', 'aluminium', 330, 'standard', 20, 20),
    ('CAN_330_SLEEK',    'can', 'aluminium', 330, 'sleek',    20, 30),
    ('CAN_500_SLEEK',    'can', 'aluminium', 500, 'sleek',    20, 40),
    ('PET_250',          'bottle', 'pet', 250, NULL,       20, 50),
    ('PET_450',          'bottle', 'pet', 450, NULL,       40, 60),
    ('PET_500_SQUARE',   'bottle', 'pet', 500, 'square',   20, 70),
    ('CAN_240',          'can', 'aluminium', 240, NULL,     NULL, 80),
    ('CAN_320',          'can', 'aluminium', 320, NULL,     NULL, 90),
    ('CAN_325',          'can', 'aluminium', 325, NULL,     NULL, 100),
    ('CAN_490',          'can', 'aluminium', 490, NULL,     NULL, 110),
    ('PET_490',          'bottle', 'pet', 490, NULL,     NULL, 120),
    ('PET_500',          'bottle', 'pet', 500, NULL,     NULL, 130)
ON DUPLICATE KEY UPDATE code = code;

INSERT IGNORE INTO packaging_type_options (packaging_type_id, sort_order, units_per_carton, cartons_per_container)
SELECT t.id, o.sort_order, o.units, o.cartons
FROM packaging_types t
JOIN (
    SELECT 'CAN_250_SLIM' AS code, 0 AS sort_order, 24 AS units, 3090 AS cartons
    UNION ALL SELECT 'CAN_250_SLIM', 1, 12, 5760
    UNION ALL SELECT 'CAN_330_STANDARD', 0, 24, 2377
    UNION ALL SELECT 'CAN_330_SLEEK', 0, 24, 2220
    UNION ALL SELECT 'CAN_330_SLEEK', 1, 12, 4500
    UNION ALL SELECT 'CAN_500_SLEEK', 0, 24, 1530
    UNION ALL SELECT 'CAN_500_SLEEK', 1, 12, 3000
    UNION ALL SELECT 'PET_250', 0, 24, 2548
    UNION ALL SELECT 'PET_450', 0, 24, 2210
    UNION ALL SELECT 'PET_500_SQUARE', 0, 20, 2800
    UNION ALL SELECT 'CAN_240', 0, 24, NULL
    UNION ALL SELECT 'PET_500', 0, 24, NULL
) o ON o.code = t.code;

-- ============================================================
-- LỰA CHỌN TRONG BẢNG THÔNG SỐ SẢN PHẨM (quản lý trong admin)
-- products.production_model lưu mã (production_models.code),
-- products.shelf_life_months lưu số tháng (shelf_life_options.months)
-- ============================================================
CREATE TABLE IF NOT EXISTS production_models (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NULL,
    name_zh VARCHAR(100) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_production_models_code UNIQUE (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS shelf_life_options (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    months INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_shelf_life_options_months UNIQUE (months),
    CONSTRAINT chk_shelf_life_options_months CHECK (months > 0 AND months <= 120)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO production_models (code, name, name_en, name_zh, sort_order) VALUES
    ('OEM', 'OEM', 'OEM', 'OEM', 10),
    ('ODM', 'ODM', 'ODM', 'ODM', 20),
    ('OEM_ODM', 'OEM / ODM', 'OEM / ODM', 'OEM / ODM', 30)
ON DUPLICATE KEY UPDATE code = code;

INSERT IGNORE INTO shelf_life_options (months) VALUES (12), (18), (24);

-- ============================================================
-- LOẠI NỘI DUNG BÀI VIẾT (quản lý trong admin)
-- news.event_type lưu mã (news_content_types.code); trang chi tiết /home/blog/{url_slug}/{slug}
-- ============================================================
CREATE TABLE IF NOT EXISTS news_content_types (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL,
    url_slug VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NULL,
    name_zh VARCHAR(100) NULL,
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_news_content_types_code UNIQUE (code),
    CONSTRAINT uq_news_content_types_url_slug UNIQUE (url_slug)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO news_content_types (code, url_slug, name, name_en, name_zh, sort_order) VALUES
    ('NEWS', 'news', 'Tin tức', 'News', '新闻', 10),
    ('EVENT', 'event', 'Sự kiện', 'Event', '活动', 20)
ON DUPLICATE KEY UPDATE code = code;
