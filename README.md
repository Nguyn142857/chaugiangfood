# Châu Giang Food

Website full-stack giới thiệu doanh nghiệp và sản phẩm Châu Giang Food, đồng thời cung cấp khu vực quản trị nội dung. Repository gồm frontend Vue, backend Spring Boot và các script MySQL để khởi tạo dữ liệu.

## Mục lục

- [Tính năng](#tính-năng)
- [Công nghệ và yêu cầu](#công-nghệ-và-yêu-cầu)
- [Cấu trúc repository](#cấu-trúc-repository)
- [Chạy dự án trên Windows](#chạy-dự-án-trên-windows)
- [Cấu hình môi trường](#cấu-hình-môi-trường)
- [Các trang và API chính](#các-trang-và-api-chính)
- [Ngôn ngữ và nội dung](#ngôn-ngữ-và-nội-dung)
- [Kiểm tra và build](#kiểm-tra-và-build)
- [Xử lý sự cố](#xử-lý-sự-cố)
- [Ghi chú khi triển khai](#ghi-chú-khi-triển-khai)

## Tính năng

### Website công khai

- Trang chủ, giới thiệu doanh nghiệp, nhà máy, hồ sơ công ty và catalogue.
- Danh sách sản phẩm, lọc theo danh mục, tìm kiếm và trang chi tiết sản phẩm.
- Tin tức và sự kiện; trang chi tiết và bài viết đề xuất theo thể loại.
- Trang chứng nhận, dịch vụ, tuyển dụng và liên hệ.
- Form gửi yêu cầu liên hệ và form ứng tuyển, có hỗ trợ gửi CV.
- Giao diện đa ngôn ngữ: tiếng Việt, tiếng Anh, tiếng Trung và tiếng Ả Rập (RTL).
- SEO: tiêu đề/mô tả theo trang và ngôn ngữ, canonical, hreflang (`?lang=vi|zh|ar`), Open Graph, JSON-LD, `robots.txt`, `sitemap.xml` sinh từ database, trang 404.

### Khu vực quản trị

Trang quản trị tại `/admin` dùng để quản lý nội dung và dữ liệu website:

- Tổng quan báo cáo.
- Sản phẩm và danh mục sản phẩm.
- Tin tức, sự kiện và danh mục bài viết.
- Vị trí tuyển dụng và hồ sơ ứng viên.
- Yêu cầu liên hệ.
- Tải ảnh nội dung và xem/tải CV ứng viên theo quyền được cấp.

## Công nghệ và yêu cầu

| Thành phần | Công nghệ |
|---|---|
| Frontend | Vue 3, TypeScript, Vite 8, Vue Router, Vue I18n |
| Giao diện | Bootstrap, CSS/Sass |
| Backend | Java 25, Spring Boot 4.2, Spring MVC, Spring Data JPA |
| Bảo mật | Spring Security, JWT, BCrypt |
| Database | MySQL 8.0.19 trở lên |
| Tài liệu API | Springdoc OpenAPI / Swagger UI |

Cài các công cụ sau trước khi chạy dự án:

- Node.js `^20.19.0` hoặc `>=22.12.0` và npm.
- JDK 25.
- MySQL 8.0.19 trở lên.
- Git.

Backend đã có Maven Wrapper (`mvnw` / `mvnw.cmd`), không bắt buộc cài Maven riêng.

Kiểm tra phiên bản trong PowerShell:

```powershell
node --version
npm --version
java -version
mysql --version
```

Một số ảnh TIFF lớn được quản lý bằng Git LFS. Nếu clone về mà các ảnh đó không mở được:

```powershell
git lfs install
git lfs pull
```

## Cấu trúc repository

```text
.
├── chaugiangfood/                 # Frontend Vue
│   ├── public/                    # Tài nguyên phục vụ trực tiếp
│   ├── src/
│   │   ├── components/
│   │   │   ├── common/            # Component dùng chung
│   │   │   └── layout/            # Header, footer, điều hướng
│   │   ├── features/              # Mã nguồn theo nhóm tính năng
│   │   │   ├── about/
│   │   │   ├── admin/
│   │   │   ├── certificates/
│   │   │   ├── contact/
│   │   │   ├── home/
│   │   │   ├── news/
│   │   │   ├── products/
│   │   │   ├── recruitment/
│   │   │   └── Services/
│   │   ├── locales/               # Bản dịch vi, en, cn
│   │   ├── router/                # Định nghĩa các route
│   │   ├── i18n.ts                # Khởi tạo Vue I18n
│   │   ├── App.vue
│   │   └── main.ts
│   ├── package.json
│   └── README.md                  # Hướng dẫn riêng cho frontend
├── chaugiangfoodbackend/          # Backend Spring Boot
│   ├── src/main/java/com/example/chaugiangfoodbackend/
│   │   ├── common/
│   │   ├── config/
│   │   ├── entity/
│   │   ├── module/                # admin, auth, product, news, ...
│   │   ├── repository/
│   │   └── security/
│   ├── src/main/resources/
│   │   └── application.properties
│   ├── mvnw.cmd
│   └── pom.xml
├── database/
│   ├── chaugiang_food_schema.sql  # Tạo lại schema database
│   ├── chaugiang_food_seed.sql    # Dữ liệu mẫu
│   ├── chaugiang_food_reset_dev.sql
│   └── *.sql                     # Các bản dump theo ngày
└── README.md
```

## Chạy dự án trên Windows

- Node.js 20 trở lên và npm
- JDK 25
- MySQL 8.0 trở lên
- Maven không bắt buộc vì dự án có Maven Wrapper
- Git
- node -e "const b = require('bcryptjs'); console.log(b.hashSync('MatKhauMoi123', 12));"
- npx --yes bcryptjs-cli hash MatKhauMoi123 -r 12

Kiểm tra phiên bản:

```powershell
node --version
npm --version
java -version
mysql --version
```

### 1. Lấy mã nguồn

```powershell
git clone https://github.com/Nguyn142857/chaugiangfood.git
Set-Location .\chaugiangfood
```

### 2. Khởi tạo database local

1. Khởi động MySQL Server.
2. Mở MySQL Workbench và kết nối tới server local.
3. Mở, chạy `database/chaugiang_food_schema.sql`.
4. Mở, chạy `database/chaugiang_food_seed.sql` để nạp dữ liệu mẫu.

**Cảnh báo:** `chaugiang_food_schema.sql` có lệnh `DROP DATABASE IF EXISTS chaugiang_food` trước khi tạo schema. Chỉ chạy trên database local mới hoặc sau khi đã sao lưu; chạy lại sẽ xóa database hiện tại.

Có thể chạy bằng MySQL CLI. Mở terminal từ thư mục repository:

```powershell
mysql -u root -p
```

Sau khi đăng nhập vào dấu nhắc MySQL, dùng đường dẫn tuyệt đối của repository (đổi `D:/duong-dan/chaugiangfood` cho đúng máy của bạn):

```sql
SOURCE D:/duong-dan/chaugiangfood/database/chaugiang_food_schema.sql;
SOURCE D:/duong-dan/chaugiangfood/database/chaugiang_food_seed.sql;
```

Ghi chú về các file SQL:

- `chaugiang_food_schema.sql`: tạo database và bảng; thao tác phá hủy dữ liệu cũ như cảnh báo ở trên.
- `chaugiang_food_seed.sql`: dữ liệu mẫu; chạy sau schema.
- `chaugiang_food_reset_dev.sql`: xóa dữ liệu nghiệp vụ để reset môi trường phát triển. Không chạy trên production.
- Các file `.sql` có tên kèm ngày là bản dump/snapshot; chỉ dùng khi chủ đích khôi phục bản dữ liệu tương ứng, không chạy cùng quy trình khởi tạo mới.

### 3. Cấu hình và chạy backend

Mở **cửa sổ PowerShell thứ nhất**:

```powershell
Set-Location .\chaugiangfoodbackend

# Profile dev: bật Swagger, dùng thư mục ảnh mẫu trong mã nguồn. KHÔNG dùng trên production.
$env:SPRING_PROFILES_ACTIVE = "dev"
$env:DB_USERNAME = "root"
$env:DB_PASSWORD = "mat_khau_MySQL_cua_ban"
$env:CORS_ALLOWED_ORIGIN = "http://localhost:5173"

$bytes = New-Object byte[] 32
$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
$rng.GetBytes($bytes)
$env:JWT_SECRET = [Convert]::ToBase64String($bytes)
$rng.Dispose()

$dataRoot = Join-Path $env:LOCALAPPDATA "ChauGiangFood"
$env:UPLOAD_DIR = Join-Path $dataRoot "uploads"
$env:APP_CV_STORAGE_DIR = Join-Path $dataRoot "private-cvs"
New-Item -ItemType Directory -Force -Path $env:UPLOAD_DIR, $env:APP_CV_STORAGE_DIR | Out-Null

.\mvnw.cmd spring-boot:run
```

Giữ cửa sổ này mở khi sử dụng frontend. Backend mặc định chạy tại:

- API: `http://localhost:8080`
- Swagger UI (chỉ khi chạy profile `dev`): `http://localhost:8080/swagger-ui/index.html`
- OpenAPI JSON: `http://localhost:8080/v3/api-docs`

Các biến `$env:...` chỉ tồn tại trong cửa sổ PowerShell hiện tại. Nếu mở cửa sổ mới hoặc khởi động lại backend, hãy thiết lập lại biến môi trường.

### 4. Cài đặt và chạy frontend

Mở **cửa sổ PowerShell thứ hai** từ thư mục gốc repository:

```powershell
Set-Location .\chaugiangfood
npm ci
npm run dev
```

Mở website tại `http://localhost:5173`.

Vite đã proxy các request `/api` và `/uploads` tới `http://localhost:8080`, vì vậy cấu hình local mặc định không cần `.env.local`.

Nếu backend chạy ở địa chỉ khác, tạo `chaugiangfood/.env.local`:

```text
VITE_API_BASE_URL=http://localhost:8080
```

Sau khi đổi file môi trường Vite, khởi động lại dev server. Khi frontend gọi backend khác origin, cấu hình `CORS_ALLOWED_ORIGIN` trên backend phải khớp chính xác với origin của frontend.

## Cấu hình môi trường

| Biến | Dùng ở | Mục đích |
|---|---|---|
| `DB_USERNAME` | Backend | Tên user MySQL |
| `DB_PASSWORD` | Backend | Mật khẩu MySQL |
| `JWT_SECRET` | Backend | Secret ký JWT; đặt giá trị ngẫu nhiên riêng |
| `SPRING_PROFILES_ACTIVE` | Backend | Đặt `dev` khi chạy local; để trống trên production |
| `DB_URL` | Backend | JDBC URL; mặc định MySQL `localhost:3306/chaugiang_food` |
| `JWT_EXPIRATION_SECONDS` | Backend | Thời hạn token; mặc định `28800` giây (8 giờ) |
| `SWAGGER_ENABLED` | Backend | Bật Swagger; mặc định `false` (profile `dev`: `true`) |
| `FORWARD_HEADERS_STRATEGY` | Backend | Đặt `framework` khi chạy sau reverse proxy tin cậy để rate limit lấy đúng IP người dùng |
| `RATE_LIMIT_*_MAX`, `RATE_LIMIT_*_WINDOW` | Backend | Giới hạn theo IP cho `LOGIN` (10 lần/15 phút), `CONTACT` và `APPLICATION` (5 lần/10 phút) |
| `CORS_ALLOWED_ORIGIN` | Backend | Origin được phép gọi API; local mặc định `http://localhost:5173` |
| `UPLOAD_DIR` | Backend | Thư mục lưu ảnh upload; ảnh được phục vụ qua `/uploads/**` |
| `APP_CV_STORAGE_DIR` | Backend | Thư mục riêng tư lưu CV; mặc định ở thư mục temp của hệ điều hành |
| `GOOGLE_TRANSLATE_API_KEY` | Backend | API key Google Cloud Translation; tùy chọn |
| `SITE_URL` | Backend | Domain công khai dùng trong `sitemap.xml`; mặc định `https://chaugiangfood.com` |
| `VITE_API_BASE_URL` | Frontend | Base URL API; để trống dùng Vite proxy ở môi trường local |
| `VITE_SITE_URL` | Frontend | Domain công khai dùng cho canonical/hreflang/og:url; để trống thì lấy domain hiện tại |

`application.properties` **không có giá trị mặc định** cho `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET` và `UPLOAD_DIR`: thiếu biến nào thì backend dừng ngay khi khởi động. Giá trị tiện cho máy local nằm trong `application-dev.properties` và chỉ áp dụng khi bật profile `dev`. Hãy tự đặt mật khẩu database và `JWT_SECRET` trong môi trường của bạn; không dùng giá trị mặc định khi triển khai thật. Không đưa API key, mật khẩu hoặc secret vào mã frontend hay commit lên Git. Các biến bắt đầu bằng `VITE_` được đưa vào bundle frontend và không được xem là bí mật.

Nếu không cấu hình `GOOGLE_TRANSLATE_API_KEY`, các tính năng gọi API dịch nội dung bằng Google Cloud Translation sẽ không hoạt động.

## Các trang và API chính

### Đường dẫn frontend

| Đường dẫn | Nội dung |
|---|---|
| `/` | Trang chủ |
| `/about` | Giới thiệu |
| `/who-we-are` | Chúng tôi là ai |
| `/our-factory` | Nhà máy |
| `/company-profile` | Hồ sơ công ty |
| `/catalog` | Catalogue |
| `/products` | Danh sách sản phẩm (`/products2` tự chuyển về đây) |
| `/products/:slug` | Chi tiết sản phẩm (`/products2/:slug` tự chuyển về đây) |
| `/certificate` | Chứng nhận |
| `/service/beverage-products-development` | Phát triển sản phẩm đồ uống |
| `/service/beverage-packaging-design` | Thiết kế bao bì |
| `/service/beverage-private-label` | Private label |
| `/home/blog` | Tin tức và sự kiện |
| `/home/blog/:category/:slug` | Chi tiết bài viết |
| `/contact` | Liên hệ |
| `/recruitment` | Tuyển dụng |
| `/admin` | Khu vực quản trị |

### API công khai thường dùng

| Method | Endpoint | Mô tả |
|---|---|---|
| `GET` | `/api/products` | Danh sách sản phẩm; hỗ trợ `keyword`, `status`, `featured`, `categoryId`, `page`, `size`, `direction` |
| `GET` | `/api/products/{id}` | Lấy sản phẩm theo ID |
| `GET` | `/api/products/slug/{slug}` | Lấy sản phẩm theo slug |
| `GET` | `/api/categories` | Danh mục sản phẩm đang hoạt động |
| `GET` | `/api/news?type=NEWS&page=0&size=10` | Danh sách tin tức hoặc sự kiện (`type=EVENT`) |
| `GET` | `/api/news/{slug}` | Chi tiết bài viết đã xuất bản |
| `GET` | `/api/services` | Danh sách dịch vụ |
| `GET` | `/api/recruitments` | Vị trí đang tuyển |
| `POST` | `/api/contacts` | Gửi yêu cầu liên hệ |
| `POST` | `/api/recruitments/{id}/applications` | Gửi hồ sơ ứng tuyển; hỗ trợ JSON hoặc multipart có trường `cv` |
| `POST` | `/api/translations` | Gọi dịch nội dung qua Google Cloud Translation |
| `POST` | `/api/auth/login` | Đăng nhập và nhận JWT |

Các API quản trị nằm dưới `/api/admin`, bao gồm báo cáo, upload ảnh, quản lý danh mục, tin tức, tuyển dụng, hồ sơ ứng viên và liên hệ. Ngoại trừ các API được cấu hình công khai ở backend, request tới `/api/**` cần JWT với quyền phù hợp. Gửi token theo header:

```http
Authorization: Bearer <JWT_TOKEN>
```

Tài liệu Swagger là nguồn tham khảo chính xác cho request/response và các query parameter của từng endpoint. Backend cho phép upload một file tối đa 10 MB và tổng multipart request tối đa 20 MB theo cấu hình hiện tại.

## Ngôn ngữ và nội dung

- Các locale hiện có: `vi`, `en`, `cn`, `sa` (tiếng Ả Rập). Trên URL dùng mã chuẩn `?lang=vi|en|zh|ar`.
- Tiêu đề và mô tả SEO từng trang nằm trong `chaugiangfood/src/seo/content.ts`.
- Locale được khởi tạo trong `chaugiangfood/src/i18n.ts`; lựa chọn ngôn ngữ được lưu trong `localStorage` với key `lang`.
- Thêm hoặc chỉnh nội dung giao diện trong cả bốn file `chaugiangfood/src/locales/vi.ts`, `en.ts`, `cn.ts`, `sa.ts`.
- Dùng `useI18n()` và `t('...')` trong component thay vì hard-code chữ hiển thị.
- Nội dung sản phẩm, tin tức và một số dữ liệu khác lấy từ backend; bản dịch locale giao diện không tự dịch nội dung database.

## Kiểm tra và build

### Frontend

Chạy tại `chaugiangfood/`:

```powershell
npm run build
npm run preview
```

`npm run build` chạy kiểm tra TypeScript bằng `vue-tsc` trước khi build Vite. Dev server dùng `npm run dev`. Các script frontend hiện có không khai báo riêng lệnh lint hoặc test.

### Backend

Chạy tại `chaugiangfoodbackend/`:

```powershell
.\mvnw.cmd test
.\mvnw.cmd package
```

JAR sau khi package nằm trong `target/`. Cần cấu hình database và các biến môi trường cần thiết trước khi chạy ứng dụng.

## Xử lý sự cố

### Backend báo không kết nối được MySQL

- Kiểm tra MySQL Server đang chạy và lắng nghe ở cổng `3306`.
- Kiểm tra `DB_USERNAME`, `DB_PASSWORD` và database `chaugiang_food`.
- Kiểm tra đã chạy schema trên database local mới.

### `Unknown database` hoặc lỗi thiếu bảng

Chạy `chaugiang_food_schema.sql`, sau đó `chaugiang_food_seed.sql`. Lưu ý schema sẽ drop và tạo lại database; không chạy trên dữ liệu cần giữ.

### Lỗi Hibernate schema validation

Backend đang dùng `spring.jpa.hibernate.ddl-auto=validate`: Hibernate chỉ kiểm tra cấu trúc database, không tự tạo hoặc migrate bảng. Đối chiếu schema SQL với entity thay vì kỳ vọng ứng dụng tự sửa database.

### Frontend không tải được dữ liệu

- Đảm bảo backend đang chạy tại `http://localhost:8080`.
- Nếu dùng Vite proxy mặc định, không cần đặt `VITE_API_BASE_URL`.
- Nếu đặt `VITE_API_BASE_URL`, kiểm tra URL và cấu hình CORS.
- Mở Swagger UI để kiểm tra endpoint và dữ liệu mẫu.

### Ảnh upload hoặc CV không truy cập được

- Kiểm tra `UPLOAD_DIR` tồn tại và backend có quyền ghi.
- URL ảnh upload được phục vụ qua `/uploads/...`.
- CV được lưu riêng trong `APP_CV_STORAGE_DIR` và tải qua API có xác thực; không được public như ảnh.

### Lỗi Java hoặc Maven

Kiểm tra `java -version` trả về JDK 25 và chạy Maven Wrapper từ thư mục `chaugiangfoodbackend`.

## Ghi chú khi triển khai

- Chạy `npm run build` (đặt `VITE_SITE_URL=https://chaugiangfood.com`) và triển khai nội dung `chaugiangfood/dist/` lên static hosting. Hosting cần hỗ trợ history fallback về `index.html` cho các route Vue Router.
- Cấu hình reverse proxy chuyển `/sitemap.xml` (cùng `/api` và `/uploads`) về backend, ví dụ Nginx: `location = /sitemap.xml { proxy_pass http://backend:8080; }`. Sau khi lên production, khai báo sitemap trong Google Search Console.
- Repository có GitHub Actions (`.github/workflows/ci.yml`): build frontend và chạy test backend với MySQL cho mỗi push/PR.
- `npm run preview` chỉ để kiểm tra bản build local, không thay thế web server production.
- Đặt `VITE_API_BASE_URL` phù hợp trước khi build frontend; cấu hình backend CORS theo đúng domain frontend.
- Không bật profile `dev` trên production. Bắt buộc đặt `DB_USERNAME`, `DB_PASSWORD`, `JWT_SECRET`, `UPLOAD_DIR` (ngoài thư mục mã nguồn). Secret JWT cũ từng nằm trong Git, không được dùng lại.
- Ảnh mới thêm vào `src/assets` hoặc `public` nên chạy `npm run optimize:images` (trong `chaugiangfood/`) trước khi commit.
- Dùng secret JWT và thông tin database riêng cho production; giới hạn quyền database, bật HTTPS và không commit secrets.
- Dùng ổ lưu trữ bền vững cho ảnh upload và CV; thiết lập backup database và file.
- Không sử dụng dữ liệu mẫu hoặc tài khoản seed làm tài khoản production. Tạo/đặt mật khẩu quản trị an toàn và chỉ cấp quyền cần thiết.

## Tài liệu liên quan

- [Cấu hình database chi tiết](database/backend.md)
- [Giải thích cấu trúc database](database/t_i_li_u_gi_i_th_ch_database_ch_u_giang_food.md)
- [Hướng dẫn frontend](./chaugiangfood/README.md)
- [Script schema](./database/chau_giang_food_schema.sql)
- [Dữ liệu mẫu](./database/chau_giang_food_seed.sql)
- [Dữ liệu mẫu 2](./database/chau_giang_food_20261215_2.sql)
- Số liên hệ của dev chính dự án: 0347454707 (gặp trực tiếp nếu muốn)
