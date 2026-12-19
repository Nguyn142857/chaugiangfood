-- ============================================================
-- Bảng thông số sản phẩm B2B (2026-12-19)
--  * Thêm: loại bao bì (quyết định quy cách đóng gói + MOQ),
--          nguyên liệu OEM/ODM, hạn sử dụng 12/18/24 tháng.
--  * Rút gọn tên chứng nhận trong thư viện: "ISO 22000", "HACCP".
--  * Bỏ 2 dòng chứng nhận riêng chỉ lặp lại tên chứng nhận của thư viện.
-- Chạy TRƯỚC khi khởi động backend mới (ddl-auto=validate).
-- Cột payment_terms được bỏ riêng ở migration_drop_payment_terms.sql.
-- ============================================================
ALTER TABLE products
    ADD COLUMN packaging_type VARCHAR(30) NULL AFTER selling_points_zh,
    ADD COLUMN production_model VARCHAR(10) NULL AFTER packaging_type,
    ADD COLUMN shelf_life_months INT UNSIGNED NULL AFTER production_model,
    ADD CONSTRAINT chk_products_shelf_life_months CHECK (shelf_life_months IS NULL OR shelf_life_months IN (12, 18, 24)),
    ADD CONSTRAINT chk_products_production_model CHECK (production_model IS NULL OR production_model IN ('OEM', 'ODM', 'OEM_ODM'));

UPDATE company_certifications SET cert_name = 'ISO 22000'
WHERE cert_code = 'ISO22000' AND cert_name = 'ISO 22000 Food Safety Management';
UPDATE company_certifications SET cert_name = 'HACCP'
WHERE cert_code = 'HACCP' AND cert_name = 'HACCP Food Safety Management';

DELETE FROM product_certifications
WHERE cert_code = 'SAFETY'
  AND cert_name IN (
    'ISO 22000 Food Safety Management',
    'HACCP Food Safety Management, ISO 22000 Food Safety Management, HACCP Food Safety Management, ISO 22000 Food Safety Management'
  );

-- Thứ tự hiển thị: ISO 22000 trước HACCP
UPDATE product_certificate_links l
JOIN company_certifications c ON c.id = l.company_certification_id
SET l.sort_order = CASE c.cert_code WHEN 'ISO22000' THEN 1 ELSE 2 END
WHERE c.cert_code IN ('ISO22000', 'HACCP');
