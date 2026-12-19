-- ============================================================
-- Điền packaging_type cho 30 sản phẩm hiện có (2026-12-19)
--  * Lon 330ml: tất cả CAN_330_STANDARD (theo xác nhận của Marcom).
--  * Lon 250ml: CAN_250_SLIM (loại lon 250ml duy nhất công ty đang bán).
--  * Chai PET 500ml: PET_500 (chai tròn, 24 chai/thùng theo quy cách đã ghi) — không phải PET_500_SQUARE.
--  * Lon 240/320/325/490ml và chai PET 490ml: dùng các mã mới, chưa có số liệu container.
--  * Sửa CGF-COC-490-015 (chai PET 490ml) đang bị gán nhầm CAN_250_SLIM.
-- Chạy SAU khi deploy backend mới (ProductSpecCodes đã nhận các mã mới),
-- nếu không admin sẽ không lưu lại được các sản phẩm mang mã mới.
-- Mỗi câu UPDATE khớp cả id và sku để tránh gán nhầm sản phẩm.
-- ============================================================
START TRANSACTION;

-- Lon 330ml Standard
UPDATE products SET packaging_type = 'CAN_330_STANDARD'
WHERE (id, sku) IN (
    (15, 'CGF-SPK-330-015'), (16, 'CGF-SPK-330-016'), (17, 'CGF-SPK-330-017'),
    (18, 'CGF-SPK-330-018'), (19, 'CGF-SPK-330-019'), (20, 'CGF-SPK-330-020'),
    (25, 'CGF-MLK-330-025'), (28, 'CGF-KMB-330-028'),
    (38, 'CGF-COC-330-022'), (39, 'CGF-COC-330-023'), (40, 'CGF-COC-330-024'),
    (42, 'CGF-COC-330-026'), (43, 'CGF-COC-330-027'), (44, 'CGF-COC-330-028'),
    (45, 'CGF-COC-330-029')
);

-- Lon 250ml Slim
UPDATE products SET packaging_type = 'CAN_250_SLIM'
WHERE (id, sku) IN ((26, 'CGF-ENG-250-026'), (27, 'CGF-COF-250-027'));

-- Lon 240ml
UPDATE products SET packaging_type = 'CAN_240'
WHERE (id, sku) IN ((29, 'CGF-BND-240-029'));

-- Lon 320ml (CGF-COC-330-025 có dung tích thực 320ml)
UPDATE products SET packaging_type = 'CAN_320'
WHERE (id, sku) IN ((36, 'CGF-COC-320-020'), (41, 'CGF-COC-330-025'));

-- Lon 325ml
UPDATE products SET packaging_type = 'CAN_325'
WHERE (id, sku) IN ((37, 'CGF-COC-325-021'));

-- Lon 490ml
UPDATE products SET packaging_type = 'CAN_490'
WHERE (id, sku) IN (
    (32, 'CGF-COC-490-016'), (33, 'CGF-COC-490-017'),
    (34, 'CGF-COC-490-018'), (35, 'CGF-COC-490-019')
);

-- Chai PET 490ml (sửa mã CAN_250_SLIM bị gán nhầm)
UPDATE products SET packaging_type = 'PET_490'
WHERE (id, sku) IN ((31, 'CGF-COC-490-015'));

-- Chai PET 500ml tròn
UPDATE products SET packaging_type = 'PET_500'
WHERE (id, sku) IN (
    (21, 'CGF-FJU-500-021'), (22, 'CGF-FJU-500-022'),
    (23, 'CGF-FJU-500-023'), (24, 'CGF-ALO-500-024')
);

-- Kiểm tra: không còn sản phẩm nào để trống
SELECT id, sku, volume_ml, packaging_type FROM products
WHERE packaging_type IS NULL AND deleted_at IS NULL;

COMMIT;
