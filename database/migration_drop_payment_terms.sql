-- Bỏ hẳn cột "Điều khoản thanh toán" (đã gỡ khỏi web, admin và backend).
-- XÓA DỮ LIỆU VĨNH VIỄN: sao lưu database trước khi chạy.
ALTER TABLE products DROP COLUMN payment_terms;
