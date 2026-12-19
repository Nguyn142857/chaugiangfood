-- ============================================================
-- MIGRATION: bỏ các trường sản phẩm không dùng cho mô hình B2B
--   nhà sản xuất, nguyên liệu, xuất xứ, hạn sử dụng, địa điểm bán
-- Ngày: 2026-12-19
-- Dùng cho DB đã tạo từ schema cũ. DB tạo mới từ chaugiang_food_schema.sql
-- hiện tại không cần chạy file này.
--
-- CẢNH BÁO: xóa vĩnh viễn dữ liệu của các cột dưới đây, không hoàn tác được.
-- Sao lưu trước khi chạy:  ./deploy/scripts/backup.sh
-- Chạy (Docker), SAU khi đã deploy backend mới:
--   docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 "$MYSQL_DATABASE"' < database/migration_drop_b2b_product_fields.sql
--
-- Ảnh "Chứng nhận an toàn" không cần cột mới: được lưu trong bảng
-- product_certifications (cert_code = SAFETY_IMG_1, SAFETY_IMG_2, …; đường dẫn ảnh ở certificate_url).
-- ============================================================

ALTER TABLE products
    DROP CHECK chk_products_shelf_life,
    DROP COLUMN manufacturer,
    DROP COLUMN raw_materials,
    DROP COLUMN raw_materials_en,
    DROP COLUMN raw_materials_zh,
    DROP COLUMN place_of_origin,
    DROP COLUMN place_of_origin_en,
    DROP COLUMN place_of_origin_zh,
    DROP COLUMN shelf_life_months,
    DROP COLUMN sales_locations,
    DROP COLUMN sales_locations_en,
    DROP COLUMN sales_locations_zh;
