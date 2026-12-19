#!/usr/bin/env bash
# Đặt mật khẩu cho một tài khoản quản trị có sẵn trong bảng users.
# Mật khẩu được nhập ẩn, băm BCrypt rồi mới ghi vào database (không lưu mật khẩu thuần).
# Chạy:  bash deploy/scripts/set-admin-password.sh admin@chaugiangfood.com
source "$(dirname "$0")/common.sh"

load_env
email="${1:-}"
[ -n "$email" ] || die "Cách dùng: set-admin-password.sh <email-tài-khoản>"
[[ "$email" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+$ ]] || die "Email không hợp lệ: $email"

IFS= read -r -s -p "Mật khẩu mới (tối thiểu 12 ký tự): " password; echo
IFS= read -r -s -p "Nhập lại mật khẩu: " password_again; echo
[ "$password" = "$password_again" ] || die "Hai lần nhập không khớp."
[ "${#password}" -ge 12 ] || die "Mật khẩu phải có ít nhất 12 ký tự."

# Băm BCrypt (cost 12) bằng htpasswd; mật khẩu đi qua stdin, không xuất hiện trong danh sách tiến trình
hash="$(printf '%s\n' "$password" | docker run --rm -i httpd:2.4-alpine htpasswd -niBC 12 admin | cut -d: -f2 | tr -d '\r\n')"
unset password password_again
[[ "$hash" =~ ^\$2[aby]\$12\$ ]] || die "Không tạo được mã băm BCrypt."

updated="$(mysql_root -N chaugiang_food <<SQL
UPDATE users SET password_hash = '$hash', is_active = TRUE WHERE email = '$email';
SELECT ROW_COUNT();
SQL
)"
[ "$updated" = "1" ] || die "Không tìm thấy tài khoản có email $email trong bảng users."
if [ "$DOMAIN" = "localhost" ]; then
  url="http://localhost:${WEB_PORT:-80}/admin"
else
  url="https://$DOMAIN/admin"
fi
info "Đã đặt mật khẩu cho $email. Đăng nhập tại $url"
