#!/usr/bin/env bash
# Sao lưu database + ảnh upload + CV, xóa bản cũ quá BACKUP_KEEP_DAYS ngày,
# và đẩy ra ngoài VPS bằng rclone nếu có đặt BACKUP_REMOTE.
# Chạy tay:  sudo bash deploy/scripts/backup.sh
# Tự động hằng ngày lúc 2:30 (crontab của root):
#   30 2 * * * cd /opt/chaugiangfood && bash deploy/scripts/backup.sh >> backups/backup.log 2>&1
source "$(dirname "$0")/common.sh"

load_env
keep_days="${BACKUP_KEEP_DAYS:-14}"
stamp="$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

db_file="$BACKUP_DIR/db-$stamp.sql.gz"
files_file="$BACKUP_DIR/files-$stamp.tar.gz"

info "Sao lưu database → $db_file"
docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysqldump -uroot \
  --single-transaction --routines --triggers --events --set-gtid-purged=OFF \
  --databases chaugiang_food' | gzip > "$db_file.tmp"
gzip -t "$db_file.tmp" || die "File sao lưu database bị lỗi."
mv "$db_file.tmp" "$db_file"

info "Sao lưu ảnh upload và CV → $files_file"
tar -czf "$files_file.tmp" -C "$DATA_DIR" uploads cvs
mv "$files_file.tmp" "$files_file"
chmod 600 "$db_file" "$files_file"

info "Xóa bản sao lưu cũ hơn $keep_days ngày"
find "$BACKUP_DIR" -maxdepth 1 -type f \( -name 'db-*.sql.gz' -o -name 'files-*.tar.gz' \) \
  -mtime +"$keep_days" -delete

if [ -n "${BACKUP_REMOTE:-}" ]; then
  command -v rclone >/dev/null || die "Đã đặt BACKUP_REMOTE nhưng máy chưa cài rclone."
  info "Đẩy bản sao lưu lên $BACKUP_REMOTE"
  rclone copy "$BACKUP_DIR" "$BACKUP_REMOTE" --include 'db-*.sql.gz' --include 'files-*.tar.gz'
else
  echo "CẢNH BÁO: chưa đặt BACKUP_REMOTE — bản sao lưu chỉ nằm trên VPS này." >&2
fi

info "Sao lưu xong: $(du -h "$db_file" | cut -f1) database, $(du -h "$files_file" | cut -f1) file"
