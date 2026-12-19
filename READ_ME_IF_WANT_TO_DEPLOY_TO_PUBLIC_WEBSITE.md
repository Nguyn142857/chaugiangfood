# Đọc file này nếu muốn đưa website lên Internet

Hướng dẫn từng bước đưa website **Châu Giang Food** (frontend Vue + backend Spring Boot + MySQL) lên một máy chủ thuê (VPS), chạy bằng tên miền thật với HTTPS.

- Thời gian làm lần đầu: khoảng **1–2 giờ** (chưa tính thời gian chờ DNS cập nhật).
- Muốn chạy thử trên máy cá nhân trước: xem mục *Chạy thử bằng Docker trên máy cá nhân* trong [README.md](README.md#chạy-thử-bằng-docker-trên-máy-cá-nhân-chưa-có-vps).
- Giải thích chi tiết hơn về từng thành phần: mục [Triển khai lên VPS bằng Docker](README.md#triển-khai-lên-vps-bằng-docker) trong README.

> Trong file này, `chaugiangfood.com` là tên miền ví dụ. Thay bằng tên miền thật của công ty ở mọi chỗ.

---

## Mục lục

0. [Website chạy như thế nào](#0-website-chạy-như-thế-nào)
1. [Chuẩn bị trước khi làm](#1-chuẩn-bị-trước-khi-làm)
2. [Thuê VPS và trỏ tên miền](#2-thuê-vps-và-trỏ-tên-miền)
3. [Cài Docker và tường lửa trên VPS](#3-cài-docker-và-tường-lửa-trên-vps)
4. [Đưa mã nguồn lên VPS](#4-đưa-mã-nguồn-lên-vps)
5. [Tạo file cấu hình `.env`](#5-tạo-file-cấu-hình-env)
6. [Chọn dữ liệu ban đầu](#6-chọn-dữ-liệu-ban-đầu)
7. [Chạy website và xin chứng chỉ HTTPS](#7-chạy-website-và-xin-chứng-chỉ-https)
8. [Đặt mật khẩu quản trị](#8-đặt-mật-khẩu-quản-trị)
9. [Bật sao lưu và nén ảnh tự động](#9-bật-sao-lưu-và-nén-ảnh-tự-động)
10. [Kiểm tra sau khi lên web](#10-kiểm-tra-sau-khi-lên-web)
11. [Cập nhật phiên bản mới](#11-cập-nhật-phiên-bản-mới)
12. [Sự cố thường gặp](#12-sự-cố-thường-gặp)
13. [Những việc tuyệt đối không làm](#13-những-việc-tuyệt-đối-không-làm)

---

## 0. Website chạy như thế nào

Mọi thứ chạy trên **một VPS** bằng Docker Compose, gồm 4 phần (service):

```text
Khách truy cập ──► web (Nginx) ──► backend (Spring Boot) ──► mysql
                   │  • trả giao diện (frontend đã build)
                   │  • HTTPS, chuyển http → https, www → tên miền chính
                   │  • /uploads/* (ảnh) đọc thẳng từ thư mục data/uploads
                   └─ certbot: tự gia hạn chứng chỉ HTTPS
```

Dữ liệu thật nằm trong thư mục `data/` trên VPS (không có trong Git):

| Thư mục | Nội dung |
|---|---|
| `data/mysql/` | Database |
| `data/uploads/` | Ảnh sản phẩm, danh mục, tin tức |
| `data/cvs/` | CV ứng viên (riêng tư, không công khai) |
| `data/certbot/` | Chứng chỉ HTTPS |

---

## 1. Chuẩn bị trước khi làm

Đánh dấu đủ các mục dưới đây rồi mới bắt đầu.

- [ ] **Tên miền** đã mua (ví dụ `chaugiangfood.com`) và có quyền vào trang quản lý DNS của nó.
- [ ] **Email** nhận thông báo hết hạn chứng chỉ HTTPS (ví dụ `it@chaugiangfood.com`).
- [ ] **Trình quản lý mật khẩu** của công ty để lưu mật khẩu VPS, database, file `.env`.
- [ ] **Mã nguồn đã lên GitHub:** mọi thay đổi muốn đưa lên web đã được commit, push và **merge vào nhánh `main`**, CI chạy xanh. VPS chỉ lấy code từ GitHub, code chỉ có trên máy cá nhân sẽ **không** lên web.
  - Kiểm tra trên máy: `git status` không còn file sửa chưa commit cần đưa lên; trên GitHub nhánh `main` có commit mới nhất.
- [ ] **Biết sẽ dùng dữ liệu nào** cho database lần đầu: dữ liệu mẫu hay dữ liệu thật (xem [mục 6](#6-chọn-dữ-liệu-ban-đầu)).
- [ ] Máy tính có **SSH** (Windows 10/11 có sẵn: mở PowerShell gõ `ssh`).

---

## 2. Thuê VPS và trỏ tên miền

### 2.1. Thuê VPS

Chọn nhà cung cấp bất kỳ (trong nước hoặc quốc tế), cấu hình:

| | Tối thiểu | Khuyến nghị |
|---|---|---|
| Hệ điều hành | Ubuntu 22.04 hoặc 24.04 | Ubuntu 24.04 |
| RAM | 2 GB | **4 GB** |
| CPU | 2 vCPU | 2 vCPU |
| Ổ đĩa | 40 GB SSD | 60 GB SSD |

Sau khi thuê, nhà cung cấp gửi **địa chỉ IP** (ví dụ `103.x.x.x`) và tài khoản đăng nhập. Lưu vào trình quản lý mật khẩu.

### 2.2. Trỏ tên miền về VPS

Vào trang quản lý DNS của tên miền, tạo 2 bản ghi:

| Loại | Tên (Host) | Giá trị | TTL |
|---|---|---|---|
| A | `@` | IP của VPS | Tự động / 300 |
| A | `www` | IP của VPS | Tự động / 300 |

DNS có thể mất từ vài phút đến vài giờ để cập nhật. Kiểm tra trên máy cá nhân:

```powershell
nslookup chaugiangfood.com
```

Kết quả phải ra đúng IP của VPS rồi mới làm tiếp [mục 7](#7-chạy-website-và-xin-chứng-chỉ-https).

> Nếu dùng **Cloudflare**: lúc xin HTTPS lần đầu, để biểu tượng đám mây **xám** (DNS only). Bật đám mây cam sau, xem [Dùng Cloudflare](README.md#dùng-cloudflare-tùy-chọn).

---

## 3. Cài Docker và tường lửa trên VPS

Đăng nhập VPS từ PowerShell trên máy cá nhân (thay IP và tên user):

```powershell
ssh root@103.x.x.x
```

**Nên** tạo user riêng thay vì dùng `root` (chỉ làm một lần):

```bash
adduser deploy                       # đặt mật khẩu, lưu vào trình quản lý mật khẩu
usermod -aG sudo deploy
exit
```

Đăng nhập lại bằng user mới (`ssh deploy@103.x.x.x`) rồi cài Docker và mở tường lửa (chỉ SSH, HTTP, HTTPS):

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y git git-lfs
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER
sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable
```

**Đăng xuất rồi đăng nhập lại** để quyền Docker có hiệu lực, sau đó kiểm tra:

```bash
docker --version && docker compose version
```

> Bảo mật SSH (khuyến nghị): đăng nhập bằng khóa SSH thay cho mật khẩu và tắt đăng nhập bằng mật khẩu. Làm sau khi đã chắc chắn đăng nhập bằng khóa thành công, để không tự khóa mình ra ngoài.

---

## 4. Đưa mã nguồn lên VPS

```bash
sudo mkdir -p /opt/chaugiangfood && sudo chown $USER /opt/chaugiangfood
git clone https://github.com/Nguyn142857/chaugiangfood.git /opt/chaugiangfood
cd /opt/chaugiangfood
git lfs install && git lfs pull
```

Mọi lệnh từ đây trở đi chạy trong thư mục `/opt/chaugiangfood`.

**Nếu repository GitHub để chế độ Private**, `git clone` sẽ hỏi đăng nhập. Cách gọn nhất là dùng *Deploy key* (khóa chỉ được đọc đúng repository này):

```bash
ssh-keygen -t ed25519 -C "vps-chaugiangfood" -f ~/.ssh/chaugiangfood_deploy -N ""
cat ~/.ssh/chaugiangfood_deploy.pub
```

Chép dòng vừa hiện, vào GitHub → repository → *Settings* → *Deploy keys* → *Add deploy key* (không tick *Allow write access*). Rồi clone bằng SSH:

```bash
GIT_SSH_COMMAND="ssh -i ~/.ssh/chaugiangfood_deploy" \
  git clone git@github.com:Nguyn142857/chaugiangfood.git /opt/chaugiangfood
cd /opt/chaugiangfood
git config core.sshCommand "ssh -i ~/.ssh/chaugiangfood_deploy"
git lfs install && git lfs pull
```

---

## 5. Tạo file cấu hình `.env`

```bash
cp .env.example .env
nano .env
```

Điền từng dòng (giải thích đầy đủ nằm ngay trong file):

| Biến | Điền gì |
|---|---|
| `DOMAIN` | Tên miền chính, **không** có `https://` và `www`, ví dụ `chaugiangfood.com` |
| `LETSENCRYPT_EMAIL` | Email nhận cảnh báo chứng chỉ |
| `INCLUDE_WWW` | `true` nếu đã trỏ DNS cho `www` (mục 2.2), ngược lại `false` |
| `MYSQL_ROOT_PASSWORD` | Chuỗi ngẫu nhiên (lệnh tạo ở dưới) |
| `DB_PASSWORD` | Chuỗi ngẫu nhiên **khác** |
| `JWT_SECRET` | Chuỗi ngẫu nhiên **khác nữa**, dài ít nhất 32 ký tự. Không dùng lại secret cũ từng có trong code |
| `DB_INIT_DATA_FILE` | File dữ liệu ban đầu, xem [mục 6](#6-chọn-dữ-liệu-ban-đầu) |
| `GOOGLE_TRANSLATE_API_KEY` | Không bắt buộc. Để trống nếu không dùng tính năng dịch |
| `BACKUP_REMOTE` | Không bắt buộc lúc đầu, xem [mục 9](#9-bật-sao-lưu-và-nén-ảnh-tự-động) |

Tạo chuỗi ngẫu nhiên (chạy 3 lần, mỗi biến một chuỗi):

```bash
openssl rand -base64 48 | tr -d '/+='
```

Lưu file trong `nano`: `Ctrl + O`, `Enter`, thoát `Ctrl + X`.

> ⚠️ `.env` chứa toàn bộ mật khẩu: **không** commit lên Git, **không** gửi qua chat/email. Chép nội dung vào trình quản lý mật khẩu của công ty. Mất file này thì vẫn khôi phục được database từ bản sao lưu, nhưng phải đặt lại mật khẩu.

---

## 6. Chọn dữ liệu ban đầu

MySQL chỉ nạp dữ liệu **một lần duy nhất**, lúc khởi động lần đầu (khi `data/mysql` còn trống). Chọn một trong hai:

**Cách A — Dữ liệu mẫu** (có sẵn trong Git, dùng để chạy thử):

```dotenv
DB_INIT_DATA_FILE=./database/chaugiang_food_seed.sql
```

**Cách B — Dữ liệu thật** (`database/data.sql` trên máy cá nhân):

File này chứa tài khoản quản trị, yêu cầu liên hệ của khách hàng và hồ sơ ứng viên, nên **không** được đưa vào Git. Chép thẳng từ máy cá nhân lên VPS bằng PowerShell (chạy tại thư mục dự án trên máy, thay user và IP):

```powershell
scp database\data.sql deploy@103.x.x.x:/opt/chaugiangfood/database/data.sql
```

Rồi trong `.env` trên VPS:

```dotenv
DB_INIT_DATA_FILE=./database/data.sql
```

> Ảnh sản phẩm, danh mục, tin tức có sẵn trong Git (`chaugiangfoodbackend/src/main/resources/static/uploads`) được tự chép vào `data/uploads` ở bước 7. Nếu ảnh thật nằm ở nơi khác, chép thêm vào `/opt/chaugiangfood/data/uploads/` bằng `scp -r`.

---

## 7. Chạy website và xin chứng chỉ HTTPS

**Điều kiện:** `nslookup` ở [mục 2.2](#22-trỏ-tên-miền-về-vps) đã ra đúng IP VPS.

```bash
bash deploy/scripts/setup.sh
```

Script kiểm tra `.env` (báo lỗi nếu còn giá trị mẫu `doi-thanh-...` hoặc `JWT_SECRET` quá ngắn), tạo thư mục `data/`, chép ảnh mẫu và đặt quyền ghi.

**Khuyến nghị — chạy thử với chứng chỉ thử nghiệm trước.** Let's Encrypt giới hạn số lần xin chứng chỉ thật mỗi tuần, nên nếu cấu hình còn sai thì dùng bản thử để không bị khóa:

```bash
LE_STAGING=1 bash deploy/scripts/init-ssl.sh
```

Trình duyệt sẽ cảnh báo chứng chỉ thử nghiệm, đó là bình thường. Nếu mọi thứ chạy ổn, xóa chứng chỉ thử rồi xin chứng chỉ thật:

```bash
sudo rm -rf data/certbot/conf
bash deploy/scripts/init-ssl.sh
```

`init-ssl.sh` sẽ:

1. Build và khởi động `mysql`, `backend`, `web`. **Lần đầu** mất 5–15 phút (build image + nạp database).
2. Kiểm tra database nạp có lỗi không. Nếu file SQL lỗi, script dừng và hướng dẫn cách làm lại.
3. Xin chứng chỉ Let's Encrypt (lệnh này đồng ý với điều khoản của Let's Encrypt thay bạn).
4. Tạo bản ảnh WebP cho ảnh upload.
5. Chuyển sang HTTPS và bật tự gia hạn chứng chỉ.

Kiểm tra:

```bash
docker compose ps                         # 4 service "running", mysql "healthy"
curl -I https://chaugiangfood.com         # HTTP/2 200
curl -s https://chaugiangfood.com/api/categories | head -c 200
```

---

## 8. Đặt mật khẩu quản trị

Mật khẩu tài khoản quản trị trong dữ liệu **không** được công bố. Tự đặt mật khẩu mới (nhập ẩn, tối thiểu 12 ký tự):

```bash
bash deploy/scripts/set-admin-password.sh admin@chaugiangfood.com
```

Đăng nhập tại `https://chaugiangfood.com/admin`. Dữ liệu có sẵn các tài khoản `admin@`, `editor@`, `info@chaugiangfood.com` (dữ liệu mẫu có thêm `superadmin@chaugiangfood.com`). Đặt mật khẩu cho tài khoản nào sẽ dùng; tài khoản không dùng thì vô hiệu hóa trong trang quản trị.

---

## 9. Bật sao lưu và nén ảnh tự động

Chạy thử sao lưu một lần:

```bash
sudo bash deploy/scripts/backup.sh
ls -lh backups/
```

Đặt lịch chạy mỗi đêm:

```bash
sudo crontab -e
```

Thêm 2 dòng (sao lưu lúc 2:30, nén ảnh mới tải lên lúc 3:00):

```text
30 2 * * * cd /opt/chaugiangfood && bash deploy/scripts/backup.sh >> backups/backup.log 2>&1
0 3 * * * cd /opt/chaugiangfood && bash deploy/scripts/optimize-images.sh >> backups/optimize-images.log 2>&1
```

> ⚠️ **Bản sao lưu chỉ nằm trên VPS sẽ mất cùng VPS.** Nên đẩy thêm ra ngoài (Google Drive, OneDrive, S3, Cloudflare R2…) bằng [rclone](https://rclone.org/install/):
>
> ```bash
> sudo -v ; curl https://rclone.org/install.sh | sudo bash
> sudo rclone config                     # tạo một "remote", ví dụ tên gdrive
> ```
>
> Rồi đặt trong `.env`: `BACKUP_REMOTE=gdrive:chaugiangfood-backup`. Mỗi tháng thử khôi phục một lần để chắc bản sao lưu dùng được.

Khôi phục khi cần (script tự sao lưu trạng thái hiện tại trước và hỏi xác nhận):

```bash
sudo bash deploy/scripts/restore.sh backups/db-YYYYMMDD-HHMMSS.sql.gz backups/files-YYYYMMDD-HHMMSS.tar.gz
```

---

## 10. Kiểm tra sau khi lên web

Mở trình duyệt (nên dùng cửa sổ ẩn danh) và đánh dấu từng mục:

- [ ] `https://chaugiangfood.com` mở được, có ổ khóa HTTPS.
- [ ] `http://chaugiangfood.com` và `https://www.chaugiangfood.com` tự chuyển về `https://chaugiangfood.com`.
- [ ] Trang Sản phẩm, chi tiết sản phẩm, Tin tức, Tuyển dụng, Liên hệ hiển thị đủ ảnh.
- [ ] Đổi ngôn ngữ VI / EN / 中文 hoạt động.
- [ ] Gửi thử form Liên hệ, thấy yêu cầu xuất hiện trong trang quản trị.
- [ ] Đăng nhập `/admin` được; thử thêm và xóa một sản phẩm nháp, tải lên một ảnh.
- [ ] `https://chaugiangfood.com/sitemap.xml` mở được.
- [ ] Khai báo sitemap trong [Google Search Console](https://search.google.com/search-console).
- [ ] Đã có ít nhất một bản sao lưu trong `backups/` (và trên `BACKUP_REMOTE` nếu có).

---

## 11. Cập nhật phiên bản mới

Mỗi khi có code mới:

1. Trên máy cá nhân: commit, push, tạo Pull Request, chờ CI xanh rồi **merge vào `main`**.
2. Trên VPS:

   ```bash
   cd /opt/chaugiangfood
   sudo bash deploy/scripts/deploy.sh
   ```

   Script tự sao lưu → `git pull` → build lại → khởi động lại → dọn image cũ. Website gián đoạn vài giây khi backend khởi động lại.

**Khi bản cập nhật có thay đổi cấu trúc database** (có file migration mới trong `database/`): backend **không** tự sửa database, và khi khởi động nó kiểm tra database có đủ các cột mà code cần. Thứ tự làm phụ thuộc loại thay đổi:

| Migration | Thứ tự | Lý do |
|---|---|---|
| **Thêm** cột / bảng | Chạy migration **trước**, rồi deploy | Code mới cần cột mới, thiếu thì backend không khởi động được |
| **Xóa** cột / bảng | Deploy **trước**, rồi chạy migration | Code cũ còn đọc cột đó, xóa trước thì website báo lỗi 500 |

Lệnh chạy một file migration (sao lưu trước):

```bash
cd /opt/chaugiangfood
sudo bash deploy/scripts/backup.sh
git pull --ff-only                       # lấy file migration về VPS
docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot --default-character-set=utf8mb4 chaugiang_food' < database/<ten-file-migration>.sql
```

> `database/migration_drop_arabic.sql` (bỏ tiếng Ả Rập) `database/migration_drop_b2b_product_fields.sql` (bỏ các trường sản phẩm không dùng cho B2B) và `database/migration_add_certificate_library.sql` (thư viện chứng nhận) **chỉ** dành cho database tạo từ schema cũ. Database tạo mới theo hướng dẫn này đã đúng cấu trúc, **không** cần chạy.

---

## 12. Sự cố thường gặp

| Hiện tượng | Nguyên nhân / cách xử lý |
|---|---|
| `init-ssl.sh` báo lỗi xin chứng chỉ | DNS chưa trỏ đúng IP, cổng 80 bị chặn, hoặc Cloudflare đang bật đám mây cam. Kiểm tra lại mục 2.2 và `sudo ufw status`. |
| Trang báo **502 Bad Gateway** | Backend chưa chạy xong hoặc bị lỗi: `docker compose logs --tail=100 backend`. |
| Backend báo `Schema-validation` | Database chưa khớp code: chạy file migration (mục 11). |
| Backend không kết nối được MySQL | Lần đầu MySQL còn đang nạp dữ liệu, chờ thêm 1–2 phút. |
| Đổi `DB_INIT_DATA_FILE` nhưng dữ liệu không đổi | File này chỉ được nạp lần đầu. Muốn nạp lại phải khởi tạo lại database (**mất dữ liệu hiện có**, sao lưu trước). |
| Tải ảnh lên trang quản trị báo lỗi | Chạy lại `bash deploy/scripts/setup.sh` để đặt quyền ghi cho `data/uploads`. |
| Website chậm, VPS hết RAM | Nâng VPS lên 4 GB RAM. Xem mức dùng: `docker stats --no-stream`. |
| Hết dung lượng đĩa | `docker system prune -f`, giảm `BACKUP_KEEP_DAYS` trong `.env`. Xem: `df -h && du -sh data/* backups`. |

Lệnh xem nhanh:

```bash
docker compose ps                        # trạng thái
docker compose logs -f backend           # log backend (Ctrl + C để thoát)
docker compose restart backend           # khởi động lại backend
```

Các sự cố khác: xem mục [Sự cố khi deploy](README.md#sự-cố-khi-deploy) trong README.

---

## 13. Những việc tuyệt đối không làm

- ❌ **Không** xóa thư mục `data/mysql` trên VPS đang chạy thật: mất toàn bộ database.
- ❌ **Không** chạy lại `database/chaugiang_food_schema.sql` trên database thật: file này **xóa database và tạo lại từ đầu**.
- ❌ **Không** commit file `.env` hay `database/data.sql` lên Git.
- ❌ **Không** xóa thư mục `data/` hay `backups/` để "làm sạch" ổ đĩa (dùng `docker system prune -f`).
- ❌ **Không** mở cổng MySQL (3306) ra Internet.
- ❌ **Không** dùng lại các mật khẩu, `JWT_SECRET` từng xuất hiện trong code hoặc chat.

`docker compose down` thông thường **không** xóa dữ liệu, dùng được khi cần dừng hệ thống.
