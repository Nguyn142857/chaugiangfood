#!/usr/bin/env bash
# Khôi phục từ bản sao lưu. GHI ĐÈ dữ liệu hiện tại (dữ liệu cũ được đổi tên để giữ lại).
# Chạy:  sudo bash deploy/scripts/restore.sh backups/db-YYYYMMDD-HHMMSS.sql.gz [backups/files-YYYYMMDD-HHMMSS.tar.gz]
source "$(dirname "$0")/common.sh"

load_env
db_file="${1:-}"
files_file="${2:-}"
[ -n "$db_file" ] || die "Cách dùng: restore.sh <db-....sql.gz> [files-....tar.gz]"
[ -f "$db_file" ] || die "Không tìm thấy $db_file"
[ -z "$files_file" ] || [ -f "$files_file" ] || die "Không tìm thấy $files_file"
gzip -t "$db_file" || die "$db_file bị lỗi, không khôi phục."

echo "Sắp GHI ĐÈ database chaugiang_food bằng: $db_file"
[ -z "$files_file" ] || echo "và thay ảnh upload + CV bằng: $files_file"
read -r -p "Gõ 'khoi phuc' để tiếp tục: " answer
[ "$answer" = "khoi phuc" ] || die "Đã hủy."

info "Sao lưu trạng thái hiện tại trước khi khôi phục"
bash deploy/scripts/backup.sh

info "Tạm dừng backend"
docker compose stop backend

info "Khôi phục database"
gunzip -c "$db_file" | mysql_root

if [ -n "$files_file" ]; then
  stamp="$(date +%Y%m%d-%H%M%S)"
  info "Khôi phục ảnh upload và CV (bản hiện tại đổi tên thành *.before-restore-$stamp)"
  as_root mv "$DATA_DIR/uploads" "$DATA_DIR/uploads.before-restore-$stamp"
  as_root mv "$DATA_DIR/cvs" "$DATA_DIR/cvs.before-restore-$stamp"
  as_root tar -xzf "$files_file" -C "$DATA_DIR"
  as_root chown -R 10001:10001 "$DATA_DIR/uploads" "$DATA_DIR/cvs"
fi

info "Khởi động lại backend"
docker compose up -d backend
info "Khôi phục xong."
