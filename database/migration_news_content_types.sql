-- ============================================================
-- Loại nội dung bài viết quản lý trong admin (2026-12-19)
--  * Trước đây cố định NEWS / EVENT (ENUM trong DB + enum Java).
--  * Nay lưu ở bảng news_content_types: mã, đường dẫn URL, tên VI/EN/ZH.
--  * news.event_type đổi từ ENUM sang VARCHAR(20), vẫn lưu mã (NEWS, EVENT, ...).
--  * Đường dẫn trang chi tiết: /home/blog/{url_slug}/{slug bài} — giữ nguyên news / event.
-- Chạy TRƯỚC khi khởi động backend mới (ddl-auto=validate).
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

ALTER TABLE news
    MODIFY COLUMN event_type VARCHAR(20) NOT NULL DEFAULT 'NEWS';
