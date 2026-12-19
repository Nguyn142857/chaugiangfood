#!/usr/bin/env bash
# Lần deploy đầu tiên: build, khởi động toàn bộ hệ thống và xin chứng chỉ SSL Let's Encrypt.
# Yêu cầu: DNS của DOMAIN (và www.DOMAIN nếu INCLUDE_WWW=true) đã trỏ về IP của VPS.
# Chạy:  bash deploy/scripts/init-ssl.sh
# Thử nghiệm (chứng chỉ giả, không bị giới hạn số lần):  LE_STAGING=1 bash deploy/scripts/init-ssl.sh
source "$(dirname "$0")/common.sh"

load_env
[ -n "${LETSENCRYPT_EMAIL:-}" ] || die "Chưa đặt LETSENCRYPT_EMAIL trong .env."

domains=(-d "$DOMAIN")
if [ "${INCLUDE_WWW:-true}" = "true" ]; then
  domains+=(-d "www.$DOMAIN")
fi

if [ -f "$DATA_DIR/certbot/conf/live/$DOMAIN/fullchain.pem" ]; then
  info "Đã có chứng chỉ cho $DOMAIN, chỉ khởi động hệ thống ở chế độ HTTPS"
  docker compose up -d --build
  exit 0
fi

info "Build và khởi động ở chế độ HTTP (lần đầu MySQL sẽ nạp schema + dữ liệu, có thể mất 1-2 phút)"
NGINX_MODE=http docker compose up -d --build

# Nếu file SQL lỗi, MySQL dừng nạp giữa chừng rồi tự khởi động lại với database THIẾU dữ liệu
# (và sẽ không nạp lại nữa). Phải phát hiện ngay ở đây.
if docker compose logs --no-log-prefix mysql 2>/dev/null | grep -E '^ERROR [0-9]+'; then
  die "Nạp dữ liệu ban đầu bị lỗi (xem dòng ERROR ở trên). Sửa file SQL, rồi chạy:
    docker compose down && sudo rm -rf \"$DATA_DIR/mysql\" && bash deploy/scripts/init-ssl.sh"
fi
info "Đã nạp dữ liệu: $(mysql_root -N chaugiang_food -e 'SELECT COUNT(*) FROM products') sản phẩm, $(mysql_root -N chaugiang_food -e 'SELECT COUNT(*) FROM categories') danh mục"

info "Xin chứng chỉ Let's Encrypt cho: ${domains[*]}"
staging=()
if [ "${LE_STAGING:-0}" = "1" ]; then
  staging=(--staging)
  info "Đang dùng môi trường thử nghiệm (staging) của Let's Encrypt"
fi
docker compose run --rm --entrypoint certbot certbot certonly \
  --webroot -w /var/www/certbot \
  "${domains[@]}" \
  --email "$LETSENCRYPT_EMAIL" --agree-tos --no-eff-email --non-interactive \
  "${staging[@]}"

info "Tạo bản WebP cho ảnh upload"
bash deploy/scripts/optimize-images.sh

info "Chuyển Nginx sang chế độ HTTPS và bật tự gia hạn chứng chỉ"
docker compose up -d

info "Hoàn tất. Mở https://$DOMAIN để kiểm tra."
info "Bước tiếp theo: đặt mật khẩu admin — bash deploy/scripts/set-admin-password.sh admin@$DOMAIN"
