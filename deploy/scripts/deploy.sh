#!/usr/bin/env bash
# Cập nhật phiên bản mới: sao lưu → lấy code mới → build lại → khởi động lại.
# Chạy:  bash deploy/scripts/deploy.sh
source "$(dirname "$0")/common.sh"

load_env

info "Sao lưu trước khi cập nhật"
bash deploy/scripts/backup.sh

info "Lấy code mới nhất từ Git"
git pull --ff-only

info "Build image mới"
docker compose build

info "Khởi động lại các service đã thay đổi"
docker compose up -d

info "Dọn image cũ không còn dùng"
docker image prune -f >/dev/null

docker compose ps
info "Cập nhật xong. Xem log backend nếu cần: docker compose logs -f backend"
