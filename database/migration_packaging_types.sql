-- ============================================================
-- Loại lon / chai quản lý trong admin (2026-12-19)
--  * Trước đây danh sách loại bao bì viết cứng trong code (packagingTypes.ts + ProductSpecCodes).
--  * Nay lưu ở bảng packaging_types (+ packaging_type_options: các cách đóng thùng).
--  * products.packaging_type vẫn lưu mã (code), không đổi.
-- Chạy TRƯỚC khi khởi động backend mới (ddl-auto=validate).
-- Số liệu nạp sẵn giữ nguyên bảng của phòng thiết kế; các loại thêm ngày 2026-12-19
-- (CAN_240, CAN_320, CAN_325, CAN_490, PET_490, PET_500) chưa có số liệu container.
-- ============================================================
CREATE TABLE IF NOT EXISTS packaging_types (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    kind VARCHAR(10) NOT NULL COMMENT 'can | pet',
    size_ml INT NOT NULL,
    style VARCHAR(20) NULL COMMENT 'slim | standard | sleek | square',
    container_feet INT NULL COMMENT '20 hoac 40; NULL khi chua co so lieu container',
    sort_order INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_packaging_types_code UNIQUE (code),
    CONSTRAINT chk_packaging_types_kind CHECK (kind IN ('can', 'pet')),
    CONSTRAINT chk_packaging_types_size CHECK (size_ml > 0),
    CONSTRAINT chk_packaging_types_container CHECK (container_feet IS NULL OR container_feet IN (20, 40))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO packaging_types (code, kind, size_ml, style, container_feet, sort_order) VALUES
    ('CAN_250_SLIM',     'can', 250, 'slim',     20, 10),
    ('CAN_330_STANDARD', 'can', 330, 'standard', 20, 20),
    ('CAN_330_SLEEK',    'can', 330, 'sleek',    20, 30),
    ('CAN_500_SLEEK',    'can', 500, 'sleek',    20, 40),
    ('PET_250',          'pet', 250, NULL,       20, 50),
    ('PET_450',          'pet', 450, NULL,       40, 60),
    ('PET_500_SQUARE',   'pet', 500, 'square',   20, 70),
    ('CAN_240',          'can', 240, NULL,     NULL, 80),
    ('CAN_320',          'can', 320, NULL,     NULL, 90),
    ('CAN_325',          'can', 325, NULL,     NULL, 100),
    ('CAN_490',          'can', 490, NULL,     NULL, 110),
    ('PET_490',          'pet', 490, NULL,     NULL, 120),
    ('PET_500',          'pet', 500, NULL,     NULL, 130)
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
