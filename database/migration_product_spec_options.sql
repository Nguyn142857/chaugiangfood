-- ============================================================
-- Lựa chọn trong bảng thông số sản phẩm, quản lý trong admin (2026-12-19)
--  * production_models: nguyên liệu / mô hình sản xuất (OEM, ODM, OEM / ODM ...), tên VI/EN/ZH.
--  * shelf_life_options: các mốc hạn sử dụng (số tháng).
--  * Bỏ CHECK cố định trên products (chỉ cho OEM/ODM/OEM_ODM và 12/18/24 tháng);
--    backend kiểm tra theo 2 bảng trên.
--  * Nới products.production_model lên 20 ký tự cho mã mới.
-- Chạy TRƯỚC khi khởi động backend mới (ddl-auto=validate).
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

ALTER TABLE products
    DROP CHECK chk_products_shelf_life_months,
    DROP CHECK chk_products_production_model,
    MODIFY COLUMN production_model VARCHAR(20) NULL;
