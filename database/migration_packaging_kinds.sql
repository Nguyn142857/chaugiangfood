-- ============================================================
-- Loại vỏ (Lon, Chai PET, ...) quản lý trong admin (2026-12-19)
--  * Trước đây cố định can / pet trong code và file dịch.
--  * Nay lưu ở bảng packaging_kinds: tên + đơn vị đếm theo VI/EN/ZH.
--  * packaging_types.kind vẫn lưu mã (can, pet), nới lên 20 ký tự, bỏ CHECK cố định.
-- Chạy SAU migration_packaging_types.sql và TRƯỚC khi khởi động backend mới (ddl-auto=validate).
-- Tên / đơn vị nạp sẵn giữ đúng chữ đang hiển thị trên web.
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
    ('pet', 'Chai PET', 'PET bottle', 'PET瓶', 'chai', 'bottles', '瓶', 20)
ON DUPLICATE KEY UPDATE code = code;

ALTER TABLE packaging_types
    DROP CHECK chk_packaging_types_kind,
    MODIFY COLUMN kind VARCHAR(20) NOT NULL COMMENT 'Ma loai vo (packaging_kinds.code)';
