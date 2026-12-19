-- ============================================================
-- MIGRATION: bỏ tiếng Ả Rập (AR), chỉ giữ VI / EN / ZH
-- Ngày: 2026-12-19
-- Dùng cho DB đã tạo từ schema cũ (có cột *_ar). DB tạo mới từ
-- chaugiang_food_schema.sql hiện tại không cần chạy file này.
-- Sao lưu trước khi chạy:  ./deploy/scripts/backup.sh
-- Chạy (Docker):
--   docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 "$MYSQL_DATABASE"' < database/migration_drop_arabic.sql
-- ============================================================

ALTER TABLE categories
    DROP COLUMN name_ar,
    DROP COLUMN description_ar;

ALTER TABLE products
    DROP INDEX ft_products_search,
    DROP COLUMN name_ar,
    DROP COLUMN short_description_ar,
    DROP COLUMN description_ar,
    DROP COLUMN raw_materials_ar,
    DROP COLUMN packing_specification_ar,
    DROP COLUMN place_of_origin_ar,
    DROP COLUMN sales_locations_ar,
    DROP COLUMN selling_points_ar;

ALTER TABLE services
    DROP COLUMN title_ar,
    DROP COLUMN short_description_ar,
    DROP COLUMN content_ar;

ALTER TABLE news_categories
    DROP COLUMN name_ar,
    DROP COLUMN description_ar;

ALTER TABLE news
    DROP INDEX ft_news_search,
    DROP COLUMN title_ar,
    DROP COLUMN summary_ar,
    DROP COLUMN content_ar,
    DROP COLUMN seo_title_ar,
    DROP COLUMN seo_description_ar;

ALTER TABLE news_images
    DROP COLUMN caption_ar;

ALTER TABLE recruitment
    DROP COLUMN position_name_ar,
    DROP COLUMN requirements_ar,
    DROP COLUMN benefits_ar;

ALTER TABLE site_contents
    DROP COLUMN title_ar,
    DROP COLUMN subtitle_ar,
    DROP COLUMN content_ar,
    DROP COLUMN button_text_ar;

ALTER TABLE site_banners
    DROP COLUMN tag_ar,
    DROP COLUMN title_ar,
    DROP COLUMN description_ar,
    DROP COLUMN button_text_ar;

-- Tạo lại chỉ mục tìm kiếm toàn văn chỉ với VI / EN / ZH
ALTER TABLE products ADD FULLTEXT INDEX ft_products_search (
    name, name_en, name_zh,
    short_description, short_description_en, short_description_zh,
    description, description_en, description_zh
);

ALTER TABLE news ADD FULLTEXT INDEX ft_news_search (
    title, title_en, title_zh,
    summary, summary_en, summary_zh,
    content, content_en, content_zh
);

UPDATE site_settings SET setting_value = '["vi","en","zh"]' WHERE setting_key = 'supported_languages';
