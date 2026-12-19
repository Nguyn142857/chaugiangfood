-- ============================================================
-- MIGRATION: thư viện chứng nhận cho sản phẩm
-- Ngày: 2026-12-19
-- Sản phẩm chọn chứng nhận có sẵn trong company_certifications (ảnh chỉ tải lên
-- một lần) thay vì tải ảnh chứng nhận riêng cho từng sản phẩm.
-- Dùng cho DB đã tạo từ schema cũ. DB tạo mới từ chaugiang_food_schema.sql hiện tại không cần.
--
-- Chỉ THÊM bảng và dữ liệu liên kết, không xóa dữ liệu nào.
-- Chạy TRƯỚC khi khởi động backend mới (backend kiểm tra bảng này lúc khởi động):
--   docker compose exec -T mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 "$MYSQL_DATABASE"' < database/migration_add_certificate_library.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS product_certificate_links (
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

-- Trước đây mọi sản phẩm đều tự hiện toàn bộ chứng nhận của công ty.
-- Gắn sẵn các chứng nhận đó cho sản phẩm để trang web hiển thị như cũ;
-- sau này admin bỏ chọn ở từng sản phẩm nếu không áp dụng.
INSERT IGNORE INTO product_certificate_links (product_id, company_certification_id, sort_order)
SELECT p.id, c.id, ROW_NUMBER() OVER (PARTITION BY p.id ORDER BY c.id)
FROM products p
CROSS JOIN company_certifications c
WHERE p.deleted_at IS NULL;
