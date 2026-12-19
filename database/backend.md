# Kiến trúc Backend – Châu Giang Food

## 1. Tổng quan dự án

Dự án Châu Giang Food sử dụng kiến trúc:

- **Backend:** Java 21 + Spring Boot 3
- **ORM:** Spring Data JPA + Hibernate
- **Database:** MySQL 8
- **Bảo mật:** Spring Security + JWT
- **Validation:** Jakarta Validation
- **Mapping:** MapStruct
- **API documentation:** Springdoc OpenAPI
- **Database migration:** Flyway
- **Frontend:** Vue 3 + Vite
- **UI:** Bootstrap 5
- **HTTP Client:** Axios
- **State Management:** Pinia

Nên tổ chức backend theo module nghiệp vụ, mỗi module có các lớp Controller, Service, Repository, Entity và DTO riêng. Cách tổ chức này giúp dễ bảo trì, mở rộng và kiểm thử.

> Lưu ý: JDK 21 là lựa chọn mục tiêu ổn định cho Spring Boot 3. Nếu dự án đã chọn JDK khác, cần kiểm tra phiên bản Spring Boot và các thư viện tương thích trước khi đổi.

## 2. Cấu trúc tổng thể

```text
chaugiang-website/
├── chaugiangbackend/
│   ├── pom.xml
│   ├── mvnw
│   ├── mvnw.cmd
│   ├── .gitignore
│   └── src/
│       ├── main/
│       │   ├── java/
│       │   │   └── com/
│       │   │       └── chaugiang/
│       │   │           └── food/
│       │   │               ├── ChauGiangFoodApplication.java
│       │   │               ├── config/
│       │   │               │   ├── CorsConfig.java
│       │   │               │   ├── SecurityConfig.java
│       │   │               │   └── JpaConfig.java
│       │   │               ├── common/
│       │   │               │   ├── ApiResponse.java
│       │   │               │   ├── PageResponse.java
│       │   │               │   └── BaseEntity.java
│       │   │               ├── security/
│       │   │               │   ├── JwtAuthenticationFilter.java
│       │   │               │   ├── JwtTokenProvider.java
│       │   │               │   └── CustomUserDetailsService.java
│       │   │               ├── exception/
│       │   │               │   ├── GlobalExceptionHandler.java
│       │   │               │   ├── ResourceNotFoundException.java
│       │   │               │   ├── BadRequestException.java
│       │   │               │   └── UnauthorizedException.java
│       │   │               ├── mapper/
│       │   │               │   ├── ProductMapper.java
│       │   │               │   ├── CategoryMapper.java
│       │   │               │   └── NewsMapper.java
│       │   │               ├── module/
│       │   │               │   ├── auth/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── dto/
│       │   │               │   │   └── repository/
│       │   │               │   ├── user/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   ├── product/
│       │   │               │   │   ├── controller/
│       │   │               │   │   │   └── ProductController.java
│       │   │               │   │   ├── service/
│       │   │               │   │   │   ├── ProductService.java
│       │   │               │   │   │   └── ProductServiceImpl.java
│       │   │               │   │   ├── repository/
│       │   │               │   │   │   └── ProductRepository.java
│       │   │               │   │   ├── entity/
│       │   │               │   │   │   ├── Product.java
│       │   │               │   │   │   └── ProductStatus.java
│       │   │               │   │   └── dto/
│       │   │               │   │       ├── ProductRequest.java
│       │   │               │   │       ├── ProductResponse.java
│       │   │               │   │       └── ProductSearchRequest.java
│       │   │               │   ├── category/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   ├── product_image/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   ├── service/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   ├── news/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   ├── recruitment/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   ├── contact/
│       │   │               │   │   ├── controller/
│       │   │               │   │   ├── service/
│       │   │               │   │   ├── repository/
│       │   │               │   │   ├── entity/
│       │   │               │   │   └── dto/
│       │   │               │   └── site_content/
│       │   │               │       ├── controller/
│       │   │               │       ├── service/
│       │   │               │       ├── repository/
│       │   │               │       ├── entity/
│       │   │               │       └── dto/
│       │   │               └── storage/
│       │   │                   ├── FileStorageService.java
│       │   │                   └── ImageStorageService.java
│       │   └── resources/
│       │       ├── application.properties
│       │       ├── application-dev.properties
│       │       ├── application-prod.properties
│       │       └── db/
│       │           └── migration/
│       │               ├── V1__create_users.sql
│       │               ├── V2__create_products.sql
│       │               └── V3__create_categories.sql
│       └── test/
│           └── java/
│               └── com/chaugiang/food/
│
└── chaugiangfrontend/
    ├── package.json
    ├── vite.config.js
    ├── public/
    └── src/
        ├── assets/
        ├── components/
        ├── layouts/
        ├── router/
        ├── services/
        ├── stores/
        ├── views/
        │   ├── client/
        │   └── admin/
        └── main.js
```

Các thư mục module chỉ cần tạo khi bắt đầu triển khai module tương ứng; không cần tạo hàng loạt thư mục rỗng ngay từ đầu.

## 3. Vai trò các tầng

| Thành phần | Trách nhiệm |
|---|---|
| Controller | Nhận HTTP request, gọi Service, trả HTTP response |
| DTO | Quy định dữ liệu request/response, tránh trả Entity trực tiếp |
| Entity | Ánh xạ đối tượng Java với bảng database |
| Repository | Truy vấn và thao tác dữ liệu |
| Service | Xử lý nghiệp vụ và điều phối các thao tác |
| Mapper | Chuyển đổi Entity và DTO |
| Config | Cấu hình CORS, bảo mật, JPA và ứng dụng |
| Security | Xác thực và phân quyền |
| Exception | Xử lý lỗi tập trung |
| Storage | Lưu trữ và quản lý file, hình ảnh |

## 4. Các module nghiệp vụ

| Module | Chức năng |
|---|---|
| `auth` | Đăng nhập, đăng xuất, cấp và xác minh JWT |
| `user` | Quản lý tài khoản quản trị |
| `product` | CRUD sản phẩm, tìm kiếm, lọc, phân trang |
| `category` | Quản lý danh mục sản phẩm |
| `product_image` | Quản lý nhiều hình ảnh của sản phẩm |
| `service` | Quản lý dịch vụ |
| `news` | Quản lý tin tức và danh mục tin |
| `recruitment` | Quản lý tin tuyển dụng và hồ sơ ứng tuyển |
| `contact` | Tiếp nhận và quản lý yêu cầu liên hệ |
| `site_content` | Quản lý banner và nội dung trang |
| `storage` | Upload, lưu trữ và xóa file |

Tên và phạm vi module cần được đối chiếu với các bảng thực tế trong database trước khi triển khai. Không tạo Entity cho bảng chưa tồn tại hoặc chưa có thiết kế.

## 5. Luồng xử lý API

Ví dụ Vue.js gọi API lấy danh sách sản phẩm:

```text
Vue.js
   |
   | GET /api/products
   v
ProductController
   |
   v
ProductService
   |
   v
ProductRepository
   |
   v
MySQL: products
```

Repository truy vấn database, Service áp dụng nghiệp vụ và chuyển dữ liệu qua DTO/Mapper, Controller trả response cho frontend.

## 6. API dự kiến

| Method | Endpoint | Chức năng |
|---|---|---|
| GET | `/api/products` | Lấy danh sách sản phẩm |
| GET | `/api/products/{id}` | Lấy chi tiết sản phẩm |
| GET | `/api/products/slug/{slug}` | Lấy chi tiết sản phẩm theo slug |
| POST | `/api/products` | Tạo sản phẩm |
| PUT | `/api/products/{id}` | Cập nhật sản phẩm |
| DELETE | `/api/products/{id}` | Xóa mềm sản phẩm |
| GET | `/api/categories` | Lấy danh sách danh mục |
| GET | `/api/news` | Lấy danh sách tin tức |
| GET | `/api/news/{slug}` | Lấy chi tiết tin tức theo slug |
| GET | `/api/services` | Lấy danh sách dịch vụ |
| POST | `/api/contacts` | Gửi yêu cầu liên hệ |
| GET | `/api/recruitments` | Lấy danh sách tuyển dụng |
| POST | `/api/recruitments/{id}/applications` | Gửi hồ sơ ứng tuyển |
| POST | `/api/auth/login` | Đăng nhập, nhận JWT |

Danh sách sản phẩm hỗ trợ `keyword`, `status`, `featured`, `categoryId`, `page`, `size`; kết quả công khai chỉ bao gồm sản phẩm `ACTIVE`. Các API đọc nội dung và gửi liên hệ/ứng tuyển là công khai; thao tác API quản trị yêu cầu JWT của tài khoản có vai trò `SUPER_ADMIN`, `ADMIN` hoặc `EDITOR`. Tài khoản quản trị đầu tiên cần được tạo riêng với mật khẩu BCrypt, không dùng mật khẩu thuần trong SQL.

Các API quản trị cần được xác thực và phân quyền. API công khai chỉ nên cho phép những thao tác cần thiết.

## 7. Công nghệ đề xuất

| Thành phần | Công nghệ |
|---|---|
| Backend | Java 21, Spring Boot 3 |
| ORM | Spring Data JPA, Hibernate |
| Database | MySQL 8 |
| Security | Spring Security, JWT |
| Validation | Jakarta Validation |
| Mapping | MapStruct |
| API docs | Springdoc OpenAPI |
| Migration | Flyway |
| Frontend | Vue 3, Vite |
| UI | Bootstrap 5 |
| HTTP Client | Axios |
| State | Pinia |

## 8. Cấu hình database

Ví dụ `application.properties`:

```properties
spring.application.name=chaugiangfoodbackend

spring.datasource.url=jdbc:mysql://localhost:3306/chaugiang_food?useSSL=false&serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8
spring.datasource.username=${DB_USERNAME:root}
spring.datasource.password=${DB_PASSWORD}
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver

spring.jpa.hibernate.ddl-auto=validate
spring.jpa.show-sql=true
spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.MySQLDialect
app.jwt.secret=${JWT_SECRET}
app.jwt.expiration-seconds=${JWT_EXPIRATION_SECONDS:518400}
app.cors.allowed-origin=${CORS_ALLOWED_ORIGIN:http://localhost:5173}

server.port=8080
```

Đặt biến môi trường trong PowerShell trước khi chạy ứng dụng:

```powershell
$env:DB_USERNAME="root"
$env:DB_PASSWORD="your_mysql_password"
$env:JWT_SECRET="replace-with-a-random-secret-at-least-32-bytes"
```

Không commit mật khẩu database thật lên Git. Có thể sử dụng biến môi trường hoặc file cấu hình local được thêm vào `.gitignore`.
JWT secret phải có tối thiểu 32 bytes; thay secret khi triển khai thật và giới hạn CORS theo đúng domain frontend.

`ddl-auto=validate` chỉ kiểm tra schema hiện có có tương thích với Entity hay không; nó không tự tạo hoặc cập nhật bảng. SQL/Flyway nên là nguồn quản lý schema có chủ đích.

## 9. Lưu ý khi ánh xạ bảng products

Bảng `products` trong `chaugiang_food_schema.sql` có nội dung tiếng Việt, Anh và Trung:

- Định danh: `id`, `sku`, `slug`.
- Nội dung đa ngôn ngữ: tên, mô tả ngắn, mô tả dài, nguyên liệu, quy cách đóng gói, xuất xứ, địa điểm bán và điểm nổi bật.
- Thông tin sản phẩm: nhà sản xuất, nguyên liệu, thể tích, quy cách đóng gói, chứng nhận, xuất xứ, hạn sử dụng.
- Bán hàng: địa điểm bán, điểm nổi bật, điều khoản thanh toán, MOQ.
- Hình ảnh: `thumbnail_url`.
- Trạng thái: `is_featured`, `status`.
- Kiểm soát dữ liệu: `created_by`, `updated_by`, `created_at`, `updated_at`, `deleted_at`.

Không có cột giá hoặc tồn kho trong schema này. Backend ánh xạ các cột nội dung đã thiết kế và nhận/trả các biến thể ngôn ngữ tương ứng qua DTO. Các ánh xạ Java quan trọng:

| MySQL | Java đề xuất |
|---|---|
| `BIGINT UNSIGNED` | `Long` nếu ID không vượt `Long.MAX_VALUE` |
| `VARCHAR`, `TEXT`, `LONGTEXT` | `String` |
| `DECIMAL(15,2)` | `BigDecimal` |
| `INT UNSIGNED` | `Long` hoặc `Integer` nếu giới hạn miền giá trị được bảo đảm |
| `BOOLEAN` | `Boolean` |
| `ENUM` | Java `enum` với `@Enumerated(EnumType.STRING)` |
| `DATETIME` | `LocalDateTime` |

Lưu ý kỹ thuật:

1. MySQL `BIGINT UNSIGNED` có miền giá trị lớn hơn Java `Long`; cần bảo đảm ID không vượt giới hạn `Long.MAX_VALUE`.
2. `INT UNSIGNED` có thể vượt giới hạn `Integer`; dùng `Long` nếu nghiệp vụ cần hỗ trợ toàn bộ miền giá trị.
3. `created_by` và `updated_by` là khóa ngoại tới `users(id)`. Có thể ánh xạ bằng `Long` trước, sau đó chuyển sang quan hệ `@ManyToOne` khi Entity `User` đã sẵn sàng.
4. `deleted_at` biểu diễn xóa mềm. Service cần lọc bản ghi chưa bị xóa; không nên dùng `DELETE` vật lý nếu nghiệp vụ yêu cầu giữ dữ liệu.
5. `FULLTEXT INDEX`, `CHECK`, `UNSIGNED`, `ENUM` và các khóa ngoại là đặc điểm MySQL. Cần kiểm tra schema thực tế khi bật Hibernate `validate`.
6. `@Column(columnDefinition = ...)` không tự bảo đảm mọi đặc tính database được Hibernate validate chính xác; cần kiểm tra khi chạy ứng dụng.

## 10. Trình tự triển khai

1. Khởi tạo project Spring Boot và xác nhận `pom.xml`.
2. Cấu hình kết nối MySQL.
3. Tạo Entity theo database hiện có.
4. Tạo Repository và kiểm tra truy vấn.
5. Tạo DTO và Mapper.
6. Viết Service xử lý nghiệp vụ.
7. Viết Controller và REST API.
8. Kiểm thử API bằng Postman.
9. Xây dựng Security, JWT và phân quyền.
10. Kết nối Vue.js bằng Axios.

## 11. Thứ tự ưu tiên triển khai thực tế

Nên bắt đầu với module `product` vì đây là chức năng cốt lõi của website:

```text
product/
├── controller/
│   └── ProductController.java
├── service/
│   ├── ProductService.java
│   └── ProductServiceImpl.java
├── repository/
│   └── ProductRepository.java
├── entity/
│   ├── Product.java
│   └── ProductStatus.java
└── dto/
    ├── ProductRequest.java
    ├── ProductResponse.java
    └── ProductSearchRequest.java
```

Sau khi luồng sản phẩm hoạt động hoàn chỉnh, triển khai tiếp `category`, `product_image`, `news`, `service`, `contact` và các module quản trị.

---
**Tài liệu này là cấu trúc kiến trúc đề xuất.** Cần đối chiếu với schema SQL thực tế và các chức năng đã chốt trước khi tạo toàn bộ class, endpoint hoặc migration.