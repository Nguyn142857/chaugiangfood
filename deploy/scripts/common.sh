#!/usr/bin/env bash
# Hàm dùng chung cho các script deploy. Không chạy trực tiếp file này.

set -euo pipefail

# Luôn làm việc ở thư mục gốc repository (nơi có docker-compose.yml)
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

die() {
  echo "LỖI: $*" >&2
  exit 1
}

info() {
  echo "==> $*"
}

# Nạp biến từ .env (giá trị không được chứa dấu cách hoặc ký tự $)
load_env() {
  [ -f .env ] || die "Chưa có file .env. Chạy: cp .env.example .env rồi điền giá trị thật."
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
  DATA_DIR="${DATA_DIR:-./data}"
  # Cấu hình chạy thử trên máy cá nhân (.env.local.example) không được dùng cho domain thật
  if [ "${DOMAIN:-}" != "localhost" ] && grep -q "local-only" .env; then
    die "File .env còn mật khẩu 'local-only-...' của cấu hình chạy thử. Trên VPS hãy tạo .env từ .env.example."
  fi
  BACKUP_DIR="${BACKUP_DIR:-./backups}"
}

# Chạy lệnh với quyền root (dùng sudo nếu đang là user thường)
as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

# Chạy lệnh SQL trong container MySQL bằng tài khoản root (mật khẩu lấy từ biến môi trường của container)
mysql_root() {
  docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot --default-character-set=utf8mb4 "$@"' mysql "$@"
}
