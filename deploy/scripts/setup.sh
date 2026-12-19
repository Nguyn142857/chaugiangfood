#!/usr/bin/env bash
# Chuẩn bị VPS lần đầu: kiểm tra .env, tạo thư mục dữ liệu, chép ảnh mẫu, đặt quyền.
# Chạy:  bash deploy/scripts/setup.sh
source "$(dirname "$0")/common.sh"

load_env

info "Kiểm tra file .env"
grep -q "doi-thanh" .env && die "File .env còn giá trị mẫu 'doi-thanh-...'. Hãy thay bằng chuỗi ngẫu nhiên (openssl rand -base64 48)."
[ "${#JWT_SECRET}" -ge 32 ] || die "JWT_SECRET phải dài ít nhất 32 ký tự."
[ -n "${DOMAIN:-}" ] || die "Chưa đặt DOMAIN trong .env."
[ -f "${DB_INIT_DATA_FILE:-./database/chaugiang_food_seed.sql}" ] || die "Không tìm thấy file DB_INIT_DATA_FILE=${DB_INIT_DATA_FILE:-}."
chmod 600 .env

info "Tạo thư mục dữ liệu trong $DATA_DIR"
mkdir -p "$DATA_DIR/mysql" "$DATA_DIR/uploads" "$DATA_DIR/cvs" \
  "$DATA_DIR/certbot/www" "$DATA_DIR/certbot/conf" "$BACKUP_DIR"

if [ -z "$(ls -A "$DATA_DIR/uploads" 2>/dev/null)" ]; then
  info "Chép ảnh mẫu (sản phẩm, danh mục, tin tức) vào $DATA_DIR/uploads"
  cp -a chaugiangfoodbackend/src/main/resources/static/uploads/. "$DATA_DIR/uploads/"
else
  info "$DATA_DIR/uploads đã có dữ liệu, bỏ qua bước chép ảnh mẫu"
fi

# Backend chạy bằng user uid 10001 trong container: cần quyền ghi ảnh upload và CV.
# Trên Windows/macOS (Docker Desktop) không cần và không làm được bước này.
if [ "$(uname -s)" = "Linux" ]; then
  info "Đặt quyền thư mục upload và CV cho backend (uid 10001)"
  as_root chown -R 10001:10001 "$DATA_DIR/uploads" "$DATA_DIR/cvs"
  as_root chmod 755 "$DATA_DIR/uploads"
  as_root chmod 700 "$DATA_DIR/cvs"
fi

if [ "$DOMAIN" = "localhost" ]; then
  info "Xong. Bước tiếp theo (chạy thử trên máy): docker compose up -d --build"
else
  info "Xong. Bước tiếp theo: bash deploy/scripts/init-ssl.sh"
fi
