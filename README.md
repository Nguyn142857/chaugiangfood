# Châu Giang Food

Website giới thiệu và quản lý sản phẩm, dịch vụ, tin tức, tuyển dụng và liên hệ của Châu Giang Food.

## Công nghệ

- Frontend: Vue.js 3, TypeScript, Vite
- Backend: Java 25, Spring Boot 4, Spring Security, JWT
- Database: MySQL 8.0+
- Tài liệu API: Swagger/OpenAPI

## Cấu trúc dự án

```text
.
├── chaugiangfood/             # Mã nguồn Vue.js
│   ├── src/
│   │   ├── components/
│   │   │   ├── common/        # Thành phần dùng chung
│   │   │   └── layout/        # Header, footer, widget
│   │   ├── features/          # Mã giao diện nhóm theo tính năng
│   │   │   ├── about/
│   │   │   ├── admin/        # applications, categories, contacts, news,
│   │   │   │                 # overview, products, recruitments, shared, views
│   │   │   ├── certificates/
│   │   │   ├── contact/
│   │   │   ├── home/
│   │   │   ├── news/
│   │   │   ├── products/
│   │   │   └── recruitment/
│   │   ├── router/
│   │   ├── App.vue
│   │   └── main.ts
│   ├── public/
│   └── package.json
├── chaugiangfoodbackend/      # Mã nguồn Spring Boot
│   ├── src/main/java/com/example/chaugiangfoodbackend/
│   │   ├── module/            # Controller, DTO, service theo tính năng
│   │   ├── entity/
│   │   ├── repository/
│   │   ├── security/
│   │   └── config/
│   ├── src/main/resources/
│   └── pom.xml
├── database/
│   ├── chaugiang_food_database.sql
│   ├── chaugiang_food_database_dulieumau.sql
│   └── backend.md
└── README.md
```

## Yêu cầu môi trường

Cài đặt và xác nhận các công cụ sau:

- Node.js 20 trở lên và npm
- JDK 25
- MySQL 8.0 trở lên
- Maven không bắt buộc vì dự án có Maven Wrapper
- Git

Kiểm tra phiên bản:

```powershell
node --version
npm --version
java -version
mysql --version
```

## 1. Tải mã nguồn

```powershell
git clone https://github.com/Nguyn142857/chaugiangfood.git
cd chaugiangfood
```

Nếu máy chưa tải Git LFS cho tệp TIFF dung lượng lớn:

```powershell
git lfs install
git lfs pull
```

## 2. Tạo và nạp database

Database mặc định được cấu hình là `chaugiang_food`.

### Cách 1: Chạy bằng MySQL Workbench

1. Mở MySQL Workbench.
2. Kết nối tới MySQL Server.
3. Mở `database/chaugiang_food_database.sql`.
4. Thực thi toàn bộ file để tạo database và cấu trúc bảng.
5. Mở `database/chaugiang_food_database_dulieumau.sql`.
6. Thực thi file này để nạp dữ liệu mẫu.

### Cách 2: Chạy bằng MySQL CLI

```powershell
mysql -u root -p -e "source D:/chaugiangfood/database/chaugiang_food_database.sql"
mysql -u root -p -e "source D:/chaugiangfood/database/chaugiang_food_database_dulieumau.sql"
```

Thay `D:/chaugiangfood` bằng đường dẫn thực tế của thư mục dự án nếu máy của bạn lưu ở vị trí khác.

> `chaugiang_food_database.sql` chỉ tạo cấu trúc. `chaugiang_food_database_dulieumau.sql` bổ sung dữ liệu mẫu. Với database đã có dữ liệu, chỉ chạy lại khi muốn khởi tạo lại môi trường local.

## 3. Cấu hình backend

Backend đọc cấu hình qua biến môi trường trong PowerShell.

```powershell
$env:DB_USERNAME="root"
$env:DB_PASSWORD="mat_khau_mysql_cua_ban"
$env:JWT_SECRET="chuoi_ngau_nhien_it_nhat_32_byte"
$env:JWT_EXPIRATION_SECONDS="518400"
$env:CORS_ALLOWED_ORIGIN="http://localhost:5173"
$env:UPLOAD_DIR="D:/chaugiangfood/chaugiangfoodbackend/src/main/resources/static/uploads"
$env:GOOGLE_TRANSLATE_API_KEY="api_key_google_cloud"
```

Để bật dịch nội dung toàn trang, tạo API key trong Google Cloud, bật Cloud Translation API và cấu hình billing theo yêu cầu của Google. Giới hạn key chỉ dùng Cloud Translation API và giữ key ở backend; không đặt key trong frontend. Nếu chưa cấu hình key, chọn English/中文 sẽ hiện thông báo lỗi dịch.

Tạo JWT secret ngẫu nhiên trong PowerShell:

```powershell
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$env:JWT_SECRET=[Convert]::ToBase64String($bytes)
Write-Output $env:JWT_SECRET
```

Các biến này chỉ tồn tại trong cửa sổ PowerShell đang mở. Mỗi khi mở cửa sổ mới, cần đặt lại hoặc cấu hình trong môi trường hệ điều hành.

Cấu hình database mặc định:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/chaugiang_food?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8
spring.datasource.username=${DB_USERNAME:root}
spring.datasource.password=${DB_PASSWORD}
```

## 4. Chạy backend

Mở PowerShell từ thư mục gốc dự án:

```powershell
cd .\chaugiangfoodbackend
.\mvnw.cmd spring-boot:run
```

Hoặc chạy bằng Maven nếu đã cài Maven:

```powershell
mvn spring-boot:run
```

Backend mặc định chạy tại:

- API: `http://localhost:8080`
- Swagger UI: `http://localhost:8080/swagger-ui/index.html`
- OpenAPI JSON: `http://localhost:8080/v3/api-docs`

Nếu muốn chạy từ thư mục gốc bằng Maven Wrapper:

```powershell
.\chaugiangfoodbackend\mvnw.cmd -f .\chaugiangfoodbackend\pom.xml spring-boot:run
```

## 5. Chạy frontend

Mở cửa sổ PowerShell mới tại thư mục gốc:

```powershell
cd .\chaugiangfood
npm install
```

Tạo file `.env.local` trong thư mục `chaugiangfood`:

```text
VITE_API_BASE_URL=http://localhost:8080
```

Sau đó khởi động frontend:

```powershell
npm run dev
```

Mặc định mở tại `http://localhost:5173`.

Nếu chạy backend hoặc frontend ở domain/cổng khác, đổi `VITE_API_BASE_URL` và `CORS_ALLOWED_ORIGIN` cho khớp.

## 6. Build và kiểm tra

Kiểm tra frontend:

```powershell
cd .\chaugiangfood
npm run build
npm run preview
```

Kiểm tra backend:

```powershell
cd .\chaugiangfoodbackend
.\mvnw.cmd test
.\mvnw.cmd package
```

Sau khi build, backend có thể chạy bằng:

```powershell
java -jar .\target\chaugiangfoodbackend-0.0.1-SNAPSHOT.jar
```

## 7. API công khai

Backend cho phép truy cập công khai một số API:

- `GET /api/products`
- `GET /api/products/{id}`
- `GET /api/products/slug/{slug}`
- `GET /api/categories`
- `GET /api/news`
- `GET /api/news/{slug}`
- `GET /api/services`
- `GET /api/recruitments`
- `POST /api/contacts`
- `POST /api/recruitments/{id}/applications`
- `POST /api/translations` (dùng Cloud Translation API; giới hạn kích thước và lưu lượng)

API đăng nhập:

```http
POST http://localhost:8080/api/auth/login
Content-Type: application/json

{
  "email": "dia_chi_email_nguoi_quan_tri",
  "password": "mat_khau"
}
```

Sử dụng JWT trong header cho API cần xác thực:

```http
Authorization: Bearer <JWT_TOKEN>
```

## 8. Tài khoản quản trị

File dữ liệu mẫu có các tài khoản quản trị với các role `SUPER_ADMIN`, `ADMIN` và `EDITOR`.

- Không có mật khẩu dạng rõ trong database.
- Dữ liệu `password_hash` phải được tạo bằng BCrypt trước khi đăng nhập.
- Khi sử dụng dữ liệu mẫu, cập nhật `password_hash` cho tài khoản cần thiết bằng công cụ BCrypt hoặc tạo tài khoản qua luồng quản trị của hệ thống.
- Không sử dụng tài khoản mẫu với mật khẩu mặc định trên môi trường production.

## 9. Xử lý lỗi thường gặp

### `Access denied for user`

- Kiểm tra `DB_USERNAME` và `DB_PASSWORD`.
- Kiểm tra tài khoản MySQL đang truy cập được database `chaugiang_food`.

### `Unknown database 'chaugiang_food'`

- Chạy lại file `database/chaugiang_food_database.sql`.

### Backend không khởi động do JWT

- Đảm bảo `JWT_SECRET` đã được đặt và có độ dài tối thiểu hợp lệ.
- Mở lại cửa sổ PowerShell rồi đặt lại toàn bộ biến môi trường.

### Frontend không gọi được API

- Kiểm tra backend đang chạy tại cổng 8080.
- Kiểm tra file `chaugiangfood/.env.local`.
- Kiểm tra `CORS_ALLOWED_ORIGIN=http://localhost:5173`.

### Schema database không khớp Entity

- Kiểm tra đã nạp cả hai file SQL.
- `spring.jpa.hibernate.ddl-auto=validate` không tự tạo hoặc sửa bảng.
- So sánh thay đổi bằng migration hoặc cập nhật database có chủ đích.

## 10. Trang quản trị

Khởi động backend và frontend theo các bước trên, sau đó mở:

- Trang quản trị: `http://localhost:5173/admin`
- Đăng nhập bằng tài khoản có role `SUPER_ADMIN`, `ADMIN` hoặc `EDITOR` trong database.

Trang quản trị gồm:

- Tổng quan báo cáo sản phẩm, bài viết, vị trí tuyển dụng, hồ sơ và liên hệ; biểu đồ hoạt động 6 tháng.
- Tạo, sửa, tìm kiếm và lưu trữ sản phẩm/bài viết; quản lý trạng thái tuyển dụng.
- Xem hồ sơ ứng tuyển, tải CV, cập nhật trạng thái và ghi chú nội bộ.
- Xem liên hệ khách hàng, cập nhật trạng thái và ghi chú phản hồi.

CV ứng viên được lưu riêng tư ngoài thư mục static uploads; chỉ người dùng đã đăng nhập có quyền mới tải được. Mặc định file nằm trong thư mục tạm của hệ điều hành. Có thể đặt biến môi trường `APP_CV_STORAGE_DIR` để chỉ định vị trí lưu trữ khác.

## Tài liệu liên quan

<<<<<<< feat/update-language-switcher
- Cấu hình database chi tiết: [database/backend.md](database/backend.md)
- Giải thích cấu trúc database: [database/t_i_li_u_gi_i_th_ch_database_ch_u_giang_food.md](database/t_i_li_u_gi_i_th_ch_database_ch_u_giang_food.md)
=======
- [Hướng dẫn frontend](./chaugiangfood/README.md)
- [Giải thích schema database](./database/t_i_li_u_gi_i_th_ch_database_ch_u_giang_food.md)
- [Script schema](./database/chaugiang_food_schema.sql)
- [Dữ liệu mẫu](./database/chaugiang_food_seed.sql)
- [Dữ liệu mẫu2](./database/chaugiang_food_20261215_2.sql)
>>>>>>> local
