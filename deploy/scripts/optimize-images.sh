#!/usr/bin/env bash
# Tạo bản WebP cho ảnh upload (data/uploads), để Nginx trả ảnh nhẹ hơn nhiều lần cho trình duyệt.
# Không sửa hay xóa ảnh gốc; chỉ tạo thêm file "<tên ảnh>.webp" bên cạnh. Chạy lại nhiều lần an toàn.
# Chạy sau lần deploy đầu và định kỳ (cron) để xử lý ảnh mới tải lên từ trang quản trị:
#   bash deploy/scripts/optimize-images.sh
source "$(dirname "$0")/common.sh"

load_env
[ -d "$DATA_DIR/uploads" ] || die "Không có thư mục $DATA_DIR/uploads. Chạy setup.sh trước."

info "Tạo bản WebP cho ảnh trong $DATA_DIR/uploads (lần đầu tải image Python, mất khoảng 1 phút)"
# Chạy bằng uid của backend để file tạo ra cùng chủ sở hữu với ảnh upload
user_opt=()
if [ "$(uname -s)" = "Linux" ]; then
  user_opt=(--user 10001:10001 -e HOME=/tmp)
fi
# Đường dẫn tuyệt đối cho docker -v (dạng C:/... khi chạy trong Git Bash trên Windows)
abs_path() { (cd "$1" && { pwd -W 2>/dev/null || pwd; }); }

MSYS_NO_PATHCONV=1 docker run --rm "${user_opt[@]}" \
  -v "$(abs_path "$DATA_DIR/uploads"):/uploads" \
  -v "$(abs_path "$ROOT_DIR/deploy/tools"):/tools:ro" \
  python:3.13-slim sh -c 'pip install --quiet --disable-pip-version-check --no-cache-dir --target /tmp/pylib pillow==13.* \
    && PYTHONPATH=/tmp/pylib python /tools/optimize_images.py /uploads'
