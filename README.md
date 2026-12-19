# Châu Giang Food

Website giới thiệu doanh nghiệp và sản phẩm Châu Giang Food, kèm khu vực quản trị nội dung (`/admin`).

Repository gồm 3 phần:

| Thư mục | Nội dung |
|---|---|
| `chaugiangfood/` | Frontend: Vue 3 + TypeScript + Vite |
| `chaugiangfoodbackend/` | Backend: Spring Boot 4.2 (Java 25) + MySQL |
| `database/` | Script SQL tạo database và dữ liệu mẫu |

> **Bạn vừa clone về và chưa cài gì?** Làm lần lượt mục [Chạy nhanh trên máy local](#chạy-nhanh-trên-máy-local) từ bước 1 đến bước 6. Tổng thời gian khoảng 15–20 phút.

## Mục lục

- [Chạy nhanh trên máy local](#chạy-nhanh-trên-máy-local)
  - [Bước 1. Cài công cụ](#bước-1-cài-công-cụ)
  - [Bước 2. Lấy mã nguồn](#bước-2-lấy-mã-nguồn)
  - [Bước 3. Tạo database](#bước-3-tạo-database)
  - [Bước 4. Chạy backend](#bước-4-chạy-backend)
  - [Bước 5. Chạy frontend](#bước-5-chạy-frontend)
  - [Bước 6. Đặt mật khẩu và đăng nhập trang quản trị](#bước-6-đặt-mật-khẩu-và-đăng-nhập-trang-quản-trị)
- [Biến môi trường hoạt động thế nào](#biến-môi-trường-hoạt-động-thế-nào)
- [Danh sách biến môi trường](#danh-sách-biến-môi-trường)
- [Cấu trúc repository](#cấu-trúc-repository)
- [Các trang và API chính](#các-trang-và-api-chính)
- [Đa ngôn ngữ](#đa-ngôn-ngữ)
- [Build và kiểm tra](#build-và-kiểm-tra)
- [Xử lý sự cố](#xử-lý-sự-cố)
- [Triển khai lên VPS bằng Docker](#triển-khai-lên-vps-bằng-docker)
  - [Chạy thử bằng Docker trên máy cá nhân](#chạy-thử-bằng-docker-trên-máy-cá-nhân-chưa-có-vps)
- [Tài liệu liên quan](#tài-liệu-liên-quan)

---

## Chạy nhanh trên máy local

Hướng dẫn viết cho **Windows + PowerShell**. Trên macOS/Linux, thay `.\mvnw.cmd` bằng `./mvnw` và đặt biến bằng `export TEN=giatri`.

### Bước 1. Cài công cụ

| Công cụ | Phiên bản | Ghi chú |
|---|---|---|
| Git | bất kỳ | Kèm **Git LFS** để tải vài ảnh TIFF lớn |
| Node.js | `20.19+` hoặc `22.12+` | Đã kèm npm. CI dùng Node 22 |
| JDK | **25** | Bắt buộc đúng 25 vì `pom.xml` đặt `java.version=25` |
| MySQL Server | 8.0.19+ | Nên cài kèm MySQL Workbench cho dễ thao tác |
| Maven | không cần | Backend có sẵn Maven Wrapper (`mvnw.cmd`) |

Kiểm tra sau khi cài (mở PowerShell **mới** để nhận PATH mới):

```powershell
git --version
node --version
java -version
mysql --version
```

`java -version` phải hiện `25.x`. Nếu không, kiểm tra biến `JAVA_HOME` và `PATH` đang trỏ đúng JDK 25.

Ghi nhớ **mật khẩu user `root` của MySQL** đặt lúc cài, vì bước 4 sẽ cần đến.

### Bước 2. Lấy mã nguồn

```powershell
git clone https://github.com/Nguyn142857/chaugiangfood.git
Set-Location .\chaugiangfood
git lfs install
git lfs pull
```

Từ đây trở đi, "**thư mục gốc**" nghĩa là thư mục `chaugiangfood` vừa clone (thư mục chứa file README này).

### Bước 3. Tạo database

Chạy **2 file theo đúng thứ tự**: `chaugiang_food_schema.sql` trước, `chaugiang_food_seed.sql` sau.

> ⚠️ `chaugiang_food_schema.sql` bắt đầu bằng `DROP DATABASE IF EXISTS chaugiang_food`. Chạy lại sẽ **xóa sạch** database `chaugiang_food` đang có. Chỉ chạy khi tạo mới hoặc đã sao lưu.

**Cách A: MySQL Workbench.** Kết nối vào server local, chọn *File → Open SQL Script*, mở `database/chaugiang_food_schema.sql` rồi bấm ⚡ (Execute). Làm tương tự với `database/chaugiang_food_seed.sql`.

**Cách B: dòng lệnh.** Chạy từ thư mục gốc, mỗi lệnh sẽ hỏi mật khẩu `root`:

```powershell
cmd /c "mysql -u root -p --default-character-set=utf8mb4 < database\chaugiang_food_schema.sql"
```

```powershell
cmd /c "mysql -u root -p --default-character-set=utf8mb4 < database\chaugiang_food_seed.sql"
```

(Phải gọi qua `cmd /c` vì PowerShell không hỗ trợ chuyển hướng `<`.)

Kiểm tra: trong MySQL, `SHOW DATABASES;` phải có `chaugiang_food`.

Các file `.sql` khác trong `database/` (có ngày trong tên, `Dump*.sql`, `*_reset_dev.sql`) là bản sao lưu hoặc script đặc biệt. **Không** cần chạy khi cài mới. Xem thêm [Tài liệu liên quan](#tài-liệu-liên-quan).

### Bước 4. Chạy backend

Mở **cửa sổ PowerShell thứ nhất** tại thư mục gốc:

```powershell
Set-Location .\chaugiangfoodbackend
$env:SPRING_PROFILES_ACTIVE = "dev"
$env:DB_PASSWORD = "mat-khau-root-MySQL-cua-ban"
.\mvnw.cmd spring-boot:run
```

Với máy local, **chỉ cần 2 biến này**. Mọi biến khác đã có giá trị mặc định trong profile `dev` (xem [Biến môi trường hoạt động thế nào](#biến-môi-trường-hoạt-động-thế-nào)). Nếu mật khẩu `root` của bạn đúng là `123456` thì có thể bỏ dòng `DB_PASSWORD`.

Lần chạy đầu, Maven tải thư viện nên mất vài phút. Backend chạy thành công khi log hiện dòng tương tự:

```text
Tomcat started on port 8080 (http) ...
Started ChaugiangfoodbackendApplication in ... seconds
```

Kiểm tra trên trình duyệt:

- `http://localhost:8080/api/products`: trả về JSON danh sách sản phẩm.
- `http://localhost:8080/swagger-ui/index.html`: tài liệu API (chỉ có khi bật profile `dev`).

**Giữ cửa sổ này mở** suốt thời gian làm việc. Biến `$env:...` chỉ tồn tại trong cửa sổ PowerShell hiện tại; mở cửa sổ mới thì phải đặt lại.

### Bước 5. Chạy frontend

Mở **cửa sổ PowerShell thứ hai** tại thư mục gốc:

```powershell
Set-Location .\chaugiangfood
npm ci
npm run dev
```

Mở `http://localhost:5173`.

Frontend **không cần file `.env`** khi chạy local. Vite tự chuyển tiếp (proxy) các request `/api`, `/uploads` và `/sitemap.xml` sang `http://localhost:8080` (xem `chaugiangfood/vite.config.ts`).

### Bước 6. Đặt mật khẩu và đăng nhập trang quản trị

Dữ liệu mẫu tạo sẵn 3 tài khoản quản trị, nhưng **mật khẩu của chúng không được công bố**. Bạn cần tự đặt mật khẩu cho tài khoản mình muốn dùng.

| Email | Vai trò |
|---|---|
| `superadmin@chaugiangfood.com` | `SUPER_ADMIN` |
| `admin@chaugiangfood.com` | `ADMIN` |
| `editor@chaugiangfood.com` | `EDITOR` |

**6.1. Tạo mã băm BCrypt cho mật khẩu mới.** Làm trong một thư mục tạm, không làm trong repository:

```powershell
$tmp = Join-Path $env:TEMP "cgf-bcrypt"
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
Set-Location $tmp
npm init -y | Out-Null
npm install bcryptjs@2 --silent
node -e "console.log(require('bcryptjs').hashSync(process.argv[1], 12))" "MatKhauMoi@2026"
```

Thay `MatKhauMoi@2026` bằng mật khẩu bạn muốn. Lệnh in ra chuỗi dạng `$2a$12$...`; hãy sao chép chuỗi đó.

**6.2. Cập nhật vào database** (MySQL Workbench hoặc `mysql -u root -p`):

```sql
USE chaugiang_food;
UPDATE users
SET password_hash = '$2a$12$...chuoi-vua-sao-chep...'
WHERE email = 'admin@chaugiangfood.com';
```

**6.3. Đăng nhập** tại `http://localhost:5173/admin` bằng email và mật khẩu vừa đặt.

---

## Biến môi trường hoạt động thế nào

Backend đọc cấu hình từ `chaugiangfoodbackend/src/main/resources/`:

| File | Khi nào dùng | Đặc điểm |
|---|---|---|
| `application.properties` | Luôn được nạp | Cấu hình **an toàn cho production**: **không** có giá trị mặc định cho `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET`, `UPLOAD_DIR`. Thiếu biến nào thì backend **dừng ngay khi khởi động**. |
| `application-dev.properties` | Khi `SPRING_PROFILES_ACTIVE=dev` | Bổ sung giá trị mặc định cho máy local: user `root`, mật khẩu `123456`, JWT secret dùng cho dev, thư mục ảnh mẫu `src/main/resources/static/uploads`, bật Swagger. |
| `application-local.properties` | Khi bật thêm profile `local` | **Không có trong Git** (đã nằm trong `.gitignore`). Tự tạo nếu muốn lưu cấu hình riêng của máy mình, ví dụ mật khẩu MySQL. |

Vì vậy:

- **Máy local:** luôn đặt `SPRING_PROFILES_ACTIVE=dev`. Quên bước này, backend sẽ báo lỗi kiểu `Could not resolve placeholder 'DB_USERNAME'` rồi dừng.
- **Không muốn gõ lại `DB_PASSWORD` mỗi lần:** tạo file `chaugiangfoodbackend/src/main/resources/application-local.properties` với nội dung:

  ```properties
  spring.datasource.password=mat-khau-root-MySQL-cua-ban
  ```

  Sau đó chạy với `$env:SPRING_PROFILES_ACTIVE = "dev,local"`.
- **Production:** **không** bật profile `dev`. Đặt đầy đủ các biến bắt buộc ở bảng dưới.

Frontend chỉ đọc các biến bắt đầu bằng `VITE_`, từ file `chaugiangfood/.env.local` (không có trong Git). Khi chạy local, không cần tạo file này.

## Danh sách biến môi trường

**Backend**

| Biến | Bắt buộc ở production | Mặc định khi bật `dev` | Mục đích |
|---|---|---|---|
| `SPRING_PROFILES_ACTIVE` | không đặt | `dev` (tự đặt khi chạy local) | Chọn profile cấu hình |
| `DB_URL` | không | `jdbc:mysql://localhost:3306/chaugiang_food?...` | Địa chỉ JDBC tới MySQL |
| `DB_USERNAME` | **có** | `root` | User MySQL |
| `DB_PASSWORD` | **có** | `123456` | Mật khẩu MySQL |
| `JWT_SECRET` | **có** | secret dùng cho dev | Khóa ký JWT, tối thiểu 32 byte ngẫu nhiên |
| `UPLOAD_DIR` | **có** | `src/main/resources/static/uploads` | Thư mục lưu ảnh upload, phục vụ qua `/uploads/**` |
| `APP_CV_STORAGE_DIR` | nên đặt | thư mục temp của hệ điều hành | Thư mục riêng tư lưu CV ứng viên (không public) |
| `JWT_EXPIRATION_SECONDS` | không | `28800` (8 giờ) | Thời hạn token đăng nhập |
| `CORS_ALLOWED_ORIGIN` | nên đặt | `http://localhost:5173` | Origin frontend được phép gọi API |
| `SWAGGER_ENABLED` | không | `true` (production: `false`) | Bật/tắt Swagger UI |
| `SITE_URL` | không | `https://chaugiangfood.com` | Domain dùng trong `sitemap.xml` |
| `FORWARD_HEADERS_STRATEGY` | khi có reverse proxy | `none` | Đặt `framework` khi chạy sau Nginx/Cloudflare để lấy đúng IP người dùng |
| `RATE_LIMIT_LOGIN_MAX` / `_WINDOW` | không | `10` lần / `900` giây | Giới hạn đăng nhập theo IP |
| `RATE_LIMIT_CONTACT_MAX` / `_WINDOW` | không | `5` lần / `600` giây | Giới hạn gửi liên hệ |
| `RATE_LIMIT_APPLICATION_MAX` / `_WINDOW` | không | `5` lần / `600` giây | Giới hạn gửi hồ sơ ứng tuyển |
| `GOOGLE_TRANSLATE_API_KEY` | tùy chọn | trống | Dùng cho API dịch `/api/translations`; trống thì tính năng dịch không chạy |

Tạo `JWT_SECRET` ngẫu nhiên bằng PowerShell:

```powershell
$b = New-Object byte[] 64; [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b); [Convert]::ToBase64String($b)
```

**Frontend** (`chaugiangfood/.env.local`, đọc lúc build)

| Biến | Mặc định | Mục đích |
|---|---|---|
| `VITE_API_BASE_URL` | trống (dùng Vite proxy) | Địa chỉ backend khi frontend và API khác domain |
| `VITE_SITE_URL` | domain hiện tại | Domain công khai cho canonical, hreflang, og:url |

Mọi biến `VITE_` đều bị đưa vào bundle JavaScript, ai cũng đọc được. **Không** đặt secret hay API key vào đây.

## Cấu trúc repository

```text
.
├── chaugiangfood/                  # Frontend Vue
│   ├── public/                     # File phục vụ trực tiếp (ảnh sản phẩm mẫu, robots.txt...)
│   ├── scripts/optimize-images.mjs # Nén ảnh: npm run optimize:images
│   ├── src/
│   │   ├── components/             # common/ (dùng chung), layout/ (header, footer, cờ ngôn ngữ)
│   │   ├── features/               # Mã nguồn theo tính năng: about, admin, certificates,
│   │   │                           #   contact, home, news, products, recruitment, Services
│   │   ├── locales/                # Bản dịch: vi.ts, en.ts, zh.ts
│   │   ├── router/                 # Định nghĩa route
│   │   ├── seo/content.ts          # Tiêu đề/mô tả SEO theo trang và ngôn ngữ
│   │   ├── services/               # Gọi API công khai; services/admin/ cho trang quản trị
│   │   ├── i18n.ts
│   │   └── main.ts
│   └── vite.config.ts              # Cấu hình proxy /api, /uploads, /sitemap.xml
├── chaugiangfoodbackend/           # Backend Spring Boot
│   ├── src/main/java/com/example/chaugiangfoodbackend/
│   │   ├── common/  config/  entity/  repository/  security/
│   │   └── module/                 # admin, auth, product, news, recruitment, ...
│   ├── src/main/resources/
│   │   ├── application*.properties # Xem "Biến môi trường hoạt động thế nào"
│   │   └── static/uploads/         # Ảnh mẫu dùng khi chạy profile dev
│   ├── mvnw.cmd / mvnw
│   └── pom.xml
├── database/
│   ├── chaugiang_food_schema.sql   # Tạo database + bảng (XÓA database cũ)
│   ├── chaugiang_food_seed.sql     # Dữ liệu mẫu, chạy sau schema
│   ├── migration_drop_arabic.sql   # Bỏ cột tiếng Ả Rập khỏi database tạo từ schema cũ
│   ├── migration_drop_b2b_product_fields.sql # Bỏ nhà sản xuất, nguyên liệu, xuất xứ, hạn sử dụng, điểm bán
│   ├── migration_add_certificate_library.sql # Thêm thư viện chứng nhận (bảng product_certificate_links)
│   ├── chaugiang_food_reset_dev.sql# Xóa dữ liệu nghiệp vụ để reset môi trường dev
│   └── *_2026*.sql, Dump*.sql      # Bản sao lưu theo ngày
├── deploy/                         # Triển khai production: cấu hình Nginx, script vận hành
│   ├── nginx/                      # http/ (lúc xin SSL), https/, snippets/ (cấu hình chung)
│   └── scripts/                    # setup, init-ssl, deploy, backup, restore, set-admin-password
├── docker-compose.yml              # Chạy production: web (Nginx) + backend + mysql + certbot
├── .env.example                    # Mẫu biến môi trường production (sao chép thành .env)
├── .env.local.example              # Mẫu .env để chạy thử Docker trên máy cá nhân
├── docker-compose.local.yml        # Bổ sung cho chạy thử trên máy: HTTP, không certbot
├── CG_PRODUCT_IMAGE/               # Ảnh gốc sản phẩm (file thiết kế nặng không đưa lên Git)
└── .github/workflows/ci.yml        # CI: build frontend + test backend với MySQL
```

## Các trang và API chính

### Trang frontend

| Đường dẫn | Nội dung |
|---|---|
| `/` | Trang chủ |
| `/about`, `/who-we-are`, `/our-factory`, `/company-profile`, `/catalog` | Giới thiệu doanh nghiệp |
| `/products`, `/products/:slug` | Danh sách và chi tiết sản phẩm (`/products2/...` tự chuyển về đây) |
| `/certificate` | Chứng nhận |
| `/service/beverage-products-development` | Phát triển sản phẩm đồ uống |
| `/service/beverage-packaging-design` | Thiết kế bao bì |
| `/service/beverage-private-label` | Private label |
| `/home/blog`, `/home/blog/:category/:slug` | Tin tức, sự kiện |
| `/contact` | Liên hệ |
| `/recruitment` | Tuyển dụng |
| `/admin` | Trang quản trị |

### API công khai

| Method | Endpoint | Mô tả |
|---|---|---|
| `GET` | `/api/products` | Danh sách sản phẩm (`keyword`, `status`, `featured`, `categoryId`, `page`, `size`, `direction`) |
| `GET` | `/api/products/{id}`, `/api/products/slug/{slug}` | Chi tiết sản phẩm |
| `GET` | `/api/categories` | Danh mục sản phẩm |
| `GET` | `/api/news?type=NEWS\|EVENT&page=0&size=10` | Tin tức hoặc sự kiện |
| `GET` | `/api/news/{slug}` | Chi tiết bài viết |
| `GET` | `/api/services` | Dịch vụ |
| `GET` | `/api/recruitments` | Vị trí đang tuyển |
| `POST` | `/api/contacts` | Gửi liên hệ |
| `POST` | `/api/recruitments/{id}/applications` | Gửi hồ sơ (JSON hoặc multipart có trường `cv`) |
| `POST` | `/api/translations` | Dịch nội dung (cần `GOOGLE_TRANSLATE_API_KEY`) |
| `POST` | `/api/auth/login` | Đăng nhập, nhận JWT |

API quản trị nằm dưới `/api/admin/**` và cần header `Authorization: Bearer <JWT>` của tài khoản có vai trò `SUPER_ADMIN`, `ADMIN` hoặc `EDITOR`. Upload tối đa 10 MB mỗi file và 20 MB mỗi request. Chi tiết request/response xem tại Swagger UI.

## Đa ngôn ngữ

- Có 3 ngôn ngữ: tiếng Việt (`vi`), tiếng Anh (`en`, mặc định), tiếng Trung (`zh`; link cũ dùng `cn` vẫn được nhận). Chọn bằng `?lang=vi|en|zh`; lựa chọn được lưu trong `localStorage` với key `lang`.
- Khi thêm chữ hiển thị trên giao diện, thêm vào **cả 3 file** trong `chaugiangfood/src/locales/` và dùng `t('...')` thay vì viết cứng.
- Nội dung lấy từ database (sản phẩm, tin tức...) không được dịch bằng các file này.

## Build và kiểm tra

Frontend (trong `chaugiangfood/`):

```powershell
npm run build
```

Lệnh này kiểm tra TypeScript (`vue-tsc`) rồi build ra `dist/`. Xem thử bản build bằng `npm run preview`. Trước khi commit ảnh mới trong `src/assets` hoặc `public`, chạy `npm run optimize:images`.

Backend (trong `chaugiangfoodbackend/`):

```powershell
.\mvnw.cmd test
```

```powershell
.\mvnw.cmd package
```

File JAR nằm trong `target/`. Test cần MySQL đang chạy và các biến môi trường như ở bước 4.

## Xử lý sự cố

| Triệu chứng | Nguyên nhân và cách xử lý |
|---|---|
| `Could not resolve placeholder 'DB_USERNAME'` (hoặc `JWT_SECRET`, `UPLOAD_DIR`) | Chưa đặt `$env:SPRING_PROFILES_ACTIVE = "dev"` trong cửa sổ đang chạy backend. |
| `Access denied for user 'root'@'localhost'` | Sai `DB_PASSWORD`. Đặt lại đúng mật khẩu MySQL của bạn. |
| `Communications link failure` | MySQL Server chưa chạy hoặc không ở cổng 3306. Bật service MySQL (`services.msc`). |
| `Unknown database 'chaugiang_food'` hoặc lỗi thiếu bảng / `Schema-validation` | Chưa chạy hoặc chạy thiếu bước 3. Backend dùng `ddl-auto=validate` nên **không tự tạo bảng**. |
| `release version 25 not supported` / `invalid target release` | Máy chưa dùng JDK 25. Kiểm tra `java -version` và `JAVA_HOME`. |
| `Port 8080 was already in use` | Một backend khác đang chạy. Tắt nó hoặc đặt `$env:SERVER_PORT = "8081"` (khi đó sửa `target` trong `vite.config.ts` cho khớp). |
| Frontend trắng dữ liệu, console báo lỗi `/api/...` | Backend chưa chạy hoặc đã tắt. Kiểm tra `http://localhost:8080/api/products`. |
| Ảnh sản phẩm không hiển thị | Kiểm tra backend chạy với profile `dev` (ảnh mẫu lấy từ `static/uploads`) và đã chạy `git lfs pull`. |
| Đăng nhập `/admin` báo sai mật khẩu | Chưa làm bước 6, hoặc dán thiếu ký tự của chuỗi `$2a$12$...`. |
| Đăng nhập báo quá nhiều lần thử | Bị giới hạn 10 lần / 15 phút theo IP. Đợi hết thời gian hoặc khởi động lại backend. |
| `npm ci` lỗi | Kiểm tra phiên bản Node (`20.19+` hoặc `22.12+`). Xóa `node_modules` rồi chạy lại. |

## Triển khai lên VPS bằng Docker

> 👉 Lần đầu đưa website lên Internet? Làm theo hướng dẫn từng bước trong [READ_ME_IF_WANT_TO_DEPLOY_TO_PUBLIC_WEBSITE.md](READ_ME_IF_WANT_TO_DEPLOY_TO_PUBLIC_WEBSITE.md). Phần dưới đây là tài liệu tham khảo chi tiết.

Toàn bộ hệ thống chạy trên **một VPS** bằng Docker Compose (`docker-compose.yml` ở thư mục gốc):

```text
Internet ──► web (Nginx: frontend + HTTPS + reverse proxy) ──► backend (Spring Boot) ──► mysql
                       └─ /uploads/* đọc thẳng từ data/uploads        certbot: tự gia hạn SSL
```

| Thành phần | File |
|---|---|
| Image frontend + Nginx | `chaugiangfood/Dockerfile` |
| Image backend | `chaugiangfoodbackend/Dockerfile` |
| Cấu hình Nginx | `deploy/nginx/https/`, `deploy/nginx/http/` (chỉ dùng lúc xin SSL), `deploy/nginx/snippets/` |
| Biến môi trường mẫu | `.env.example` |
| Script vận hành | `deploy/scripts/` (`setup.sh`, `init-ssl.sh`, `set-admin-password.sh`, `optimize-images.sh`, `deploy.sh`, `backup.sh`, `restore.sh`) |
| Công cụ nén ảnh | `deploy/tools/optimize_images.py` (tạo bản WebP, dùng chung cho ảnh upload và ảnh giao diện) |

Dữ liệu production nằm trong thư mục `data/` cạnh `docker-compose.yml` (không có trong Git):

| Thư mục | Nội dung |
|---|---|
| `data/mysql/` | Dữ liệu MySQL |
| `data/uploads/` | Ảnh sản phẩm, danh mục, tin tức (công khai qua `/uploads/...`) |
| `data/cvs/` | CV ứng viên (riêng tư, chỉ tải qua API admin) |
| `data/certbot/` | Chứng chỉ SSL |

### Chạy thử bằng Docker trên máy cá nhân (chưa có VPS)

Chạy đúng các container sẽ dùng trên VPS, nhưng bằng HTTP tại `http://localhost`, không cần domain hay SSL. Nên chạy thử bước này trước khi thuê VPS.

> Cách này **khác** với [Chạy nhanh trên máy local](#chạy-nhanh-trên-máy-local) (chạy `npm run dev` và `mvnw` để lập trình). Hai cách dùng hai database riêng: MySQL trong Docker lưu ở thư mục `data/mysql` và không động tới MySQL bạn đã cài sẵn ở cổng 3306.

**Cần có:** [Docker Desktop](https://www.docker.com/products/docker-desktop/) đang chạy (biểu tượng cá voi ở khay hệ thống báo *Engine running*), [Git for Windows](https://git-scm.com/download/win), RAM trống khoảng 3 GB. Cổng 80 phải trống, nếu không thì đổi `WEB_PORT` (xem bước 1).

Mở **PowerShell** tại thư mục repository (ví dụ `D:\chaugiangfood`) rồi làm lần lượt:

**1. Tạo file cấu hình**

```powershell
Copy-Item .env.local.example .env
```

File này đã có sẵn giá trị dùng được ngay. Chỉ cần sửa khi:
- cổng 80 bị chiếm: đặt `WEB_PORT=8088`, website sẽ ở `http://localhost:8088`;
- muốn nạp dữ liệu mẫu thay vì dữ liệu thật: đặt `DB_INIT_DATA_FILE=./database/chaugiang_food_seed.sql`.

> Mật khẩu trong file này (`local-only-...`) chỉ dùng trên máy bạn. Các script sẽ báo lỗi nếu file này bị mang lên VPS với domain thật.

**2. Chép ảnh sản phẩm, danh mục, tin tức vào thư mục dữ liệu**

```powershell
New-Item -ItemType Directory -Force data\uploads | Out-Null
Copy-Item -Recurse -Force chaugiangfoodbackend\src\main\resources\static\uploads\* data\uploads\
```

**3. Build và chạy**

```powershell
docker compose up -d --build
```

Lần đầu mất khoảng 3–10 phút: tải image, build frontend và backend, MySQL nạp schema cùng dữ liệu. Những lần sau chỉ mất vài giây. Xem trạng thái:

```powershell
docker compose ps
```

Khi `mysql` hiện `healthy` và cả `backend`, `web` đều `running` là xong.

Tạo bản WebP cho ảnh upload để trang tải nhanh như trên production (khoảng 2 phút, có thể bỏ qua khi chỉ thử chức năng):

```powershell
& "C:\Program Files\Git\bin\bash.exe" deploy/scripts/optimize-images.sh
``` Có đúng 3 service; `certbot` không chạy trên máy cá nhân.

**4. Kiểm tra dữ liệu đã nạp đủ**

```powershell
docker compose logs mysql | Select-String "^ERROR"
```

Lệnh **không in gì** là đúng. Nếu có dòng `ERROR`, file SQL bị lỗi và database đang thiếu dữ liệu. Sửa file SQL, rồi làm lại từ đầu bằng [cách ở mục Xóa sạch](#lệnh-hằng-ngày-khi-chạy-thử).

**5. Mở website**

- Website: <http://localhost>
- Trang quản trị: <http://localhost/admin>

Nếu trang báo **502 Bad Gateway**, backend vẫn đang khởi động. Chờ khoảng 30 giây rồi tải lại, hoặc theo dõi log bằng `docker compose logs -f backend` cho tới khi thấy dòng `Started ChaugiangfoodbackendApplication`.

**6. Đặt mật khẩu tài khoản quản trị**

```powershell
& "C:\Program Files\Git\bin\bash.exe" deploy/scripts/set-admin-password.sh superadmin@chaugiangfood.com
```

Nhập mật khẩu mới hai lần; mật khẩu không hiện ra khi gõ và phải dài tối thiểu 12 ký tự. Lần đầu chạy, lệnh tải thêm image `httpd` để băm mật khẩu. Sau đó đăng nhập tại <http://localhost/admin>.

**Xem database bằng MySQL Workbench (tùy chọn):** host `127.0.0.1`, port `3307`, user `root`, mật khẩu là giá trị `MYSQL_ROOT_PASSWORD` trong `.env`.

#### Lệnh hằng ngày khi chạy thử

| Việc | Lệnh (PowerShell, tại thư mục repository) |
|---|---|
| Dừng (giữ dữ liệu) | `docker compose stop` |
| Chạy lại | `docker compose up -d` |
| Cập nhật sau khi sửa code | `docker compose up -d --build` |
| Xem log | `docker compose logs -f backend` (hoặc `web`, `mysql`) |
| Sao lưu thử | `& "C:\Program Files\Git\bin\bash.exe" deploy/scripts/backup.sh` (file lưu vào `backups\`) |
| Xóa sạch, nạp lại database từ đầu | `docker compose down` rồi `Remove-Item -Recurse -Force data\mysql`, sau đó `docker compose up -d` |

Code sửa trên máy **chỉ có hiệu lực trong Docker sau khi build lại** (`--build`). Khi đang lập trình thì dùng cách [Chạy nhanh trên máy local](#chạy-nhanh-trên-máy-local) sẽ tiện hơn.

Khi lên VPS, **không** chép `.env` và thư mục `data/` từ máy cá nhân. Làm lại từ đầu theo các bước bên dưới với `.env.example`.

### 1. Chuẩn bị VPS và domain

- VPS **Ubuntu 22.04/24.04**, tối thiểu **2 GB RAM** (khuyến nghị **4 GB**), 2 vCPU, 40 GB ổ đĩa.
- Trỏ DNS (bản ghi **A**) của `chaugiangfood.com` và `www.chaugiangfood.com` về **IP của VPS**. Kiểm tra bằng `ping chaugiangfood.com`.
- Nếu dùng Cloudflare: lúc xin SSL lần đầu, để đám mây **xám** (DNS only); sau đó mới bật đám mây cam. Xem [Dùng Cloudflare](#dùng-cloudflare-tùy-chọn).

Đăng nhập VPS qua SSH, cài Docker và mở tường lửa (chỉ SSH, HTTP, HTTPS):

```bash
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker $USER      # đăng xuất rồi đăng nhập lại để có hiệu lực
sudo ufw allow OpenSSH && sudo ufw allow 80/tcp && sudo ufw allow 443/tcp && sudo ufw enable
docker --version && docker compose version
```

### 2. Lấy mã nguồn

```bash
sudo mkdir -p /opt/chaugiangfood && sudo chown $USER /opt/chaugiangfood
git clone https://github.com/Nguyn142857/chaugiangfood.git /opt/chaugiangfood
cd /opt/chaugiangfood
git lfs install && git lfs pull     # nếu chưa có git-lfs: sudo apt install git-lfs
```

Mọi lệnh tiếp theo chạy trong `/opt/chaugiangfood`.

### 3. Tạo file `.env`

```bash
cp .env.example .env
nano .env
```

Điền các giá trị (giải thích chi tiết trong `.env.example`):

- `DOMAIN`, `LETSENCRYPT_EMAIL`, `INCLUDE_WWW` (đặt `false` nếu chưa trỏ DNS cho `www`).
- `MYSQL_ROOT_PASSWORD`, `DB_PASSWORD`, `JWT_SECRET`: **mỗi biến một chuỗi ngẫu nhiên riêng**, tạo bằng:

  ```bash
  openssl rand -base64 48 | tr -d '/+='
  ```

  (lệnh `tr` bỏ các ký tự đặc biệt để giá trị dùng an toàn trong `.env`; không dùng dấu cách hoặc ký tự `$`).
- `DB_INIT_DATA_FILE`: file dữ liệu nạp vào database **lần đầu**. Mặc định là dữ liệu mẫu `chaugiang_food_seed.sql`; đổi sang file dữ liệu thật nếu có.

> ⚠️ `.env` chứa toàn bộ mật khẩu: không commit, không gửi qua chat/email. Lưu một bản ở nơi an toàn (trình quản lý mật khẩu của công ty).

### 4. Chuẩn bị thư mục dữ liệu

```bash
bash deploy/scripts/setup.sh
```

Script kiểm tra `.env` (báo lỗi nếu còn giá trị mẫu), tạo `data/`, chép ảnh mẫu từ `chaugiangfoodbackend/src/main/resources/static/uploads` vào `data/uploads` (chỉ khi thư mục còn trống) và đặt quyền ghi cho backend.

### 5. Build, chạy và xin SSL

```bash
bash deploy/scripts/init-ssl.sh
```

Script sẽ:

1. Build image và khởi động `mysql`, `backend`, `web` ở chế độ HTTP. **Lần đầu**, MySQL nạp `database/chaugiang_food_schema.sql` và `DB_INIT_DATA_FILE` (mất 1–2 phút; build lần đầu mất thêm 5–10 phút).
2. Xin chứng chỉ Let's Encrypt (lệnh này đồng ý với điều khoản sử dụng của Let's Encrypt thay bạn).
3. Chuyển Nginx sang HTTPS và bật tự gia hạn chứng chỉ (certbot kiểm tra mỗi 12 giờ).

Muốn chạy thử trước mà không tốn lượt xin chứng chỉ thật (Let's Encrypt giới hạn số lần mỗi tuần): `LE_STAGING=1 bash deploy/scripts/init-ssl.sh`. Chứng chỉ staging bị trình duyệt cảnh báo; khi đã chạy ổn, xóa `data/certbot/conf` rồi chạy lại không có `LE_STAGING`.

Kiểm tra:

```bash
docker compose ps                        # 4 service đều "running", mysql "healthy"
docker compose logs -f backend           # chờ dòng "Started ChaugiangfoodbackendApplication"
curl -I https://chaugiangfood.com        # HTTP/2 200
curl -s https://chaugiangfood.com/api/categories | head -c 200
```

### 6. Đặt mật khẩu tài khoản quản trị

Mật khẩu của tài khoản trong dữ liệu mẫu không được công bố. Đặt mật khẩu mới (nhập ẩn, tối thiểu 12 ký tự) cho tài khoản bạn sẽ dùng:

```bash
bash deploy/scripts/set-admin-password.sh superadmin@chaugiangfood.com
```

Đăng nhập tại `https://chaugiangfood.com/admin`. Đặt mật khẩu cho các tài khoản còn lại hoặc vô hiệu hóa chúng nếu không dùng.

### Tối ưu ảnh upload

```bash
bash deploy/scripts/optimize-images.sh
```

Script tạo bản WebP (thường nhẹ hơn 5–20 lần) **bên cạnh** mỗi ảnh trong `data/uploads`, ví dụ `anh.png.webp`. Ảnh gốc giữ nguyên. Nginx tự trả bản WebP cho trình duyệt hỗ trợ và trả ảnh gốc cho trình duyệt cũ, nên **không phải đổi đường dẫn ảnh trong database**. Ảnh giao diện (trong bản build frontend) được tạo WebP tự động khi build image `web`.

Ảnh mới tải lên từ trang quản trị chỉ có bản WebP sau khi script chạy lại. Script được đặt chạy hằng đêm cùng sao lưu ở bước 7.

### 7. Bật sao lưu tự động

Sao lưu gồm database (`backups/db-*.sql.gz`) và ảnh + CV (`backups/files-*.tar.gz`), giữ `BACKUP_KEEP_DAYS` ngày.

```bash
sudo bash deploy/scripts/backup.sh       # chạy thử một lần
sudo crontab -e                          # thêm 2 dòng dưới đây: sao lưu lúc 2:30, tối ưu ảnh mới lúc 3:00 mỗi ngày
```

```text
30 2 * * * cd /opt/chaugiangfood && bash deploy/scripts/backup.sh >> backups/backup.log 2>&1
0 3 * * * cd /opt/chaugiangfood && bash deploy/scripts/optimize-images.sh >> backups/optimize-images.log 2>&1
```

> ⚠️ Bản sao lưu chỉ nằm trên VPS thì **mất cùng VPS**. Cài [rclone](https://rclone.org/install/) (`sudo -v ; curl https://rclone.org/install.sh | sudo bash`), cấu hình một đích lưu trữ bằng `sudo rclone config` (Google Drive, OneDrive, S3, Cloudflare R2…) rồi đặt `BACKUP_REMOTE=<tên-remote>:chaugiangfood-backup` trong `.env`. Định kỳ thử khôi phục để chắc bản sao lưu dùng được.

Khôi phục (ghi đè dữ liệu hiện tại; script tự sao lưu trạng thái hiện tại trước và hỏi xác nhận):

```bash
sudo bash deploy/scripts/restore.sh backups/db-20261220-023000.sql.gz backups/files-20261220-023000.tar.gz
```

### 8. Cập nhật phiên bản mới

Sau khi code mới đã được merge vào nhánh đang deploy (thường là `main`) và CI chạy xanh:

```bash
sudo bash deploy/scripts/deploy.sh
```

Script sao lưu → `git pull` → build lại image → khởi động lại các service đã đổi → dọn image cũ. Website gián đoạn vài giây khi backend khởi động lại.

> **Thay đổi cấu trúc database:** backend dùng `ddl-auto=validate`, không tự sửa bảng. Khi một bản cập nhật đổi schema, phải chạy script SQL thay đổi (ALTER TABLE…): **thêm** cột thì chạy **trước** khi deploy, **xóa** cột thì deploy code mới **trước** rồi mới chạy (code cũ còn đọc cột đó). Ví dụ: `docker compose exec -T mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot --default-character-set=utf8mb4 chaugiang_food' < migration.sql`. **Không** chạy lại `chaugiang_food_schema.sql` trên production: file này xóa toàn bộ database.

> Database tạo từ schema cũ (còn các cột `*_ar` tiếng Ả Rập) cần chạy `database/migration_drop_arabic.sql` một lần; database còn các cột nhà sản xuất / nguyên liệu / xuất xứ / hạn sử dụng / điểm bán cần chạy `database/migration_drop_b2b_product_fields.sql` một lần (sao lưu trước, xóa dữ liệu vĩnh viễn); database chưa có bảng `product_certificate_links` cần chạy `database/migration_add_certificate_library.sql` **trước** khi khởi động backend mới theo cách trên, **sau** khi đã deploy code mới. Database tạo mới từ schema hiện tại không cần.

### Lệnh vận hành thường dùng

| Việc | Lệnh |
|---|---|
| Trạng thái các service | `docker compose ps` |
| Xem log | `docker compose logs -f backend` (hoặc `web`, `mysql`) |
| Khởi động lại backend | `docker compose restart backend` |
| Dừng / chạy lại toàn bộ | `docker compose down` / `docker compose up -d` |
| Vào MySQL | `docker compose exec mysql sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot --default-character-set=utf8mb4 chaugiang_food'` |
| Dung lượng đĩa | `df -h && du -sh data/* backups` |

`docker compose down` **không** xóa dữ liệu (dữ liệu nằm trong `data/`). Tuyệt đối không xóa `data/mysql` trên production.

### Dùng Cloudflare (tùy chọn)

Cloudflare (gói miễn phí) giúp cache ảnh/video, giảm tải cho VPS và chống tấn công. Sau khi đã có SSL:

1. Bật đám mây cam cho `chaugiangfood.com` và `www`. Trong *SSL/TLS* chọn chế độ **Full (strict)**.
2. **Bắt buộc** cho Nginx biết IP thật của khách, nếu không backend sẽ thấy mọi người dùng chung vài IP của Cloudflare và giới hạn đăng nhập/gửi form sẽ chặn nhầm. Tạo `deploy/nginx/snippets/cloudflare-realip.conf`:

   ```nginx
   # Danh sách IP lấy từ https://www.cloudflare.com/ips/ (cập nhật khi Cloudflare thay đổi)
   set_real_ip_from 173.245.48.0/20;
   # ... thêm đủ từng dải IPv4 và IPv6 trong danh sách ...
   real_ip_header CF-Connecting-IP;
   ```

   Rồi thêm dòng `include /etc/nginx/snippets/cloudflare-realip.conf;` vào đầu `deploy/nginx/snippets/site.conf` và chạy `docker compose restart web`.

### Lưu ý bảo mật

- MySQL **không** mở cổng ra Internet; chỉ backend trong mạng Docker kết nối được. Backend chạy bằng user thường, không phải root.
- Swagger tắt trên production. CV ứng viên không được Nginx phục vụ công khai.
- Backend dùng user MySQL riêng (`DB_USERNAME`) chỉ có quyền trên database `chaugiang_food`; mật khẩu root chỉ dùng cho sao lưu và quản trị.
- Đăng nhập SSH bằng khóa, tắt đăng nhập bằng mật khẩu; cập nhật hệ điều hành định kỳ (`sudo apt update && sudo apt upgrade`).
- Sau khi lên production, khai báo `https://chaugiangfood.com/sitemap.xml` trong Google Search Console.

### Sự cố khi deploy

| Triệu chứng | Cách xử lý |
|---|---|
| `init-ssl.sh` báo lỗi xin chứng chỉ | DNS chưa trỏ đúng IP VPS, cổng 80 bị chặn, hoặc Cloudflare đang bật đám mây cam. Kiểm tra `curl -I http://<domain>/.well-known/acme-challenge/test` trả 404 từ Nginx. |
| Website trả 502 Bad Gateway | Backend chưa chạy xong hoặc lỗi: `docker compose logs backend`. |
| Backend báo `Schema-validation` | Database chưa khớp với code. Chạy script thay đổi schema (xem mục 8). |
| Backend báo lỗi kết nối MySQL | Lần đầu MySQL còn đang nạp dữ liệu, chờ thêm. Nếu đổi `DB_PASSWORD` sau khi MySQL đã khởi tạo thì mật khẩu cũ vẫn còn hiệu lực: đổi lại trong MySQL hoặc khởi tạo lại database. |
| Upload ảnh báo lỗi quyền ghi | Chạy lại `bash deploy/scripts/setup.sh` để đặt quyền cho `data/uploads`, `data/cvs`. |
| Đổi `DB_INIT_DATA_FILE` nhưng dữ liệu không đổi | File này chỉ nạp khi `data/mysql` còn trống (lần đầu). |
| Hết dung lượng đĩa | `docker system prune -f` (xóa image/cache cũ), giảm `BACKUP_KEEP_DAYS`. |

## Tài liệu liên quan

- [Hướng dẫn riêng cho frontend](chaugiangfood/README.md)
- [Cấu hình database chi tiết](database/backend.md)
- [Giải thích cấu trúc database](database/t_i_li_u_gi_i_th_ch_database_ch_u_giang_food.md)
- [Script tạo schema](database/chaugiang_food_schema.sql)
- [Hướng dẫn deploy lên website công khai](READ_ME_IF_WANT_TO_DEPLOY_TO_PUBLIC_WEBSITE.md)
- [Dữ liệu mẫu](database/chaugiang_food_seed.sql)
- Liên hệ dev chính của dự án: 0347454707
