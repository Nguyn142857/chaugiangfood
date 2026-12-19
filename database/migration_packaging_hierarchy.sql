-- ============================================================
-- Bao bì 4 cấp: Loại vỏ > Chất liệu > Kiểu > Dung tích (2026-12-19)
--  * packaging_kinds chỉ còn loại vỏ: "Lon", "Chai" (trước đây "Chai PET" gộp cả chất liệu;
--    mã pet đổi thành bottle).
--  * packaging_materials (mới): chất liệu thuộc một loại vỏ — Nhôm (Lon), PET (Chai).
--  * packaging_styles (mới): kiểu thuộc một chất liệu — Slim / Standard / Sleek (Nhôm), Vuông (PET).
--  * packaging_types thêm cột material; kind suy ra từ chất liệu; style là mã kiểu.
--  * Mã loại bao bì (CAN_330_SLEEK, ...) giữ nguyên nên products.packaging_type không đổi.
-- Chạy SAU migration_packaging_kinds.sql và TRƯỚC khi khởi động backend mới (ddl-auto=validate).
-- ============================================================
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

-- Loại vỏ: "Chai PET" -> "Chai" (mã pet -> bottle)
UPDATE packaging_kinds
SET code = 'bottle', name = 'Chai', name_en = 'bottle', name_zh = '瓶'
WHERE code = 'pet';
UPDATE packaging_types SET kind = 'bottle' WHERE kind = 'pet';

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

ALTER TABLE packaging_types
    ADD COLUMN material VARCHAR(20) NULL COMMENT 'Ma chat lieu (packaging_materials.code)' AFTER kind;
UPDATE packaging_types SET material = 'aluminium' WHERE kind = 'can';
UPDATE packaging_types SET material = 'pet' WHERE kind = 'bottle';
ALTER TABLE packaging_types MODIFY COLUMN material VARCHAR(20) NOT NULL COMMENT 'Ma chat lieu (packaging_materials.code)';
