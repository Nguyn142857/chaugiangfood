USE chaugiang_food;
SET NAMES utf8mb4;

-- ============================================================
-- 1. XOÁ TOÀN BỘ DỮ LIỆU CÁC BẢNG & RESET AUTO_INCREMENT
-- ============================================================
SET SQL_SAFE_UPDATES = 0;
SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM activity_logs;
DELETE FROM site_settings;
DELETE FROM site_contents;
DELETE FROM customers;
DELETE FROM recruitment_applications;
DELETE FROM recruitment;
DELETE FROM news;
DELETE FROM news_categories;
DELETE FROM service_images;
DELETE FROM services;
DELETE FROM product_images;
DELETE FROM product_category_mappings;
DELETE FROM products;
DELETE FROM categories;
DELETE FROM user_roles;
DELETE FROM users;

ALTER TABLE activity_logs AUTO_INCREMENT = 1;
ALTER TABLE site_settings AUTO_INCREMENT = 1;
ALTER TABLE site_contents AUTO_INCREMENT = 1;
ALTER TABLE customers AUTO_INCREMENT = 1;
ALTER TABLE recruitment_applications AUTO_INCREMENT = 1;
ALTER TABLE recruitment AUTO_INCREMENT = 1;
ALTER TABLE news AUTO_INCREMENT = 1;
ALTER TABLE news_categories AUTO_INCREMENT = 1;
ALTER TABLE service_images AUTO_INCREMENT = 1;
ALTER TABLE services AUTO_INCREMENT = 1;
ALTER TABLE product_images AUTO_INCREMENT = 1;
ALTER TABLE product_category_mappings AUTO_INCREMENT = 1;
ALTER TABLE products AUTO_INCREMENT = 1;
ALTER TABLE categories AUTO_INCREMENT = 1;
ALTER TABLE user_roles AUTO_INCREMENT = 1;
ALTER TABLE users AUTO_INCREMENT = 1;

SET FOREIGN_KEY_CHECKS = 1;
SET SQL_SAFE_UPDATES = 1;

-- ============================================================
-- 2. TÀI KHOẢN QUẢN TRỊ MẪU & GÁN ROLE
-- ============================================================
INSERT INTO users (
    full_name, email, password_hash, phone, position, avatar_url, is_active, last_login_at
) VALUES
(
    'Nguyễn Văn Quản Trị',
    'superadmin@chaugiangfood.com',
    '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5a5c5X5f5X5f5X5f5X5f5X5f5X5f5',
    '0903722771',
    'System Administrator',
    '/uploads/avatars/super-admin.jpg',
    TRUE,
    '2026-12-06 08:30:00'
),
(
    'Trần Minh Khoa',
    'admin@chaugiangfood.com',
    '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5a5c5X5f5X5f5X5f5X5f5X5f5X5f5',
    '0353960786',
    'Operations & Export Manager',
    '/uploads/avatars/admin-khoa.jpg',
    TRUE,
    '2026-12-06 09:15:00'
),
(
    'Lê Thu Thảo',
    'editor@chaugiangfood.com',
    '$2a$10$7EqJtq98hPqEX7fNZaFWoOhi5a5c5X5f5X5f5X5f5X5f5X5f5X5f5',
    '0908112233',
    'Content & Marketing Editor',
    '/uploads/avatars/editor-thao.jpg',
    TRUE,
    '2026-12-05 16:40:00'
);

SELECT id INTO @uid_super FROM users WHERE email = 'superadmin@chaugiangfood.com' LIMIT 1;
SELECT id INTO @uid_admin FROM users WHERE email = 'admin@chaugiangfood.com' LIMIT 1;
SELECT id INTO @uid_editor FROM users WHERE email = 'editor@chaugiangfood.com' LIMIT 1;

SELECT id INTO @role_super FROM roles WHERE code = 'SUPER_ADMIN' LIMIT 1;
SELECT id INTO @role_admin FROM roles WHERE code = 'ADMIN' LIMIT 1;
SELECT id INTO @role_editor FROM roles WHERE code = 'EDITOR' LIMIT 1;

INSERT IGNORE INTO user_roles (user_id, role_id, assigned_by) VALUES
(@uid_super, @role_super, @uid_super),
(@uid_admin, @role_admin, @uid_super),
(@uid_editor, @role_editor, @uid_admin);

-- ============================================================
-- 3. DANH MỤC SẢN PHẨM (10 DÒNG ĐỒ UỐNG)
-- ============================================================
INSERT INTO categories (
    name, name_en, slug, description, description_en, image_url, sort_order, is_active, created_by, updated_by
) VALUES
(
    'Coconut Drink',
    'Coconut Drink',
    'coconut-drink',
    'Các dòng thức uống từ dừa tự nhiên thanh mát, giàu điện giải.',
    'Refreshing natural coconut beverages rich in electrolytes.',
    '/uploads/categories/coconut-drink.jpg',
    1,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Sparkling Drink',
    'Sparkling Drink',
    'sparkling-drink',
    'Đồ uống có ga trái cây sảng khoái, hương vị nhiệt đới.',
    'Refreshing fruit sparkling beverages with tropical flavors.',
    '/uploads/categories/sparkling-drink.jpg',
    2,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Fresh Juice',
    'Fresh Juice',
    'fresh-juice',
    'Nước ép trái cây thơm ngon, giữ trọn hương vị tự nhiên.',
    'Flavorful fruit juices retaining natural fruit taste.',
    '/uploads/categories/fresh-juice.jpg',
    3,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Milk Drink',
    'Milk Drink',
    'milk-drink',
    'Thức uống sữa và sữa kết hợp hương vị trái cây, ca cao, vani.',
    'Milk beverages blended with fruit, cocoa, or vanilla flavors.',
    '/uploads/categories/milk-drink.jpg',
    4,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Aloe Vera',
    'Aloe Vera',
    'aloe-vera',
    'Nước nha đam thanh mát kèm thịt nha đam giòn tự nhiên.',
    'Refreshing aloe vera drinks with natural crisp aloe chunks.',
    '/uploads/categories/aloe-vera.jpg',
    5,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Energy Drink',
    'Energy Drink',
    'energy-drink',
    'Nước tăng lực bổ sung năng lượng và vitamin cho ngày năng động.',
    'Energy drinks formulated with vitality ingredients and vitamins.',
    '/uploads/categories/energy-drink.jpg',
    6,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Coffee Drink',
    'Coffee Drink',
    'coffee-drink',
    'Thức uống cà phê đóng lon/chai tiện lợi, đậm đà hương vị.',
    'Convenient ready-to-drink coffee beverages with rich aroma.',
    '/uploads/categories/coffee-drink.jpg',
    7,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Kombucha',
    'Kombucha',
    'kombucha',
    'Trà lên men kombucha chua ngọt cân bằng, thanh mát.',
    'Fermented kombucha tea beverages with a balanced tangy-sweet taste.',
    '/uploads/categories/kombucha.jpg',
    8,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Bird Nest Drink',
    'Bird Nest Drink',
    'bird-nest-drink',
    'Nước yến bồi bổ sức khỏe, chế biến chuẩn quy trình an toàn thực phẩm.',
    'Nourishing bird nest drinks produced under food safety standards.',
    '/uploads/categories/bird-nest-drink.jpg',
    9,
    TRUE,
    @uid_admin,
    @uid_admin
),
(
    'Chia and Basil Seed',
    'Chia and Basil Seed',
    'chia-and-basil-seed',
    'Thức uống hạt chia và hạt é thanh mát, giàu chất xơ.',
    'Refreshing drinks with chia seeds and basil seeds rich in dietary fiber.',
    '/uploads/categories/chia-and-basil-seed.jpg',
    10,
    TRUE,
    @uid_admin,
    @uid_admin
);

SELECT id INTO @cat_coconut_drink FROM categories WHERE slug = 'coconut-drink' LIMIT 1;
SELECT id INTO @cat_sparkling_drink FROM categories WHERE slug = 'sparkling-drink' LIMIT 1;
SELECT id INTO @cat_fresh_juice FROM categories WHERE slug = 'fresh-juice' LIMIT 1;
SELECT id INTO @cat_milk_drink FROM categories WHERE slug = 'milk-drink' LIMIT 1;
SELECT id INTO @cat_aloe_vera FROM categories WHERE slug = 'aloe-vera' LIMIT 1;
SELECT id INTO @cat_energy_drink FROM categories WHERE slug = 'energy-drink' LIMIT 1;
SELECT id INTO @cat_coffee_drink FROM categories WHERE slug = 'coffee-drink' LIMIT 1;
SELECT id INTO @cat_kombucha FROM categories WHERE slug = 'kombucha' LIMIT 1;
SELECT id INTO @cat_bird_nest_drink FROM categories WHERE slug = 'bird-nest-drink' LIMIT 1;
SELECT id INTO @cat_chia_basil FROM categories WHERE slug = 'chia-and-basil-seed' LIMIT 1;

-- ============================================================
-- 4. SẢN PHẨM (30 SẢN PHẨM KHỚP ẢNH), MAPPING DANH MỤC & ẢNH CHÍNH
-- ============================================================
INSERT INTO products (
    sku, name, name_en, slug,
    short_description, short_description_en,
    description, description_en,
    price, stock_quantity, manufacturer,
    raw_materials, raw_materials_en,
    volume, packing_specification, safety_certificate,
    place_of_origin, shelf_life, sales_locations,
    selling_points, selling_points_en,
    payment_terms, moq, thumbnail_url,
    is_featured, status, created_by, updated_by
) VALUES
-- 1..14: Coconut Drink
(
    'CGF-COC-490-001', 'Coconut Drink', 'Coconut Drink', 'coconut-490ml',
    'Nước dừa tự nhiên đóng chai/lon 490ml thanh mát.', 'Refreshing natural coconut drink 490ml.',
    'Sản phẩm chế biến từ nước dừa tươi chọn lọc, giữ trọn vị ngọt tự nhiên.', 'Processed from selected fresh coconuts retaining natural sweetness.',
    16000.00, 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía tự nhiên.', 'Fresh coconut water, natural cane sugar.',
    '490ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL, FDA',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Giàu điện giải tự nhiên; hỗ trợ OEM/ODM.', 'Rich in natural electrolytes; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut 490ml.png',
    TRUE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-490-002', 'Coconut Drink (Nata de Coco)', 'Coconut Drink with Nata de Coco', 'coconut-490ml-nd',
    'Nước dừa kèm thạch dừa giòn mát 490ml.', 'Coconut drink with chewy nata de coco 490ml.',
    'Kết hợp nước dừa thanh mát và thạch dừa giòn dai tự nhiên.', 'Combines refreshing coconut water with chewy nata de coco.',
    16500.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, thạch dừa, đường mía.', 'Coconut water, nata de coco, cane sugar.',
    '490ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Thạch dừa giòn ngon; hỗ trợ OEM/ODM.', 'Crunchy nata de coco; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut 490ml nđ.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-003', 'Coconut Chocolate', 'Coconut Chocolate', 'coconut-chocolate',
    'Thức uống dừa vị sô-cô-la đậm đà 330ml.', 'Rich chocolate coconut drink 330ml.',
    'Hòa quyện vị dừa béo nhẹ cùng hương sô-cô-la thơm ngon.', 'Blends creamy coconut with smooth chocolate flavor.',
    15000.00, 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước cốt dừa, bột cacao, đường.', 'Coconut milk, cocoa powder, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Hương vị mới lạ; hỗ trợ OEM/ODM.', 'Unique flavor profile; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut chocolate.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-490-004', 'Coconut Chocolate 490ml', 'Coconut Chocolate 490ml', 'coconut-choco490',
    'Thức uống dừa vị sô-cô-la dung tích lớn 490ml.', 'Coconut chocolate drink 490ml bottle.',
    'Phiên bản 490ml tiện lợi cho nhu cầu giải khát suốt ngày dài.', 'Convenient 490ml format for all-day refreshment.',
    17000.00, 14000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước cốt dừa, bột cacao, đường.', 'Coconut milk, cocoa powder, sugar.',
    '490ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Dung tích 490ml tiết kiệm; hỗ trợ OEM/ODM.', 'Value 490ml size; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut choco490.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-005', 'Coconut Mango', 'Coconut Mango', 'coconut-mango',
    'Nước dừa kết hợp hương xoài nhiệt đới 330ml.', 'Tropical mango coconut drink 330ml.',
    'Vị dừa thanh mát hòa quyện nước ép xoài thơm dịu.', 'Refreshing coconut paired with fragrant mango juice.',
    15000.00, 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép xoài, đường.', 'Coconut water, mango juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Hương xoài nhiệt đới tự nhiên; hỗ trợ OEM/ODM.', 'Natural tropical mango aroma; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut mango.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-006', 'Coconut Matcha', 'Coconut Matcha', 'coconut-matcha',
    'Thức uống dừa kết hợp trà xanh matcha 330ml.', 'Coconut drink blended with green tea matcha 330ml.',
    'Vị matcha thanh chát nhẹ cân bằng cùng nước dừa dịu ngọt.', 'Subtle matcha notes balanced with naturally sweet coconut.',
    15500.00, 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, bột trà xanh matcha, đường.', 'Coconut drink, matcha green tea powder, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Xu hướng matcha dừa hiện đại; hỗ trợ OEM/ODM.', 'Modern coconut-matcha blend; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut matcha.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-490-007', 'Coconut Matcha 490ml', 'Coconut Matcha 490ml', 'coconut-matcha490',
    'Thức uống dừa vị matcha dung tích 490ml.', 'Coconut matcha drink 490ml.',
    'Sự kết hợp hài hòa giữa nước dừa và matcha trong chai 490ml.', 'Harmonious blend of coconut and matcha in a 490ml pack.',
    17500.00, 13000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, bột trà xanh matcha, đường.', 'Coconut drink, matcha green tea powder, sugar.',
    '490ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Dung tích 490ml; hỗ trợ OEM/ODM.', '490ml pack; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut matcha490.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-008', 'Coconut Passionfruit', 'Coconut Passionfruit', 'coconut-passionfruit',
    'Nước dừa chanh dây chua ngọt thanh mát 330ml.', 'Tangy-sweet passionfruit coconut drink 330ml.',
    'Chanh dây thơm nồng kết hợp nước dừa giải nhiệt cực đã.', 'Aromatic passionfruit combined with cooling coconut water.',
    15000.00, 17000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép chanh dây, đường.', 'Coconut water, passionfruit juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Chua ngọt hài hòa; hỗ trợ OEM/ODM.', 'Balanced tangy-sweet taste; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut passionfruit.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-009', 'Coconut Pineapple', 'Coconut Pineapple', 'coconut-pineapple',
    'Nước dừa vị dứa (thơm) nhiệt đới 330ml.', 'Tropical pineapple coconut drink 330ml.',
    'Hương vị Piña Colada nhiệt đới từ nước dừa và nước ép dứa.', 'Tropical coconut and pineapple flavor combination.',
    15000.00, 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép dứa, đường.', 'Coconut water, pineapple juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Hương dứa thơm mát; hỗ trợ OEM/ODM.', 'Refreshing pineapple aroma; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut pineapple.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-010', 'Coconut Pistachio', 'Coconut Pistachio', 'coconut-pistachio',
    'Thức uống dừa hương hạt dẻ cười béo bùi 330ml.', 'Nutty pistachio coconut drink 330ml.',
    'Kết hợp nước cốt dừa dịu nhẹ và hương hạt dẻ cười đặc trưng.', 'Combines smooth coconut with rich pistachio notes.',
    16000.00, 12000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước cốt dừa, chiết xuất hạt dẻ cười, đường.', 'Coconut milk, pistachio extract, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Hương hạt dẻ cười độc đáo; hỗ trợ OEM/ODM.', 'Distinctive pistachio flavor; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut pistachio.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-011', 'Coconut Watermelon', 'Coconut Watermelon', 'coconut-watermelon',
    'Nước dừa dưa hấu thanh ngọt giải nhiệt 330ml.', 'Cooling watermelon coconut drink 330ml.',
    'Nước dừa kết hợp nước ép dưa hấu tươi mát cho ngày nắng nóng.', 'Coconut water blended with refreshing watermelon juice.',
    15000.00, 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép dưa hấu, đường.', 'Coconut water, watermelon juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Giải nhiệt nhanh; hỗ trợ OEM/ODM.', 'Instant hydration; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/coconut watermelon.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-012', 'Coconut Drink TC', 'Coconut Drink TC', 'tc',
    'Nước dừa đóng lon dòng TC 330ml.', 'TC line canned coconut drink 330ml.',
    'Dòng sản phẩm nước dừa tiêu chuẩn xuất khẩu.', 'Export-standard coconut beverage line.',
    14500.00, 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía.', 'Fresh coconut water, cane sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Quy cách chuẩn xuất khẩu; hỗ trợ OEM/ODM.', 'Export-ready packaging; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/TC.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-013', 'Coconut Drink TD', 'Coconut Drink TD', 'td',
    'Nước dừa đóng lon dòng TD 330ml.', 'TD line canned coconut drink 330ml.',
    'Dòng sản phẩm nước dừa thanh mát phục vụ phân phối sỉ và xuất khẩu.', 'Refreshing coconut drink for wholesale and export.',
    14500.00, 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía.', 'Fresh coconut water, cane sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Hương vị tự nhiên; hỗ trợ OEM/ODM.', 'Natural flavor; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/TD.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-014', 'Coconut Drink TXM', 'Coconut Drink TXM', 'txm',
    'Nước dừa đóng lon dòng TXM 330ml.', 'TXM line canned coconut drink 330ml.',
    'Nước dừa tươi đóng lon tiện lợi, giữ trọn vị thanh khiết.', 'Convenient canned coconut water preserving pure taste.',
    14500.00, 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía.', 'Fresh coconut water, cane sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Lon 330ml tiện lợi; hỗ trợ OEM/ODM.', 'Convenient 330ml can; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/TXM.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 15..20: Sparkling Drink
(
    'CGF-SPK-330-015', 'Sparkling Mango', 'Sparkling Mango', 'sparkling-mango',
    'Nước trái cây có ga vị xoài 330ml.', 'Sparkling mango fruit drink 330ml.',
    'Bọt ga sảng khoái kết hợp hương xoài chín nhiệt đới.', 'Crisp carbonation paired with ripe tropical mango flavor.',
    15000.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép xoài, đường.', 'Carbonated water, mango juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Ga mịn sảng khoái; hỗ trợ OEM/ODM.', 'Fine refreshing fizz; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Sparkling-mango.png',
    TRUE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-016', 'Sparkling Passionfruit', 'Sparkling Passionfruit', 'sparkling-passionfruit',
    'Nước trái cây có ga vị chanh dây 330ml.', 'Sparkling passionfruit drink 330ml.',
    'Hương chanh dây chua thanh kết hợp ga mát lạnh.', 'Tangy passionfruit aroma with chilled carbonation.',
    15000.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép chanh dây, đường.', 'Carbonated water, passionfruit juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Vị chanh dây tự nhiên; hỗ trợ OEM/ODM.', 'Natural passionfruit notes; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Sparkling-passionfruit.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-017', 'Sparkling Pineapple', 'Sparkling Pineapple', 'sparkling-pineapple',
    'Nước trái cây có ga vị dứa 330ml.', 'Sparkling pineapple drink 330ml.',
    'Vị dứa nhiệt đới tươi mát cùng bọt ga sảng khoái.', 'Fresh tropical pineapple taste with lively carbonation.',
    15000.00, 17000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép dứa, đường.', 'Carbonated water, pineapple juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Sảng khoái tức thì; hỗ trợ OEM/ODM.', 'Instant refreshment; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Sparkling-pineapple.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-018', 'Sparkling Soursop', 'Sparkling Soursop', 'sparkling-soursop',
    'Nước trái cây có ga vị mãng cầu xiêm 330ml.', 'Sparkling soursop drink 330ml.',
    'Hương mãng cầu xiêm đặc trưng miền Nam hòa quyện bọt ga nhẹ.', 'Signature southern soursop flavor with crisp bubbles.',
    15000.00, 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép mãng cầu, đường.', 'Carbonated water, soursop juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Hương mãng cầu độc đáo; hỗ trợ OEM/ODM.', 'Unique soursop profile; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Sparkling-soursop.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-019', 'Sparkling Tamarind', 'Sparkling Tamarind', 'sparkling-tamarind',
    'Nước trái cây có ga vị me 330ml.', 'Sparkling tamarind drink 330ml.',
    'Vị me chua ngọt hài hòa kết hợp bọt ga kích thích vị giác.', 'Balanced sweet-and-sour tamarind with sparkling fizz.',
    15000.00, 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, chiết xuất me, đường.', 'Carbonated water, tamarind extract, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Chua ngọt kích thích vị giác; hỗ trợ OEM/ODM.', 'Zesty sweet-sour taste; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Sparkling-tamarind.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-020', 'Sparkling Watermelon', 'Sparkling Watermelon', 'sparkling-watermelon',
    'Nước trái cây có ga vị dưa hấu 330ml.', 'Sparkling watermelon drink 330ml.',
    'Hương dưa hấu thanh mát kết hợp ga nhẹ giải khát mùa hè.', 'Refreshing watermelon notes with light carbonation.',
    15000.00, 17000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép dưa hấu, đường.', 'Carbonated water, watermelon juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Giải nhiệt sảng khoái; hỗ trợ OEM/ODM.', 'Cooling fizz; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Sparkling-watermelon.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 21..23: Fresh Juice (500ml PET)
(
    'CGF-FJU-500-021', 'Strawberry Juice', 'Strawberry Juice', 'dau-pet-bottle-500ml',
    'Nước ép dâu chai PET 500ml thơm ngọt tự nhiên.', 'Strawberry juice in 500ml PET bottle.',
    'Nước ép dâu tây thanh ngọt đóng chai PET 500ml tiện lợi.', 'Sweet strawberry juice packed in a convenient 500ml PET bottle.',
    16000.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, nước ép dâu cô đặc, đường.', 'Water, concentrated strawberry juice, sugar.',
    '500ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Chai PET 500ml tiện mang theo; hỗ trợ OEM/ODM.', 'Convenient 500ml PET bottle; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/dau Pet bottle 500ml.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-FJU-500-022', 'Watermelon Juice', 'Watermelon Juice', 'dua-hau-pet-bottle-500ml',
    'Nước ép dưa hấu chai PET 500ml thanh mát.', 'Watermelon juice in 500ml PET bottle.',
    'Giữ trọn hương vị dưa hấu tươi mát trong chai PET 500ml.', 'Preserves fresh watermelon taste in a 500ml PET bottle.',
    16000.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, nước ép dưa hấu cô đặc, đường.', 'Water, concentrated watermelon juice, sugar.',
    '500ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Giải nhiệt hiệu quả; hỗ trợ OEM/ODM.', 'Great daily hydration; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/dua hau Pet bottle 500ml.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-FJU-500-023', 'Passionfruit Juice', 'Passionfruit Juice', 'passion-pet-bottle-500ml',
    'Nước ép chanh dây chai PET 500ml chua ngọt dịu nhẹ.', 'Passionfruit juice in 500ml PET bottle.',
    'Thức uống chanh dây thơm mát đóng chai PET 500ml.', 'Refreshing passionfruit drink in a 500ml PET bottle.',
    16000.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, nước ép chanh dây cô đặc, đường.', 'Water, concentrated passionfruit juice, sugar.',
    '500ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Giàu vitamin C; hỗ trợ OEM/ODM.', 'Rich in vitamin C; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/Passion Pet bottle 500ml.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 24: Aloe Vera
(
    'CGF-ALO-500-024', 'Aloe Vera Drink', 'Aloe Vera Drink', 'aloe-pet-bottle-500ml',
    'Nước nha đam nguyên miếng chai PET 500ml.', 'Aloe vera drink with real chunks in 500ml PET bottle.',
    'Nước nha đam thanh mát kết hợp thịt nha đam cắt hạt lựu giòn ngon.', 'Refreshing aloe vera drink with crunchy diced aloe chunks.',
    16000.00, 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, thịt nha đam (20%), đường.', 'Water, aloe vera chunks (20%), sugar.',
    '500ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Thịt nha đam giòn tự nhiên; hỗ trợ OEM/ODM.', 'Naturally crunchy aloe chunks; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/alove Pet bottle 500ml.png',
    TRUE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 25: Milk Drink
(
    'CGF-MLK-330-025', 'Milk Drink', 'Milk Drink', 'milk-drink-2',
    'Thức uống sữa đóng lon 330ml béo nhẹ thơm ngon.', 'Smooth ready-to-drink milk beverage 330ml.',
    'Thức uống sữa tiệt trùng đóng lon tiện lợi cho mọi lứa tuổi.', 'Convenient sterilized canned milk beverage for all ages.',
    15500.00, 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, sữa bột, đường, chất ổn định.', 'Water, milk powder, sugar, stabilizer.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '15 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Vị sữa êm dịu; hỗ trợ OEM/ODM.', 'Mild creamy taste; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/2.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 26: Energy Drink
(
    'CGF-ENG-250-026', 'Energy Drink', 'Energy Drink', 'energy-drink-6',
    'Nước tăng lực bổ sung năng lượng 250ml.', 'Revitalizing energy drink 250ml.',
    'Bổ sung taurine và vitamin giúp tỉnh táo, tràn đầy năng lượng.', 'Formulated with taurine and vitamins for an energy boost.',
    13500.00, 22000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, đường, taurine, vitamin nhóm B.', 'Water, sugar, taurine, B vitamins.',
    '250ml', '24 lon / thùng carton', 'HACCP, ISO 22000',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Tăng lực nhanh; hỗ trợ OEM/ODM.', 'Quick vitality boost; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/6.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 27: Coffee Drink
(
    'CGF-COF-250-027', 'Coffee Drink', 'Coffee Drink', 'coffee-drink-8',
    'Cà phê sữa đóng lon 250ml đậm đà tiện lợi.', 'Ready-to-drink canned coffee 250ml.',
    'Hương cà phê rang xay hài hòa vị sữa dịu nhẹ, mở lon uống ngay.', 'Balanced roasted coffee and smooth milk in a ready-to-drink can.',
    15000.00, 14000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, chiết xuất cà phê, sữa bột, đường.', 'Water, coffee extract, milk powder, sugar.',
    '250ml', '24 lon / thùng carton', 'HACCP, ISO 22000',
    'Việt Nam', '15 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Đậm vị cà phê; hỗ trợ OEM/ODM.', 'Rich coffee aroma; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/8.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 28: Kombucha
(
    'CGF-KMB-330-028', 'Kombucha', 'Kombucha', 'kombucha-9',
    'Trà lên men Kombucha thanh mát 330ml.', 'Fermented Kombucha tea drink 330ml.',
    'Thức uống trà lên men chua ngọt cân bằng, dễ uống mỗi ngày.', 'Balanced tangy-sweet fermented tea beverage for daily refreshment.',
    17500.00, 12000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, dịch lên men trà kombucha, nước ép trái cây, đường.', 'Water, kombucha ferment, fruit juice, sugar.',
    '330ml', '24 lon / thùng carton', 'HACCP, ISO 22000',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Thức uống lên men hiện đại; hỗ trợ OEM/ODM.', 'Modern fermented tea; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/9.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 29: Bird Nest Drink
(
    'CGF-BND-240-029', 'Bird Nest Drink', 'Bird Nest Drink', 'bird-nest-drink-10',
    'Nước yến chưng thanh đạm 240ml.', 'Nourishing bird nest drink 240ml.',
    'Thức uống yến chưng bồi bổ sức khỏe, đóng gói sang trọng tiện dụng.', 'Nourishing bird nest beverage in neat, convenient packaging.',
    28000.00, 10000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, tổ yến chưng, đường phèn.', 'Water, cooked bird nest, rock sugar.',
    '240ml', '24 lon / thùng carton', 'HACCP, ISO 22000',
    'Việt Nam', '18 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Phù hợp biếu tặng & chăm sóc sức khỏe; hỗ trợ OEM/ODM.', 'Ideal for gifting & wellness; OEM/ODM supported.',
    'T/T 30/70', '400 thùng carton', '/uploads/products/10.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),

-- 30: Chia and Basil Seed
(
    'CGF-CBS-290-030', 'Chia and Basil Seed', 'Chia and Basil Seed', 'chia-basil-seed-11',
    'Nước hạt chia và hạt é thanh mát 290ml.', 'Refreshing chia and basil seed drink 290ml.',
    'Kết hợp hạt chia và hạt é giàu chất xơ, giải nhiệt hiệu quả.', 'Combines dietary-fiber-rich chia and basil seeds for cooling hydration.',
    14000.00, 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, hạt chia, hạt é, đường, hương trái cây.', 'Water, chia seeds, basil seeds, sugar, fruit flavor.',
    '290ml', '24 chai / thùng carton', 'HACCP, ISO 22000, HALAL',
    'Việt Nam', '12 tháng kể từ ngày sản xuất', 'Nội địa & Xuất khẩu',
    'Giàu chất xơ tự nhiên; hỗ trợ OEM/ODM.', 'Rich in natural fiber; OEM/ODM supported.',
    'T/T 30/70', '500 thùng carton', '/uploads/products/11.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
);

-- Gán toàn bộ 30 sản phẩm vào đúng danh mục tương ứng
INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_coconut_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-COC-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_sparkling_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-SPK-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_fresh_juice, TRUE FROM products p WHERE p.sku LIKE 'CGF-FJU-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_aloe_vera, TRUE FROM products p WHERE p.sku LIKE 'CGF-ALO-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_milk_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-MLK-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_energy_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-ENG-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_coffee_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-COF-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_kombucha, TRUE FROM products p WHERE p.sku LIKE 'CGF-KMB-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_bird_nest_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-BND-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_chia_basil, TRUE FROM products p WHERE p.sku LIKE 'CGF-CBS-%';

UPDATE product_category_mappings pcm
JOIN categories c ON c.id = pcm.category_id
SET pcm.category_name = c.name,
    pcm.category_name_en = c.name_en;

-- Tự động tạo ảnh chính trong bảng product_images từ thumbnail_url của 30 sản phẩm
INSERT INTO product_images (product_id, image_url, alt_text, sort_order, is_primary)
SELECT p.id, p.thumbnail_url, p.name, 1, TRUE
FROM products p
WHERE p.thumbnail_url IS NOT NULL;

SELECT id INTO @prod_coconut FROM products WHERE sku = 'CGF-COC-490-001' LIMIT 1;

-- ============================================================
-- 5. DỊCH VỤ & ẢNH DỊCH VỤ
-- ============================================================
INSERT INTO services (
    title, title_en, slug,
    short_description, short_description_en,
    content, content_en,
    thumbnail_url, status, sort_order, published_at, created_by, updated_by
) VALUES
(
    'Gia Công Thực Phẩm & Đồ Uống OEM / ODM',
    'OEM / ODM Food & Beverage Manufacturing',
    'gia-cong-thuc-pham-do-uong-oem-odm',
    'Đồng hành cùng doanh nghiệp từ ý tưởng hương vị, thiết kế bao bì đến sản xuất hàng loạt.',
    'Supporting partner brands from flavor concept and packaging design to full-scale production.',
    'Châu Giang Food cung cấp giải pháp sản xuất trọn gói theo tiêu chuẩn an toàn thực phẩm, hỗ trợ linh hoạt theo nhu cầu thị trường nội địa và xuất khẩu.',
    'Chau Giang Food provides end-to-end manufacturing solutions under food safety standards for domestic and export markets.',
    '/uploads/services/oem-odm-service.jpg',
    'PUBLISHED',
    1,
    '2026-11-15 09:00:00',
    @uid_admin,
    @uid_admin
),
(
    'Cung Ứng & Xuất Khẩu Hàng Tiêu Dùng',
    'FMCG Supply & Export Distribution',
    'cung-ung-xuat-khau-hang-tieu-dung',
    'Đáp ứng chứng từ, quy cách đóng gói và lịch giao hàng ổn định cho nhà phân phối.',
    'Reliable documentation, export packaging, and delivery schedules for distributors.',
    'Hỗ trợ chuẩn bị hồ sơ chất lượng, đóng container tiêu chuẩn và điều phối giao hàng đúng tiến độ cho đối tác.',
    'Supports quality documentation, standard container loading, and on-time delivery coordination for partners.',
    '/uploads/services/export-service.jpg',
    'PUBLISHED',
    2,
    '2026-11-20 10:00:00',
    @uid_admin,
    @uid_admin
);

SELECT id INTO @srv_oem FROM services WHERE slug = 'gia-cong-thuc-pham-do-uong-oem-odm' LIMIT 1;

INSERT INTO service_images (service_id, image_url, alt_text, sort_order) VALUES
(@srv_oem, '/uploads/services/production-line-1.jpg', 'Dây chuyền đóng gói tại nhà máy', 1);

-- ============================================================
-- 6. DANH MỤC TIN TỨC & TIN TỨC / SỰ KIỆN
-- ============================================================
INSERT INTO news_categories (
    name, name_en, slug, description, description_en, sort_order, is_active
) VALUES
(
    'Tin Tức Công Ty',
    'Company News',
    'tin-tuc-cong-ty',
    'Hoạt động sản xuất, nâng cấp dây chuyền và thông báo từ Châu Giang Food.',
    'Production milestones, facility upgrades, and announcements from Chau Giang Food.',
    1,
    TRUE
),
(
    'Sự Kiện & Triển Lãm',
    'Events & Exhibitions',
    'su-kien-trien-lam',
    'Các hội chợ ngành thực phẩm, đồ uống và sự kiện kết nối đối tác.',
    'Food and beverage trade shows, exhibitions, and partner networking events.',
    2,
    TRUE
);

SELECT id INTO @ncat_company FROM news_categories WHERE slug = 'tin-tuc-cong-ty' LIMIT 1;
SELECT id INTO @ncat_event FROM news_categories WHERE slug = 'su-kien-trien-lam' LIMIT 1;

INSERT INTO news (
    news_category_id, author_id, title, title_en, slug,
    summary, summary_en, content, content_en,
    image_url, video_url, event_type, status, is_featured, published_at,
    created_by, updated_by
) VALUES
(
    @ncat_company,
    @uid_editor,
    'Châu Giang Food đẩy mạnh chuẩn hóa quy trình sản xuất đồ uống xuất khẩu',
    'Chau Giang Food Strengthens Export Beverage Production Standards',
    'chau-giang-food-day-manh-chuan-hoa-quy-trinh-san-xuat-do-uong-xuat-khau',
    'Tập trung kiểm soát chất lượng nguyên liệu đầu vào và đáp ứng yêu cầu thị trường đối tác.',
    'Focusing on raw material quality control and meeting partner market requirements.',
    'Châu Giang Food tiếp tục tối ưu quy trình kiểm soát chất lượng, nâng cao năng lực đáp ứng đơn hàng nội địa và xuất khẩu với tiêu chuẩn minh bạch, ổn định.',
    'Chau Giang Food continues to refine quality control processes and strengthen fulfillment for domestic and export orders with consistent standards.',
    '/uploads/news/export-standard.jpg',
    NULL,
    'NEWS',
    'PUBLISHED',
    TRUE,
    '2026-11-25 08:00:00',
    @uid_editor,
    @uid_admin
),
(
    @ncat_event,
    @uid_editor,
    'Chương trình kết nối đối tác phân phối thực phẩm & đồ uống cuối năm 2026',
    'Year-End 2026 Food & Beverage Distributor Networking Event',
    'chuong-trinh-ket-noi-doi-tac-phan-phoi-thuc-pham-do-uong-cuoi-nam-2026',
    'Gặp gỡ, dùng thử sản phẩm và trao đổi chính sách hợp tác phân phối, OEM/ODM.',
    'Meet the team, sample products, and discuss distribution and OEM/ODM partnership terms.',
    'Sự kiện dành cho các đơn vị phân phối, bán lẻ và thương hiệu có nhu cầu phát triển dòng sản phẩm đồ uống trái cây và nha đam cho mùa cao điểm.',
    'An event for distributors, retailers, and brands looking to develop fruit and aloe beverage lines for peak season.',
    '/uploads/news/event-2026.jpg',
    NULL,
    'EVENT',
    'PUBLISHED',
    FALSE,
    '2026-12-01 14:00:00',
    @uid_editor,
    @uid_editor
);

-- ============================================================
-- 7. TUYỂN DỤNG & HỒ SƠ ỨNG TUYỂN
-- ============================================================
INSERT INTO recruitment (
    position_code, position_name, position_name_en,
    department, location, employment_type, quantity,
    requirements, requirements_en,
    benefits, benefits_en,
    salary_min, salary_max, deadline, status,
    created_by, updated_by
) VALUES
(
    'QC-2026-01',
    'Nhân Viên Kiểm Soát Chất Lượng (QC)',
    'Quality Control (QC) Specialist',
    'Quality Assurance & Control',
    'KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh',
    'FULL_TIME',
    2,
    'Tốt nghiệp chuyên ngành Công nghệ thực phẩm hoặc liên quan; cẩn thận, nắm cơ bản về vệ sinh an toàn thực phẩm.',
    'Degree in Food Technology or related field; detail-oriented with basic food safety knowledge.',
    'Lương thỏa thuận theo năng lực, phụ cấp cơm trưa, bảo hiểm đầy đủ theo quy định.',
    'Competitive salary, lunch allowance, full statutory insurance.',
    10000000.00,
    14000000.00,
    '2026-12-31',
    'OPEN',
    @uid_admin,
    @uid_admin
),
(
    'EXP-2026-02',
    'Nhân Viên Xuất Nhập Khẩu & Chứng Từ',
    'Import-Export & Documentation Executive',
    'Supply Chain & Export',
    'TP. Hồ Chí Minh',
    'FULL_TIME',
    1,
    'Biết đọc hiểu chứng từ xuất khẩu cơ bản, giao tiếp tiếng Anh ở mức làm việc được, kỹ năng phối hợp tốt.',
    'Familiar with basic export documents, working-level English, strong coordination skills.',
    'Thưởng hiệu quả công việc, môi trường làm việc năng động, cơ hội gắn bó lâu dài.',
    'Performance bonus, collaborative environment, long-term career growth.',
    12000000.00,
    16000000.00,
    '2027-01-15',
    'OPEN',
    @uid_admin,
    @uid_admin
);

SELECT id INTO @rec_qc FROM recruitment WHERE position_code = 'QC-2026-01' LIMIT 1;

INSERT INTO recruitment_applications (
    recruitment_id, full_name, email, phone, cover_letter, cv_url, status, internal_note, reviewed_by, reviewed_at
) VALUES (
    @rec_qc,
    'Phạm Minh Anh',
    'minhanh.qc@example.com',
    '0912345678',
    'Em có 1 năm kinh nghiệm kiểm tra cảm quan và hồ sơ lô hàng thực phẩm.',
    '/uploads/cv/pham-minh-anh-cv.pdf',
    'REVIEWING',
    'Hồ sơ phù hợp vị trí QC, hẹn lịch trao đổi.',
    @uid_admin,
    '2026-12-05 10:15:00'
);

-- ============================================================
-- 8. KHÁCH HÀNG LIÊN HỆ
-- ============================================================
INSERT INTO customers (
    full_name, phone, email, subject, support_info, source_page, status, response_note, responded_by, responded_at
) VALUES
(
    'Công Ty TNHH Thương Mại Nam Phương',
    '0909887766',
    'purchasing@namphuongtrade.vn',
    'Yêu cầu báo giá & MOQ Coconut Drink 490ml',
    'Chúng tôi quan tâm dòng Coconut Drink 490ml và chính sách gia công nhãn riêng cho thị trường miền Nam.',
    '/products/coconut-490ml',
    'ANSWERED',
    'Đã gửi bảng giá tham khảo và liên hệ trao đổi trực tiếp qua điện thoại.',
    @uid_admin,
    '2026-12-05 15:20:00'
),
(
    'Đặng Hoàng Phúc',
    '0938119922',
    'phuc.dang@example.com',
    'Tư vấn sản phẩm Aloe Vera Drink',
    'Cho mình hỏi quy cách thùng và thời gian giao hàng cho đơn thử nghiệm tại TP.HCM.',
    '/contact',
    'UNANSWERED',
    NULL,
    NULL,
    NULL
);

-- ============================================================
-- 9. NỘI DUNG TRANG PUBLIC & CÀI ĐẶT HỆ THỐNG
-- ============================================================
INSERT INTO site_contents (
    section_key, title, title_en, subtitle, subtitle_en,
    content, content_en, media_url, button_text, button_text_en, button_url,
    sort_order, is_active, updated_by
) VALUES
(
    'home_hero',
    'Hương Vị Nhiệt Đới Trong Từng Giọt',
    'Tropical Vibes in Every Sip',
    'Chế biến và phân phối thực phẩm, đồ uống chất lượng cho nội địa và xuất khẩu.',
    'Processing and distributing quality food and beverages for domestic and export markets.',
    'Châu Giang Food đồng hành cùng đối tác với nguồn nguyên liệu chọn lọc và quy trình sản xuất chuẩn hóa.',
    'Chau Giang Food partners with clients through selected ingredients and standardized production.',
    '/uploads/sections/hero-banner.jpg',
    'Khám phá sản phẩm',
    'Explore Products',
    '/products',
    1,
    TRUE,
    @uid_admin
),
(
    'home_about',
    'Về Châu Giang Food',
    'About Chau Giang Food',
    'Uy tín - Chất lượng - Đồng hành phát triển',
    'Trust - Quality - Sustainable Partnership',
    'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang tập trung phát triển các dòng sản phẩm đồ uống và thực phẩm đáp ứng tiêu chuẩn chất lượng cao.',
    'Chau Giang Food Processing Trade Co., Ltd focuses on developing beverage and food products that meet high quality standards.',
    '/uploads/sections/about-us.jpg',
    'Tìm hiểu thêm',
    'Learn More',
    '/about',
    2,
    TRUE,
    @uid_admin
);

INSERT INTO site_settings (setting_key, setting_value, setting_type, description, updated_by) VALUES
('contact_email', 'chaugiangfood@gmail.com', 'TEXT', 'Email liên hệ', @uid_admin),
('contact_phone', '+(84) 903 722 771', 'TEXT', 'Số điện thoại liên hệ', @uid_admin),
('contact_address', 'KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh', 'TEXT', 'Địa chỉ công ty', @uid_admin),
('website_url', 'https://chaugiangfood.com', 'URL', 'Website chính thức', @uid_admin);

-- ============================================================
-- 10. NHẬT KÝ HOẠT ĐỘNG MẪU
-- ============================================================
INSERT INTO activity_logs (
    user_id, action, entity_type, entity_id, description, ip_address, user_agent
) VALUES (
    @uid_admin,
    'CREATE_PRODUCT',
    'products',
    @prod_coconut,
    'Tạo sản phẩm Coconut Drink 490ml',
    '127.0.0.1',
    'Mozilla/5.0 SeedScript'
);