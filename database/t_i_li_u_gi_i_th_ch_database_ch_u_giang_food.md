# Tài liệu giải thích Database – Châu Giang Food

> **Phiên bản:** 1.0  
> **Database:** `chaugiang_food`  
> **Hệ quản trị:** MySQL 8.0+  
> **Backend:** Java Spring Boot  
> **Frontend:** Vue.js 3  
> **ORM dự kiến:** Spring Data JPA / Hibernate

---

## 1. Tổng quan hệ thống

Database `chaugiang_food` phục vụ website doanh nghiệp Châu Giang Food, gồm hai khu vực:

### 1.1. Web Public

Khu vực dành cho khách truy cập website:

- Trang chủ.
- Giới thiệu doanh nghiệp.
- Danh sách và chi tiết sản phẩm.
- Danh sách và chi tiết dịch vụ.
- Tin tức và sự kiện.
- Liên hệ.
- Tuyển dụng và gửi hồ sơ ứng tuyển.
- Tìm kiếm sản phẩm, tin tức.
- Hiển thị nội dung tiếng Việt và tiếng Anh.

### 1.2. Web Manager

Khu vực quản trị nội bộ:

- Đăng nhập và quản lý tài khoản quản trị.
- Phân quyền người dùng.
- Quản lý sản phẩm và danh mục sản phẩm.
- Quản lý hình ảnh sản phẩm.
- Quản lý dịch vụ.
- Quản lý tin tức và sự kiện.
- Quản lý vị trí tuyển dụng và hồ sơ ứng tuyển.
- Tiếp nhận, xử lý yêu cầu liên hệ.
- Quản lý banner, nội dung và cấu hình website.
- Theo dõi nhật ký hoạt động quản trị.

### 1.3. Nguyên tắc thiết kế

- Sử dụng `InnoDB` để hỗ trợ transaction và khóa ngoại.
- Sử dụng `utf8mb4` để lưu tiếng Việt và ký tự Unicode.
- Dùng `BIGINT UNSIGNED` cho khóa chính và khóa ngoại.
- Dùng `DECIMAL(15,2)` cho dữ liệu tiền tệ, không dùng `FLOAT` hoặc `DOUBLE`.
- Dùng khóa ngoại để bảo đảm tính toàn vẹn dữ liệu.
- Dùng bảng trung gian cho quan hệ nhiều-nhiều.
- Dùng `created_at`, `updated_at` để theo dõi thời gian tạo và cập nhật.
- Một số dữ liệu quan trọng dùng `deleted_at` để hỗ trợ xóa mềm.
- Backend chịu trách nhiệm xác thực, phân quyền và kiểm tra dữ liệu; không chỉ dựa vào giao diện Vue.js.

---

## 2. Quy ước kiểu dữ liệu và ký hiệu

| Kiểu dữ liệu | Ý nghĩa | Ví dụ |
|---|---|---|
| `BIGINT UNSIGNED` | Số nguyên lớn, không âm | ID |
| `INT UNSIGNED` | Số nguyên không âm | Số lượng tồn kho |
| `VARCHAR(n)` | Chuỗi có độ dài tối đa n ký tự | Họ tên, email |
| `TEXT` | Nội dung văn bản dài | Mô tả |
| `LONGTEXT` | Nội dung văn bản rất dài | Nội dung bài viết |
| `DECIMAL(15,2)` | Số thập phân chính xác | Giá, lương |
| `DATE` | Ngày tháng | Hạn ứng tuyển |
| `DATETIME` | Ngày và giờ | Ngày tạo |
| `BOOLEAN` | Đúng/Sai | `is_active` |
| `ENUM` | Một giá trị trong tập lựa chọn | Trạng thái |

### 2.1. Các thuộc tính SQL thường gặp

- **PK (Primary Key):** Khóa chính, định danh duy nhất một bản ghi.
- **FK (Foreign Key):** Khóa ngoại, liên kết bản ghi với bảng khác.
- **UNIQUE:** Không cho phép trùng giá trị.
- **NOT NULL:** Bắt buộc phải có dữ liệu.
- **NULL:** Cho phép không có dữ liệu.
- **DEFAULT:** Giá trị mặc định khi không truyền dữ liệu.
- **AUTO_INCREMENT:** Tự động tăng ID.
- **INDEX:** Chỉ mục giúp truy vấn nhanh hơn.
- **CHECK:** Điều kiện kiểm tra dữ liệu.
- **ON DELETE CASCADE:** Xóa bản ghi cha thì xóa các bản ghi con liên quan.
- **ON DELETE SET NULL:** Xóa bản ghi cha thì khóa ngoại ở bản ghi con được đặt thành `NULL`.
- **ON DELETE RESTRICT:** Ngăn xóa bản ghi cha khi vẫn còn dữ liệu con tham chiếu.

---

# 3. Giải thích chi tiết 19 bảng

## Nhóm A – Tài khoản và phân quyền

Nhóm này gồm 5 bảng: `users`, `roles`, `permissions`, `user_roles`, `role_permissions`.

### 3.1. Bảng `users` – Tài khoản quản trị

**Mục đích:** Lưu thông tin tài khoản của nhân viên/quản trị viên được phép đăng nhập vào Web Manager.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính, ID người dùng |
| `full_name` | VARCHAR(255) | Họ và tên |
| `email` | VARCHAR(190) | Email đăng nhập, không được trùng |
| `password_hash` | VARCHAR(255) | Mật khẩu đã được mã hóa, ví dụ BCrypt |
| `phone` | VARCHAR(25) | Số điện thoại |
| `position` | VARCHAR(150) | Chức vụ trong công ty |
| `avatar_url` | VARCHAR(500) | Đường dẫn ảnh đại diện |
| `is_active` | BOOLEAN | Tài khoản có đang hoạt động hay không |
| `last_login_at` | DATETIME | Lần đăng nhập gần nhất |
| `created_by` | BIGINT UNSIGNED | ID người tạo tài khoản |
| `updated_by` | BIGINT UNSIGNED | ID người cập nhật gần nhất |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |
| `deleted_at` | DATETIME | Thời điểm xóa mềm; NULL nghĩa là chưa xóa mềm |

**Quan hệ:**

- Một user có thể có nhiều role thông qua `user_roles`.
- Một user có thể tạo/cập nhật nhiều dữ liệu khác trong hệ thống.
- `created_by` và `updated_by` là khóa ngoại tự tham chiếu đến `users.id`.

**Lưu ý bảo mật:**

- Không lưu mật khẩu nguyên bản.
- Backend dùng BCrypt để mã hóa và đối chiếu mật khẩu.
- Không trả `password_hash` về frontend.
- Tài khoản bị vô hiệu hóa (`is_active = 0`) không được đăng nhập.
- `deleted_at` hỗ trợ xóa mềm; truy vấn danh sách cần loại bản ghi đã xóa nếu nghiệp vụ yêu cầu.

### 3.2. Bảng `roles` – Vai trò

**Mục đích:** Lưu các cấp bậc/vai trò trong hệ thống.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `code` | VARCHAR(50) | Mã role, không trùng |
| `name` | VARCHAR(100) | Tên vai trò |
| `description` | VARCHAR(255) | Mô tả |
| `is_system` | BOOLEAN | Đánh dấu role hệ thống |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |

Các role được khởi tạo:

- `SUPER_ADMIN`: Quyền quản trị cao nhất.
- `ADMIN`: Quản lý nghiệp vụ theo quyền được cấp.
- `EDITOR`: Biên tập nội dung theo quyền được cấp.

**Quy tắc nghiệp vụ:** Chỉ `SUPER_ADMIN` được tạo, cập nhật, khóa hoặc quản lý tài khoản quản trị và phân quyền tài khoản. Quy tắc này phải được kiểm tra ở backend.

### 3.3. Bảng `permissions` – Quyền chức năng

**Mục đích:** Lưu từng quyền nhỏ trong hệ thống để có thể cấp quyền linh hoạt cho role.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `code` | VARCHAR(100) | Mã quyền duy nhất |
| `name` | VARCHAR(150) | Tên quyền |
| `module` | VARCHAR(80) | Nhóm chức năng |
| `description` | VARCHAR(255) | Mô tả quyền |

Ví dụ mã quyền:

- `PRODUCT_VIEW`: Xem sản phẩm.
- `PRODUCT_CREATE`: Thêm sản phẩm.
- `PRODUCT_UPDATE`: Sửa sản phẩm.
- `PRODUCT_DELETE`: Xóa sản phẩm.
- `NEWS_CREATE`: Tạo tin tức.
- `CUSTOMER_MANAGE`: Xử lý liên hệ.
- `USER_CREATE`: Tạo tài khoản quản trị.

Một permission có thể được cấp cho nhiều role.

### 3.4. Bảng `user_roles` – Gán vai trò cho người dùng

**Mục đích:** Là bảng trung gian giữa `users` và `roles`.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `user_id` | BIGINT UNSIGNED | ID người dùng |
| `role_id` | BIGINT UNSIGNED | ID vai trò |
| `assigned_by` | BIGINT UNSIGNED | Người thực hiện gán role |
| `assigned_at` | DATETIME | Thời điểm gán role |

**Khóa chính kép:** (`user_id`, `role_id`).

Quan hệ:

- Một user có thể được gán nhiều role.
- Một role có thể được gán cho nhiều user.

Ví dụ: User có ID 5 được gán role `EDITOR` có ID 3 thì lưu một dòng trong `user_roles`.

### 3.5. Bảng `role_permissions` – Gán quyền cho vai trò

**Mục đích:** Xác định một role được phép thực hiện những chức năng nào.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `role_id` | BIGINT UNSIGNED | ID vai trò |
| `permission_id` | BIGINT UNSIGNED | ID quyền |

**Khóa chính kép:** (`role_id`, `permission_id`).

Ví dụ:

- Role `EDITOR` được cấp `NEWS_CREATE`.
- Role `EDITOR` được cấp `NEWS_UPDATE`.
- Role `EDITOR` không được cấp `USER_CREATE`.

### 3.6. Cách hoạt động của RBAC

RBAC là viết tắt của Role-Based Access Control – phân quyền dựa trên vai trò.

Luồng kiểm tra quyền:

1. Người dùng đăng nhập.
2. Backend xác định tài khoản.
3. Backend lấy role từ `user_roles`.
4. Backend lấy quyền từ `role_permissions` và `permissions`.
5. Khi gọi API, Spring Security kiểm tra quyền tương ứng.
6. Nếu không đủ quyền, backend trả HTTP `403 Forbidden`.

**Lưu ý:** Dữ liệu role/permission trong database không tự động bảo vệ API. Cần cấu hình Spring Security và kiểm tra quyền tại backend.

---

## Nhóm B – Danh mục và sản phẩm

Nhóm này gồm 4 bảng: `categories`, `products`, `product_category_mappings`, `product_images`.

### 3.7. Bảng `categories` – Danh mục sản phẩm

**Mục đích:** Phân loại sản phẩm để khách hàng dễ tìm kiếm và quản trị viên dễ quản lý.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `name` | VARCHAR(255) | Tên danh mục tiếng Việt |
| `name_en` | VARCHAR(255) | Tên danh mục tiếng Anh |
| `slug` | VARCHAR(255) | Đường dẫn thân thiện, không trùng |
| `description` | TEXT | Mô tả tiếng Việt |
| `description_en` | TEXT | Mô tả tiếng Anh |
| `image_url` | VARCHAR(500) | Ảnh đại diện danh mục |
| `sort_order` | INT | Thứ tự hiển thị |
| `is_active` | BOOLEAN | Danh mục có được hiển thị hay không |
| `created_by` | BIGINT UNSIGNED | Người tạo |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |

Ví dụ danh mục: Thực phẩm đông lạnh, Nông sản, Thực phẩm chế biến.

### 3.8. Bảng `products` – Sản phẩm

**Mục đích:** Lưu toàn bộ thông tin sản phẩm được hiển thị trên Web Public và quản lý trong Web Manager.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `sku` | VARCHAR(100) | Mã sản phẩm, không trùng |
| `name` | VARCHAR(255) | Tên sản phẩm |
| `name_en` | VARCHAR(255) | Tên tiếng Anh |
| `slug` | VARCHAR(255) | Đường dẫn thân thiện, không trùng |
| `short_description` | TEXT | Mô tả ngắn |
| `short_description_en` | TEXT | Mô tả ngắn tiếng Anh |
| `description` | LONGTEXT | Nội dung chi tiết |
| `description_en` | LONGTEXT | Nội dung chi tiết tiếng Anh |
| `price` | DECIMAL(15,2) | Giá sản phẩm; NULL nếu chưa công bố giá |
| `stock_quantity` | INT UNSIGNED | Số lượng tồn kho |
| `manufacturer` | VARCHAR(255) | Nhà sản xuất |
| `raw_materials` | TEXT | Nguyên liệu sản xuất |
| `raw_materials_en` | TEXT | Nguyên liệu tiếng Anh |
| `volume` | VARCHAR(100) | Thể tích hoặc khối lượng theo cách ghi sản phẩm |
| `packing_specification` | VARCHAR(255) | Quy cách đóng gói |
| `safety_certificate` | VARCHAR(500) | Thông tin/đường dẫn chứng nhận an toàn |
| `place_of_origin` | VARCHAR(255) | Nơi sản xuất/xuất xứ |
| `shelf_life` | VARCHAR(150) | Hạn sử dụng, ví dụ 12 tháng kể từ ngày sản xuất |
| `sales_locations` | TEXT | Địa điểm bán hàng |
| `selling_points` | TEXT | Điểm nổi bật |
| `selling_points_en` | TEXT | Điểm nổi bật tiếng Anh |
| `payment_terms` | VARCHAR(500) | Điều khoản thanh toán |
| `moq` | VARCHAR(100) | Số lượng đặt hàng tối thiểu |
| `thumbnail_url` | VARCHAR(500) | Ảnh đại diện sản phẩm |
| `is_featured` | BOOLEAN | Có phải sản phẩm nổi bật hay không |
| `status` | ENUM | Trạng thái sản phẩm |
| `created_by` | BIGINT UNSIGNED | Người tạo |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |
| `deleted_at` | DATETIME | Thời điểm xóa mềm |

Các trạng thái:

- `DRAFT`: Bản nháp, chưa công khai.
- `ACTIVE`: Đang hoạt động và có thể hiển thị.
- `INACTIVE`: Tạm ẩn/ngừng hiển thị.
- `OUT_OF_STOCK`: Hết hàng.

**Lưu ý:**

- `price` dùng `DECIMAL` để bảo đảm độ chính xác tiền tệ.
- `stock_quantity` không nhận số âm.
- `sku` và `slug` là duy nhất.
- Bảng `products` không có `category_id` vì thiết kế hiện tại cho phép một sản phẩm thuộc nhiều danh mục thông qua `product_category_mappings`.
- `thumbnail_url` dùng cho ảnh đại diện nhanh; danh sách ảnh chi tiết nằm trong `product_images`.

### 3.9. Bảng `product_category_mappings` – Liên kết sản phẩm và danh mục

**Mục đích:** Tạo quan hệ nhiều-nhiều giữa sản phẩm và danh mục.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `product_id` | BIGINT UNSIGNED | ID sản phẩm |
| `category_id` | BIGINT UNSIGNED | ID danh mục |
| `is_primary` | BOOLEAN | Đánh dấu danh mục chính |
| `created_at` | DATETIME | Thời điểm liên kết |

**Khóa chính kép:** (`product_id`, `category_id`).

Ví dụ: Một sản phẩm có thể thuộc danh mục “Thực phẩm đông lạnh” và “Sản phẩm bán chạy”.

`is_primary = 1` dùng để xác định danh mục chính khi cần hiển thị breadcrumb hoặc phân loại mặc định.

### 3.10. Bảng `product_images` – Hình ảnh sản phẩm

**Mục đích:** Lưu nhiều ảnh cho một sản phẩm.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `product_id` | BIGINT UNSIGNED | Sản phẩm sở hữu ảnh |
| `image_url` | VARCHAR(500) | Đường dẫn ảnh |
| `alt_text` | VARCHAR(255) | Nội dung thay thế ảnh |
| `sort_order` | INT | Thứ tự hiển thị |
| `is_primary` | BOOLEAN | Ảnh chính |
| `created_at` | DATETIME | Thời điểm thêm ảnh |

Một sản phẩm có thể có nhiều ảnh. Khi xóa sản phẩm, ảnh liên quan được xóa theo nhờ `ON DELETE CASCADE`.

**Ví dụ:** Sản phẩm có ảnh bao bì, ảnh mặt trước, ảnh mặt sau và ảnh thực tế.

---

## Nhóm C – Dịch vụ

Nhóm này gồm 2 bảng: `services`, `service_images`.

### 3.11. Bảng `services` – Dịch vụ

**Mục đích:** Quản lý các dịch vụ doanh nghiệp cung cấp.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `title` | VARCHAR(255) | Tên dịch vụ |
| `title_en` | VARCHAR(255) | Tên tiếng Anh |
| `slug` | VARCHAR(255) | Đường dẫn thân thiện |
| `short_description` | TEXT | Mô tả ngắn |
| `short_description_en` | TEXT | Mô tả ngắn tiếng Anh |
| `content` | LONGTEXT | Nội dung chi tiết |
| `content_en` | LONGTEXT | Nội dung chi tiết tiếng Anh |
| `thumbnail_url` | VARCHAR(500) | Ảnh đại diện |
| `status` | ENUM | Trạng thái dịch vụ |
| `sort_order` | INT | Thứ tự hiển thị |
| `published_at` | DATETIME | Thời điểm xuất bản |
| `created_by` | BIGINT UNSIGNED | Người tạo |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |

Trạng thái:

- `DRAFT`: Bản nháp.
- `PUBLISHED`: Đã xuất bản.
- `ARCHIVED`: Đã lưu trữ.

Chỉ dịch vụ có trạng thái `PUBLISHED` mới nên được trả về ở API public.

### 3.12. Bảng `service_images` – Hình ảnh dịch vụ

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `service_id` | BIGINT UNSIGNED | ID dịch vụ |
| `image_url` | VARCHAR(500) | Đường dẫn ảnh |
| `alt_text` | VARCHAR(255) | Mô tả ảnh |
| `sort_order` | INT | Thứ tự hiển thị |

Một dịch vụ có nhiều hình ảnh. Khi xóa dịch vụ, ảnh liên quan được xóa theo.

---

## Nhóm D – Tin tức và sự kiện

Nhóm này gồm 2 bảng: `news_categories`, `news`.

### 3.13. Bảng `news_categories` – Danh mục tin tức

**Mục đích:** Phân loại bài viết và sự kiện.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `name` | VARCHAR(255) | Tên danh mục |
| `name_en` | VARCHAR(255) | Tên tiếng Anh |
| `slug` | VARCHAR(255) | Đường dẫn thân thiện |
| `description` | TEXT | Mô tả |
| `description_en` | TEXT | Mô tả tiếng Anh |
| `sort_order` | INT | Thứ tự hiển thị |
| `is_active` | BOOLEAN | Có hoạt động hay không |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |

### 3.14. Bảng `news` – Tin tức và sự kiện

**Mục đích:** Lưu bài viết tin tức, hoạt động và sự kiện của doanh nghiệp.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `news_category_id` | BIGINT UNSIGNED | Danh mục bài viết |
| `author_id` | BIGINT UNSIGNED | Tác giả bài viết |
| `title` | VARCHAR(255) | Tiêu đề tiếng Việt |
| `title_en` | VARCHAR(255) | Tiêu đề tiếng Anh |
| `slug` | VARCHAR(255) | Đường dẫn thân thiện |
| `summary` | TEXT | Tóm tắt bài viết |
| `summary_en` | TEXT | Tóm tắt tiếng Anh |
| `content` | LONGTEXT | Nội dung tiếng Việt |
| `content_en` | LONGTEXT | Nội dung tiếng Anh |
| `image_url` | VARCHAR(500) | Ảnh đại diện |
| `video_url` | VARCHAR(500) | Video liên quan |
| `event_type` | ENUM | Phân loại NEWS hoặc EVENT |
| `status` | ENUM | Trạng thái bài viết |
| `is_featured` | BOOLEAN | Bài viết nổi bật |
| `published_at` | DATETIME | Thời điểm xuất bản |
| `created_by` | BIGINT UNSIGNED | Người tạo |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |
| `deleted_at` | DATETIME | Thời điểm xóa mềm |

`event_type`:

- `NEWS`: Tin tức.
- `EVENT`: Sự kiện.

`status`:

- `DRAFT`: Bản nháp.
- `PUBLISHED`: Đã xuất bản.
- `ARCHIVED`: Đã lưu trữ.

Quan hệ:

- Một danh mục có thể có nhiều bài viết.
- Một bài viết thuộc tối đa một danh mục trong thiết kế hiện tại.
- Một user có thể là tác giả của nhiều bài viết.

**Lưu ý:** `author_id`, `created_by`, `updated_by` có mục đích khác nhau: tác giả nội dung, người tạo bản ghi và người cập nhật bản ghi.

---

## Nhóm E – Tuyển dụng và hồ sơ ứng tuyển

Nhóm này gồm 2 bảng: `recruitment`, `recruitment_applications`.

### 3.15. Bảng `recruitment` – Vị trí tuyển dụng

**Mục đích:** Quản lý các vị trí công ty đang tuyển.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `position_code` | VARCHAR(50) | Mã vị trí, không trùng |
| `position_name` | VARCHAR(255) | Tên vị trí |
| `position_name_en` | VARCHAR(255) | Tên tiếng Anh |
| `department` | VARCHAR(150) | Phòng ban |
| `location` | VARCHAR(255) | Địa điểm làm việc |
| `employment_type` | ENUM | Hình thức làm việc |
| `quantity` | INT UNSIGNED | Số lượng cần tuyển |
| `requirements` | LONGTEXT | Yêu cầu ứng viên |
| `requirements_en` | LONGTEXT | Yêu cầu tiếng Anh |
| `benefits` | LONGTEXT | Quyền lợi |
| `benefits_en` | LONGTEXT | Quyền lợi tiếng Anh |
| `salary_min` | DECIMAL(15,2) | Mức lương tối thiểu |
| `salary_max` | DECIMAL(15,2) | Mức lương tối đa |
| `deadline` | DATE | Hạn nhận hồ sơ |
| `status` | ENUM | Trạng thái tuyển dụng |
| `created_by` | BIGINT UNSIGNED | Người tạo |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |

`employment_type`:

- `FULL_TIME`: Toàn thời gian.
- `PART_TIME`: Bán thời gian.
- `CONTRACT`: Hợp đồng.
- `INTERN`: Thực tập.

`status`:

- `DRAFT`: Bản nháp.
- `OPEN`: Đang tuyển.
- `CLOSED`: Đã đóng tuyển dụng.

### 3.16. Bảng `recruitment_applications` – Hồ sơ ứng tuyển

**Mục đích:** Lưu thông tin ứng viên gửi từ trang tuyển dụng.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `recruitment_id` | BIGINT UNSIGNED | Vị trí ứng tuyển |
| `full_name` | VARCHAR(255) | Họ tên ứng viên |
| `email` | VARCHAR(190) | Email ứng viên |
| `phone` | VARCHAR(25) | Số điện thoại |
| `cover_letter` | TEXT | Thư giới thiệu |
| `cv_url` | VARCHAR(500) | Đường dẫn CV |
| `status` | ENUM | Trạng thái xử lý hồ sơ |
| `internal_note` | TEXT | Ghi chú nội bộ |
| `reviewed_by` | BIGINT UNSIGNED | Người xét duyệt hồ sơ |
| `reviewed_at` | DATETIME | Thời điểm xét duyệt |
| `applied_at` | DATETIME | Thời điểm ứng tuyển |
| `updated_at` | DATETIME | Thời điểm cập nhật |

Trạng thái hồ sơ:

- `NEW`: Mới gửi.
- `REVIEWING`: Đang xem xét.
- `INTERVIEW`: Được mời phỏng vấn.
- `ACCEPTED`: Được chấp nhận.
- `REJECTED`: Bị từ chối.
- `WITHDRAWN`: Ứng viên rút hồ sơ.

Quan hệ:

- Một vị trí tuyển dụng có nhiều hồ sơ ứng tuyển.
- Một hồ sơ ứng tuyển thuộc một vị trí tuyển dụng.
- Một user có thể xét duyệt nhiều hồ sơ.

`ON DELETE RESTRICT` ngăn xóa vị trí tuyển dụng nếu vẫn có hồ sơ ứng tuyển tham chiếu. Nên đóng vị trí thay vì xóa khi đã phát sinh hồ sơ.

---

## Nhóm F – Khách hàng liên hệ

### 3.17. Bảng `customers` – Yêu cầu liên hệ/hỗ trợ

**Mục đích:** Lưu thông tin khách hàng gửi từ biểu mẫu liên hệ trên Web Public. Bảng này lưu yêu cầu liên hệ, không phải tài khoản đăng nhập của khách hàng.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `full_name` | VARCHAR(255) | Họ tên khách hàng |
| `phone` | VARCHAR(25) | Số điện thoại |
| `email` | VARCHAR(190) | Email |
| `subject` | VARCHAR(255) | Tiêu đề yêu cầu |
| `support_info` | TEXT | Nội dung cần hỗ trợ |
| `source_page` | VARCHAR(255) | Trang gửi yêu cầu |
| `status` | ENUM | Trạng thái xử lý |
| `response_note` | TEXT | Nội dung phản hồi/ghi chú |
| `responded_by` | BIGINT UNSIGNED | Người xử lý |
| `sent_at` | DATETIME | Thời điểm khách gửi |
| `responded_at` | DATETIME | Thời điểm phản hồi |
| `updated_at` | DATETIME | Thời điểm cập nhật |

Trạng thái:

- `UNANSWERED`: Chưa xử lý.
- `PROCESSING`: Đang xử lý.
- `ANSWERED`: Đã phản hồi.
- `CLOSED`: Đã đóng yêu cầu.

Quy trình:

1. Khách hàng điền form liên hệ.
2. Vue.js gửi dữ liệu đến API.
3. Spring Boot kiểm tra dữ liệu và lưu vào `customers`.
4. Quản trị viên xem danh sách yêu cầu.
5. Quản trị viên tiếp nhận, cập nhật trạng thái và ghi chú.
6. Backend lưu người xử lý và thời điểm phản hồi.

**Lưu ý:** `response_note` hiện là một trường ghi chú/phản hồi duy nhất. Nếu cần lưu nhiều lần trao đổi giữa nhân viên và khách hàng, nên bổ sung bảng lịch sử phản hồi riêng.

---

## Nhóm G – Quản lý nội dung và cấu hình website

Nhóm này gồm 2 bảng: `site_contents`, `site_settings`.

### 3.18. Bảng `site_contents` – Nội dung các khu vực website

**Mục đích:** Cho phép quản trị viên thay đổi nội dung các khu vực trang public mà không cần sửa code frontend.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `section_key` | VARCHAR(100) | Mã khu vực nội dung, không trùng |
| `title` | VARCHAR(255) | Tiêu đề tiếng Việt |
| `title_en` | VARCHAR(255) | Tiêu đề tiếng Anh |
| `subtitle` | TEXT | Tiêu đề phụ |
| `subtitle_en` | TEXT | Tiêu đề phụ tiếng Anh |
| `content` | LONGTEXT | Nội dung tiếng Việt |
| `content_en` | LONGTEXT | Nội dung tiếng Anh |
| `media_url` | VARCHAR(500) | Đường dẫn hình ảnh/video |
| `button_text` | VARCHAR(100) | Nội dung nút |
| `button_text_en` | VARCHAR(100) | Nội dung nút tiếng Anh |
| `button_url` | VARCHAR(500) | Đường dẫn khi nhấn nút |
| `sort_order` | INT | Thứ tự hiển thị |
| `is_active` | BOOLEAN | Có hiển thị hay không |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `created_at` | DATETIME | Thời điểm tạo |
| `updated_at` | DATETIME | Thời điểm cập nhật |

Ví dụ `section_key`:

- `HOME_HERO`: Banner chính trang chủ.
- `ABOUT_US`: Nội dung giới thiệu.
- `HOME_FEATURES`: Các điểm nổi bật.
- `CONTACT_INFO`: Thông tin liên hệ.
- `HOME_CTA`: Khu vực lời kêu gọi hành động.

`section_key` là mã kỹ thuật để frontend biết nội dung thuộc khu vực nào. Vue.js có thể gọi API lấy nội dung theo mã này.

### 3.19. Bảng `site_settings` – Cấu hình website

**Mục đích:** Lưu các thông tin cấu hình dùng chung của website.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `setting_key` | VARCHAR(100) | Mã cấu hình, không trùng |
| `setting_value` | TEXT | Giá trị cấu hình |
| `setting_type` | ENUM | Kiểu dữ liệu cấu hình |
| `description` | VARCHAR(255) | Mô tả |
| `updated_by` | BIGINT UNSIGNED | Người cập nhật |
| `updated_at` | DATETIME | Thời điểm cập nhật |

`setting_type`:

- `TEXT`: Chuỗi văn bản.
- `NUMBER`: Số.
- `BOOLEAN`: Đúng/Sai.
- `JSON`: Dữ liệu JSON.
- `URL`: Đường dẫn.

Các cấu hình mẫu:

- `site_name`: Tên website.
- `default_language`: Ngôn ngữ mặc định.
- `supported_languages`: Danh sách ngôn ngữ hỗ trợ.
- `contact_email`: Email liên hệ.
- `contact_phone`: Số điện thoại.
- `contact_address`: Địa chỉ.
- `facebook_url`: Link Facebook.
- `youtube_url`: Link YouTube.

**Phân biệt:**

- `site_contents`: Nội dung hiển thị theo từng khu vực/trang.
- `site_settings`: Cấu hình chung của toàn website.

---

## Nhóm H – Nhật ký hoạt động

### 3.20. Bảng `activity_logs` – Nhật ký quản trị

**Mục đích:** Ghi nhận các thao tác quan trọng của người quản trị để kiểm tra và truy vết.

| Cột | Kiểu dữ liệu | Giải thích |
|---|---|---|
| `id` | BIGINT UNSIGNED | Khóa chính |
| `user_id` | BIGINT UNSIGNED | Người thực hiện thao tác |
| `action` | VARCHAR(100) | Hành động |
| `entity_type` | VARCHAR(100) | Loại dữ liệu bị tác động |
| `entity_id` | BIGINT UNSIGNED | ID bản ghi bị tác động |
| `description` | TEXT | Mô tả thao tác |
| `ip_address` | VARCHAR(45) | Địa chỉ IP |
| `user_agent` | VARCHAR(500) | Thông tin trình duyệt/thiết bị |
| `created_at` | DATETIME | Thời điểm thao tác |

Ví dụ:

- `CREATE_PRODUCT`: Tạo sản phẩm.
- `UPDATE_PRODUCT`: Cập nhật sản phẩm.
- `DELETE_NEWS`: Xóa/ẩn bài viết.
- `UPDATE_CUSTOMER_STATUS`: Cập nhật trạng thái liên hệ.

Bảng này hữu ích khi cần biết ai đã thay đổi dữ liệu và thay đổi vào thời điểm nào.

---

# 4. Tổng hợp quan hệ giữa các bảng

| Bảng cha | Bảng con | Quan hệ | Ý nghĩa |
|---|---|---|---|
| `users` | `user_roles` | 1-N | Một user có nhiều dòng gán role |
| `roles` | `user_roles` | 1-N | Một role được gán cho nhiều user |
| `roles` | `role_permissions` | 1-N | Một role có nhiều quyền |
| `permissions` | `role_permissions` | 1-N | Một permission có thể thuộc nhiều role |
| `products` | `product_category_mappings` | 1-N | Một sản phẩm có nhiều liên kết danh mục |
| `categories` | `product_category_mappings` | 1-N | Một danh mục có nhiều sản phẩm liên kết |
| `products` | `product_images` | 1-N | Một sản phẩm có nhiều ảnh |
| `services` | `service_images` | 1-N | Một dịch vụ có nhiều ảnh |
| `news_categories` | `news` | 1-N | Một danh mục có nhiều bài viết |
| `users` | `news` | 1-N | Một user có thể là tác giả nhiều bài |
| `recruitment` | `recruitment_applications` | 1-N | Một vị trí có nhiều hồ sơ ứng tuyển |
| `users` | `customers` | 1-N | Một user có thể xử lý nhiều yêu cầu |
| `users` | `activity_logs` | 1-N | Một user có nhiều nhật ký hoạt động |

Các quan hệ tự tham chiếu:

- `users.created_by` → `users.id`.
- `users.updated_by` → `users.id`.

Các bảng có trường người tạo/cập nhật cũng tham chiếu đến `users.id`.

---

# 5. Luồng hoạt động chính của hệ thống

## 5.1. Luồng đăng nhập quản trị

1. Quản trị viên nhập email và mật khẩu trên Vue.js.
2. Vue.js gửi yêu cầu đăng nhập đến Spring Boot.
3. Backend tìm user theo email.
4. Backend kiểm tra `is_active`, `deleted_at` và mật khẩu BCrypt.
5. Backend lấy role và permission của user.
6. Backend cấp JWT nếu đăng nhập hợp lệ.
7. Vue.js lưu trạng thái xác thực theo cơ chế bảo mật được triển khai.
8. Khi gọi API cần bảo vệ, frontend gửi access token.
9. Spring Security xác thực token và kiểm tra quyền.

## 5.2. Luồng quản lý sản phẩm

1. Admin mở trang quản lý sản phẩm.
2. Vue.js gọi API lấy danh sách.
3. Backend truy vấn `products`, kết hợp danh mục và ảnh khi cần.
4. Admin tạo hoặc cập nhật sản phẩm.
5. Backend validate dữ liệu.
6. Backend lưu sản phẩm và các liên kết danh mục/ảnh trong transaction phù hợp.
7. Backend ghi nhật ký vào `activity_logs`.
8. Web Public chỉ lấy sản phẩm đủ điều kiện hiển thị.

## 5.3. Luồng đăng tin tức

1. Editor tạo bài viết.
2. Backend lưu bài ở trạng thái `DRAFT`.
3. Người có quyền phù hợp cập nhật nội dung và xuất bản.
4. Backend cập nhật `status = 'PUBLISHED'` và `published_at`.
5. Web Public truy vấn bài đã xuất bản, chưa bị xóa mềm.

## 5.4. Luồng liên hệ khách hàng

1. Khách gửi form liên hệ.
2. Backend kiểm tra dữ liệu đầu vào.
3. Lưu yêu cầu vào `customers`.
4. Quản trị viên tiếp nhận và chuyển trạng thái `PROCESSING`.
5. Sau khi phản hồi, cập nhật `response_note`, `responded_by`, `responded_at`, `status`.
6. Ghi nhật ký nếu cần.

## 5.5. Luồng tuyển dụng

1. Admin tạo vị trí tuyển dụng.
2. Khi sẵn sàng, chuyển trạng thái sang `OPEN`.
3. Web Public hiển thị vị trí đang mở và còn hạn.
4. Ứng viên gửi thông tin và CV.
5. Backend lưu hồ sơ vào `recruitment_applications`.
6. Bộ phận tuyển dụng cập nhật trạng thái xử lý.

---

# 6. Gợi ý tổ chức Backend Java Spring Boot

Có thể tổ chức theo module nghiệp vụ như sau:

```text
src/main/java/com/chaugiangfood/
├── config/
│   ├── SecurityConfig.java
│   └── CorsConfig.java
├── common/
│   ├── exception/
│   ├── response/
│   └── util/
├── security/
│   ├── JwtAuthenticationFilter.java
│   ├── JwtService.java
│   └── CustomUserDetailsService.java
├── auth/
│   ├── controller/
│   ├── service/
│   └── dto/
├── user/
│   ├── entity/
│   ├── repository/
│   ├── service/
│   └── controller/
├── rbac/
│   ├── entity/
│   ├── repository/
│   └── service/
├── product/
│   ├── entity/
│   ├── repository/
│   ├── service/
│   ├── controller/
│   └── dto/
├── category/
├── service/
├── news/
├── recruitment/
├── customer/
├── sitecontent/
├── sitesetting/
└── activitylog/
```

Mỗi module nghiệp vụ nên có:

- **Entity:** Ánh xạ bảng database.
- **Repository:** Truy vấn database bằng Spring Data JPA.
- **Service:** Xử lý logic nghiệp vụ.
- **Controller:** Cung cấp REST API.
- **DTO:** Định nghĩa dữ liệu request/response.
- **Mapper:** Chuyển đổi Entity và DTO nếu dự án cần.

Không nên trả Entity trực tiếp cho frontend. Nên dùng DTO để tránh lộ `password_hash`, dữ liệu nội bộ và các trường không cần thiết.

---

# 7. Gợi ý tổ chức Frontend Vue.js 3

```text
src/
├── assets/
├── components/
├── layouts/
│   ├── PublicLayout.vue
│   └── ManagerLayout.vue
├── router/
│   └── index.js
├── stores/
│   ├── auth.js
│   └── language.js
├── services/
│   ├── api.js
│   ├── auth.service.js
│   ├── product.service.js
│   ├── news.service.js
│   └── ...
├── views/
│   ├── public/
│   │   ├── HomeView.vue
│   │   ├── AboutView.vue
│   │   ├── ProductsView.vue
│   │   ├── ProductDetailView.vue
│   │   ├── ServicesView.vue
│   │   ├── NewsView.vue
│   │   ├── ContactView.vue
│   │   └── RecruitmentView.vue
│   └── manager/
│       ├── DashboardView.vue
│       ├── UsersView.vue
│       ├── ProductsView.vue
│       ├── CategoriesView.vue
│       ├── ServicesView.vue
│       ├── NewsView.vue
│       ├── RecruitmentView.vue
│       ├── ApplicationsView.vue
│       ├── CustomersView.vue
│       └── SiteContentsView.vue
└── App.vue
```

Frontend chịu trách nhiệm hiển thị giao diện, kiểm tra trải nghiệm nhập liệu và gọi API. Việc phân quyền thực tế luôn phải được xác nhận lại ở backend.

---

# 8. Quy tắc nghiệp vụ và bảo mật cần triển khai

1. Chỉ `SUPER_ADMIN` được tạo và quản lý tài khoản quản trị theo yêu cầu hệ thống.
2. Không lưu mật khẩu dạng chữ thường; sử dụng BCrypt.
3. Không trả `password_hash` trong API.
4. Kiểm tra quyền ở backend cho từng API quản trị.
5. Validate dữ liệu ở cả frontend và backend; backend là lớp kiểm tra bắt buộc.
6. Không cho phép giá, số lượng tồn kho hoặc lương âm.
7. Không cho người dùng public tự thay đổi trạng thái hồ sơ tuyển dụng.
8. Chỉ trả nội dung `PUBLISHED` hoặc sản phẩm `ACTIVE` phù hợp cho Web Public.
9. Kiểm tra quyền truy cập file CV và ảnh; không để file riêng tư có URL công khai không kiểm soát.
10. Giới hạn loại file, dung lượng file và xác thực nội dung upload.
11. Bảo vệ API liên hệ khỏi spam bằng rate limit/captcha khi cần.
12. Ghi nhật ký cho các thao tác quản trị quan trọng.
13. Không xóa cứng dữ liệu nghiệp vụ nếu cần lưu lịch sử; cân nhắc xóa mềm.
14. Sao lưu database định kỳ và kiểm tra khả năng khôi phục.

---

# 9. Những điểm cần hiểu đúng về phiên bản database hiện tại

Tài liệu này giải thích đúng cấu trúc SQL hiện tại. Một số phần có thể được nâng cấp khi nghiệp vụ thực tế yêu cầu:

- **Sản phẩm:** `sales_locations`, `safety_certificate`, `moq` hiện là trường văn bản. Nếu cần quản lý nhiều địa điểm bán, nhiều chứng nhận hoặc quy tắc MOQ phức tạp, nên tách bảng.
- **Hình ảnh:** `product_images` và `service_images` lưu URL, không lưu trực tiếp file ảnh trong MySQL. File nên nằm ở storage phù hợp.
- **Danh mục:** `product_category_mappings` cho phép nhiều danh mục trên một sản phẩm. Backend cần bảo đảm mỗi sản phẩm chỉ có tối đa một danh mục chính.
- **Khách hàng:** `customers` là bảng yêu cầu liên hệ, chưa phải hệ thống CRM với hồ sơ khách hàng riêng và lịch sử trao đổi.
- **Đa ngôn ngữ:** Hiện dùng các cột `_en` cho tiếng Anh. Nếu sau này hỗ trợ nhiều ngôn ngữ hơn, nên cân nhắc bảng bản dịch riêng.
- **Site contents:** Mỗi `section_key` hiện chỉ có một bản ghi vì có UNIQUE. Nếu một khu vực cần nhiều banner hoặc nhiều slide, cần thiết kế bảng banner riêng hoặc thay đổi mô hình.
- **RBAC:** Việc tạo role và permission trong database chưa tự động cấu hình Spring Security; cần triển khai logic kiểm tra tương ứng.
- **SUPER_ADMIN:** SQL khởi tạo role và permission nhưng chưa tạo tài khoản SUPER_ADMIN đầu tiên. Tài khoản đầu tiên cần được tạo bằng quy trình bootstrap an toàn, với mật khẩu BCrypt.
- **Tồn kho:** `stock_quantity` hiện chỉ lưu số lượng hiện tại; chưa có lịch sử nhập, xuất và điều chỉnh kho. Nếu cần quản lý kho chuyên nghiệp, nên bổ sung bảng giao dịch kho.
- **Đơn hàng:** Database hiện chưa có giỏ hàng, đơn hàng và thanh toán vì phạm vi website hiện tại tập trung giới thiệu sản phẩm/dịch vụ và liên hệ B2B.

---

# 10. Kết luận

Database `chaugiang_food` được chia thành 8 nhóm nghiệp vụ với 19 bảng:

1. Tài khoản và phân quyền.
2. Danh mục và sản phẩm.
3. Dịch vụ.
4. Tin tức và sự kiện.
5. Tuyển dụng và hồ sơ ứng tuyển.
6. Yêu cầu liên hệ khách hàng.
7. Nội dung và cấu hình website.
8. Nhật ký hoạt động.

Kiến trúc này phù hợp để triển khai website Châu Giang Food bằng **Java Spring Boot + Vue.js 3 + MySQL 8.0+**. Database là lớp lưu trữ dữ liệu; các quy tắc nghiệp vụ, xác thực, phân quyền và quy trình xử lý cần được triển khai tiếp trong backend Java.