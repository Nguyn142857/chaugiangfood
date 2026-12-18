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
- [Triển khai production](#triển-khai-production)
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
│   │   ├── locales/                # Bản dịch: vi.ts, en.ts, cn.ts, ar.ts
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
│   ├── chaugiang_food_reset_dev.sql# Xóa dữ liệu nghiệp vụ để reset môi trường dev
│   └── *_2026*.sql, Dump*.sql      # Bản sao lưu theo ngày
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

- Có 4 ngôn ngữ: tiếng Việt (`vi`), tiếng Anh (`en`), tiếng Trung (`cn`, trên URL là `zh`), tiếng Ả Rập (`ar`, giao diện RTL). Chọn bằng `?lang=vi|en|zh|ar`; lựa chọn được lưu trong `localStorage` với key `lang`.
- Khi thêm chữ hiển thị trên giao diện, thêm vào **cả 4 file** trong `chaugiangfood/src/locales/` và dùng `t('...')` thay vì viết cứng.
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

## Triển khai production

- **Không** bật profile `dev`. Đặt đủ `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET` (ngẫu nhiên, riêng cho production), `UPLOAD_DIR` và `APP_CV_STORAGE_DIR` (đặt ngoài thư mục mã nguồn, trên ổ lưu trữ bền vững và có sao lưu).
- Đặt `CORS_ALLOWED_ORIGIN` đúng domain frontend. Đặt `FORWARD_HEADERS_STRATEGY=framework` nếu chạy sau reverse proxy tin cậy.
- Build frontend với `VITE_SITE_URL=https://chaugiangfood.com`, rồi đưa thư mục `chaugiangfood/dist/` lên web server. Web server cần trả về `index.html` cho mọi route của Vue Router.
- Cấu hình reverse proxy chuyển `/api`, `/uploads` và `/sitemap.xml` về backend. Ví dụ Nginx: `location = /sitemap.xml { proxy_pass http://backend:8080; }`. Sau khi lên production, khai báo sitemap trong Google Search Console.
- Không dùng tài khoản trong dữ liệu mẫu cho production. Tạo tài khoản quản trị riêng, mật khẩu mạnh, chỉ cấp quyền cần thiết. Bật HTTPS và giới hạn quyền user MySQL.
- Mọi lần push và pull request đều được GitHub Actions (`.github/workflows/ci.yml`) build frontend và chạy test backend.

## Tài liệu liên quan

- [Hướng dẫn riêng cho frontend](chaugiangfood/README.md)
- [Cấu hình database chi tiết](database/backend.md)
- [Giải thích cấu trúc database](database/t_i_li_u_gi_i_th_ch_database_ch_u_giang_food.md)
- [Script tạo schema](database/chaugiang_food_schema.sql)
- [Dữ liệu mẫu](database/chaugiang_food_seed.sql)
- Liên hệ dev chính của dự án: 0347454707
