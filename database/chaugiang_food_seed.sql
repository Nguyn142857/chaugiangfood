-- ============================================================
-- CHAUGIANG FOOD - SEED DATA
-- Chạy sau schema.sql. Chạy được nhiều lần.
-- Yêu cầu: MySQL 8.0+
-- ============================================================

USE chaugiang_food;
SET NAMES utf8mb4;

-- Tắt safe update mode để các UPDATE ... JOIN bên dưới chạy được
SET SQL_SAFE_UPDATES = 0;

SET @uid_super = NULL;
SET @uid_admin = NULL;
SET @uid_editor = NULL;
SET @uid_vn_admin = NULL;
SET @role_super = NULL;
SET @role_admin = NULL;
SET @role_editor = NULL;

-- ============================================================
-- 1. TÀI KHOẢN QUẢN TRỊ MẪU
-- ============================================================
START TRANSACTION;

INSERT INTO users (
    full_name, email, password_hash, phone, position, avatar_url,
    is_active, must_change_password, last_login_at
) VALUES
(
    'Nguyễn Văn Quản Trị',
    'superadmin@chaugiangfood.com',
    '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW',
    '0903722771',
    'System Administrator',
    '/uploads/avatars/super-admin.jpg',
    TRUE, TRUE, NULL
),
(
    'Nguyễn Văn Nguyễn',
    'Vn14122006@gmail.com',
    '$2b$12$Jkyt4NxzwbtjoA/9uJooKO7skQ4/51LqEfQBTixHc1Ud1DlvKNJxK',
    '0903722771',
    'System Administrator',
    '/uploads/avatars/super-admin.jpg',
    TRUE, TRUE, NULL
),
(
    'Trần Minh Khoa',
    'admin@chaugiangfood.com',
    '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW',
    '0353960786',
    'Operations & Export Manager',
    '/uploads/avatars/admin-khoa.jpg',
    TRUE, TRUE, NULL
),
(
    'Lê Thu Thảo',
    'editor@chaugiangfood.com',
    '$2a$12$R9h/cIPz0gi.URNNX3kh2OPST9/PgBkqquzi.Ss7KIUgO2t0jWMUW',
    '0908112233',
    'Content & Marketing Editor',
    '/uploads/avatars/editor-thao.jpg',
    TRUE, TRUE, NULL
)
ON DUPLICATE KEY UPDATE
    full_name = VALUES(full_name),
    phone = VALUES(phone),
    position = VALUES(position),
    avatar_url = VALUES(avatar_url);

SELECT id INTO @uid_super FROM users WHERE email = 'superadmin@chaugiangfood.com' LIMIT 1;
SELECT id INTO @uid_admin FROM users WHERE email = 'admin@chaugiangfood.com' LIMIT 1;
SELECT id INTO @uid_editor FROM users WHERE email = 'editor@chaugiangfood.com' LIMIT 1;
SELECT id INTO @uid_vn_admin FROM users WHERE email = 'Vn14122006@gmail.com' LIMIT 1;

SELECT id INTO @role_super FROM roles WHERE code = 'SUPER_ADMIN' LIMIT 1;
SELECT id INTO @role_admin FROM roles WHERE code = 'ADMIN' LIMIT 1;
SELECT id INTO @role_editor FROM roles WHERE code = 'EDITOR' LIMIT 1;

INSERT IGNORE INTO user_roles (user_id, role_id, assigned_by) VALUES
(@uid_super, @role_super, @uid_super),
(@uid_admin, @role_admin, @uid_super),
(@uid_vn_admin, @role_admin, @uid_super),
(@uid_editor, @role_editor, @uid_admin);

-- ============================================================
-- 2. DANH MỤC SẢN PHẨM
-- ============================================================
INSERT INTO categories (
    name, name_en, slug, description, description_en, image_url, sort_order, is_active, created_by, updated_by
) VALUES
('Nước Dừa','Coconut Drink','coconut-drink',
 'Các dòng thức uống từ dừa tự nhiên thanh mát, giàu điện giải.',
 'Refreshing natural coconut beverages rich in electrolytes.',
 '/uploads/categories/coconut-drink.jpg',1,TRUE,@uid_admin,@uid_admin),
('Nước Uống Có Ga','Sparkling Drink','sparkling-drink',
 'Đồ uống có ga trái cây sảng khoái, hương vị nhiệt đới.',
 'Refreshing fruit sparkling beverages with tropical flavors.',
 '/uploads/categories/sparkling-drink.jpg',2,TRUE,@uid_admin,@uid_admin),
('Nước Ép Trái Cây','Fresh Juice','fresh-juice',
 'Nước ép trái cây thơm ngon, giữ trọn hương vị tự nhiên.',
 'Flavorful fruit juices retaining natural fruit taste.',
 '/uploads/categories/fresh-juice.jpg',3,TRUE,@uid_admin,@uid_admin),
('Thức Uống Sữa','Milk Drink','milk-drink',
 'Thức uống sữa và sữa kết hợp hương vị trái cây, ca cao, vani.',
 'Milk beverages blended with fruit, cocoa, or vanilla flavors.',
 '/uploads/categories/milk-drink.jpg',4,TRUE,@uid_admin,@uid_admin),
('Nước Nha Đam','Aloe Vera','aloe-vera',
 'Nước nha đam thanh mát kèm thịt nha đam giòn tự nhiên.',
 'Refreshing aloe vera drinks with natural crisp aloe chunks.',
 '/uploads/categories/aloe-vera.jpg',5,TRUE,@uid_admin,@uid_admin),
('Nước Tăng Lực','Energy Drink','energy-drink',
 'Nước tăng lực bổ sung năng lượng và vitamin cho ngày năng động.',
 'Energy drinks formulated with vitality ingredients and vitamins.',
 '/uploads/categories/energy-drink.jpg',6,TRUE,@uid_admin,@uid_admin),
('Cà Phê Đóng Lon','Coffee Drink','coffee-drink',
 'Thức uống cà phê đóng lon/chai tiện lợi, đậm đà hương vị.',
 'Convenient ready-to-drink coffee beverages with rich aroma.',
 '/uploads/categories/coffee-drink.jpg',7,TRUE,@uid_admin,@uid_admin),
('Trà Lên Men Kombucha','Kombucha','kombucha',
 'Trà lên men kombucha chua ngọt cân bằng, thanh mát.',
 'Fermented kombucha tea beverages with a balanced tangy-sweet taste.',
 '/uploads/categories/kombucha.jpg',8,TRUE,@uid_admin,@uid_admin),
('Nước Yến','Bird Nest Drink','bird-nest-drink',
 'Nước yến bồi bổ sức khỏe, chế biến chuẩn quy trình an toàn thực phẩm.',
 'Nourishing bird nest drinks produced under food safety standards.',
 '/uploads/categories/bird-nest-drink.jpg',9,TRUE,@uid_admin,@uid_admin),
('Nước Hạt Chia & Hạt É','Chia and Basil Seed','chia-and-basil-seed',
 'Thức uống hạt chia và hạt é thanh mát, giàu chất xơ.',
 'Refreshing drinks with chia seeds and basil seeds rich in dietary fiber.',
 '/uploads/categories/chia-and-basil-seed.jpg',10,TRUE,@uid_admin,@uid_admin)
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    name_en = VALUES(name_en),
    description = VALUES(description),
    description_en = VALUES(description_en),
    image_url = VALUES(image_url),
    sort_order = VALUES(sort_order),
    is_active = VALUES(is_active),
    updated_by = VALUES(updated_by);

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
-- 3. SẢN PHẨM (30 sản phẩm)
-- ============================================================
INSERT INTO products (
    sku, name, name_en, slug,
    short_description, short_description_en,
    description, description_en,
    price, currency, price_visibility, stock_quantity, manufacturer,
    raw_materials, raw_materials_en,
    volume_ml, packing_specification, packing_specification_en,
    place_of_origin, place_of_origin_en,
    shelf_life_months, sales_locations, sales_locations_en,
    selling_points, selling_points_en,
    payment_terms, moq_quantity, moq_unit, thumbnail_url,
    is_featured, status, created_by, updated_by
) VALUES
-- 1..14: Nước Dừa
(
    'CGF-COC-490-001', 'Nước Dừa 490ml', 'Coconut Drink 490ml', 'coconut-490ml',
    'Nước dừa tự nhiên đóng chai/lon 490ml thanh mát.', 'Refreshing natural coconut drink 490ml.',
    'Sản phẩm chế biến từ nước dừa tươi chọn lọc, giữ trọn vị ngọt tự nhiên.', 'Processed from selected fresh coconuts retaining natural sweetness.',
    16000.00, 'VND', 'HIDDEN', 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía tự nhiên.', 'Fresh coconut water, natural cane sugar.',
    490, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Giàu điện giải tự nhiên; hỗ trợ OEM/ODM.', 'Rich in natural electrolytes; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut 490ml.png',
    TRUE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-490-002', 'Nước Dừa Thạch Dừa 490ml', 'Coconut Drink with Nata de Coco 490ml', 'coconut-490ml-nd',
    'Nước dừa kèm thạch dừa giòn mát 490ml.', 'Coconut drink with chewy nata de coco 490ml.',
    'Kết hợp nước dừa thanh mát và thạch dừa giòn dai tự nhiên.', 'Combines refreshing coconut water with chewy nata de coco.',
    16500.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, thạch dừa, đường mía.', 'Coconut water, nata de coco, cane sugar.',
    490, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Thạch dừa giòn ngon; hỗ trợ OEM/ODM.', 'Crunchy nata de coco; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut 490ml nđ.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-003', 'Nước Dừa Vị Sô-cô-la 330ml', 'Coconut Chocolate 330ml', 'coconut-chocolate',
    'Thức uống dừa vị sô-cô-la đậm đà 330ml.', 'Rich chocolate coconut drink 330ml.',
    'Hòa quyện vị dừa béo nhẹ cùng hương sô-cô-la thơm ngon.', 'Blends creamy coconut with smooth chocolate flavor.',
    15000.00, 'VND', 'HIDDEN', 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước cốt dừa, bột cacao, đường.', 'Coconut milk, cocoa powder, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Hương vị mới lạ; hỗ trợ OEM/ODM.', 'Unique flavor profile; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut chocolate.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-490-004', 'Nước Dừa Vị Sô-cô-la 490ml', 'Coconut Chocolate 490ml', 'coconut-choco490',
    'Thức uống dừa vị sô-cô-la dung tích lớn 490ml.', 'Coconut chocolate drink 490ml bottle.',
    'Phiên bản 490ml tiện lợi cho nhu cầu giải khát suốt ngày dài.', 'Convenient 490ml format for all-day refreshment.',
    17000.00, 'VND', 'HIDDEN', 14000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước cốt dừa, bột cacao, đường.', 'Coconut milk, cocoa powder, sugar.',
    490, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Dung tích 490ml tiết kiệm; hỗ trợ OEM/ODM.', 'Value 490ml size; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut choco490.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-005', 'Nước Dừa Vị Xoài 330ml', 'Coconut Mango 330ml', 'coconut-mango',
    'Nước dừa kết hợp hương xoài nhiệt đới 330ml.', 'Tropical mango coconut drink 330ml.',
    'Vị dừa thanh mát hòa quyện nước ép xoài thơm dịu.', 'Refreshing coconut paired with fragrant mango juice.',
    15000.00, 'VND', 'HIDDEN', 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép xoài, đường.', 'Coconut water, mango juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Hương xoài nhiệt đới tự nhiên; hỗ trợ OEM/ODM.', 'Natural tropical mango aroma; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut mango.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-006', 'Nước Dừa Vị Matcha 330ml', 'Coconut Matcha 330ml', 'coconut-matcha',
    'Thức uống dừa kết hợp trà xanh matcha 330ml.', 'Coconut drink blended with green tea matcha 330ml.',
    'Vị matcha thanh chát nhẹ cân bằng cùng nước dừa dịu ngọt.', 'Subtle matcha notes balanced with naturally sweet coconut.',
    15500.00, 'VND', 'HIDDEN', 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, bột trà xanh matcha, đường.', 'Coconut drink, matcha green tea powder, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Xu hướng matcha dừa hiện đại; hỗ trợ OEM/ODM.', 'Modern coconut-matcha blend; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut matcha.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-490-007', 'Nước Dừa Vị Matcha 490ml', 'Coconut Matcha 490ml', 'coconut-matcha490',
    'Thức uống dừa vị matcha dung tích 490ml.', 'Coconut matcha drink 490ml.',
    'Sự kết hợp hài hòa giữa nước dừa và matcha trong chai 490ml.', 'Harmonious blend of coconut and matcha in a 490ml pack.',
    17500.00, 'VND', 'HIDDEN', 13000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, bột trà xanh matcha, đường.', 'Coconut drink, matcha green tea powder, sugar.',
    490, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Dung tích 490ml; hỗ trợ OEM/ODM.', '490ml pack; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut matcha490.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-008', 'Nước Dừa Chanh Dây 330ml', 'Coconut Passionfruit 330ml', 'coconut-passionfruit',
    'Nước dừa chanh dây chua ngọt thanh mát 330ml.', 'Tangy-sweet passionfruit coconut drink 330ml.',
    'Chanh dây thơm nồng kết hợp nước dừa giải nhiệt cực đã.', 'Aromatic passionfruit combined with cooling coconut water.',
    15000.00, 'VND', 'HIDDEN', 17000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép chanh dây, đường.', 'Coconut water, passionfruit juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Chua ngọt hài hòa; hỗ trợ OEM/ODM.', 'Balanced tangy-sweet taste; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut passionfruit.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-009', 'Nước Dừa Vị Dứa 330ml', 'Coconut Pineapple 330ml', 'coconut-pineapple',
    'Nước dừa vị dứa (thơm) nhiệt đới 330ml.', 'Tropical pineapple coconut drink 330ml.',
    'Hương vị Piña Colada nhiệt đới từ nước dừa và nước ép dứa.', 'Tropical coconut and pineapple flavor combination.',
    15000.00, 'VND', 'HIDDEN', 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép dứa, đường.', 'Coconut water, pineapple juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Hương dứa thơm mát; hỗ trợ OEM/ODM.', 'Refreshing pineapple aroma; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut pineapple.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-010', 'Nước Dừa Hạt Dẻ Cười 330ml', 'Coconut Pistachio 330ml', 'coconut-pistachio',
    'Thức uống dừa hương hạt dẻ cười béo bùi 330ml.', 'Nutty pistachio coconut drink 330ml.',
    'Kết hợp nước cốt dừa dịu nhẹ và hương hạt dẻ cười đặc trưng.', 'Combines smooth coconut with rich pistachio notes.',
    16000.00, 'VND', 'HIDDEN', 12000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước cốt dừa, chiết xuất hạt dẻ cười, đường.', 'Coconut milk, pistachio extract, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Hương hạt dẻ cười độc đáo; hỗ trợ OEM/ODM.', 'Distinctive pistachio flavor; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut pistachio.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-011', 'Nước Dừa Dưa Hấu 330ml', 'Coconut Watermelon 330ml', 'coconut-watermelon',
    'Nước dừa dưa hấu thanh ngọt giải nhiệt 330ml.', 'Cooling watermelon coconut drink 330ml.',
    'Nước dừa kết hợp nước ép dưa hấu tươi mát cho ngày nắng nóng.', 'Coconut water blended with refreshing watermelon juice.',
    15000.00, 'VND', 'HIDDEN', 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa, nước ép dưa hấu, đường.', 'Coconut water, watermelon juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Giải nhiệt nhanh; hỗ trợ OEM/ODM.', 'Instant hydration; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/coconut watermelon.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-012', 'Nước Dừa Đóng Lon TC 330ml', 'Coconut Drink TC 330ml', 'tc',
    'Nước dừa đóng lon dòng TC 330ml.', 'TC line canned coconut drink 330ml.',
    'Dòng sản phẩm nước dừa tiêu chuẩn xuất khẩu.', 'Export-standard coconut beverage line.',
    14500.00, 'VND', 'HIDDEN', 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía.', 'Fresh coconut water, cane sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Quy cách chuẩn xuất khẩu; hỗ trợ OEM/ODM.', 'Export-ready packaging; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/TC.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-013', 'Nước Dừa Đóng Lon TD 330ml', 'Coconut Drink TD 330ml', 'td',
    'Nước dừa đóng lon dòng TD 330ml.', 'TD line canned coconut drink 330ml.',
    'Dòng sản phẩm nước dừa thanh mát phục vụ phân phối sỉ và xuất khẩu.', 'Refreshing coconut drink for wholesale and export.',
    14500.00, 'VND', 'HIDDEN', 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía.', 'Fresh coconut water, cane sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Hương vị tự nhiên; hỗ trợ OEM/ODM.', 'Natural flavor; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/TD.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-COC-330-014', 'Nước Dừa Đóng Lon TXM 330ml', 'Coconut Drink TXM 330ml', 'txm',
    'Nước dừa đóng lon dòng TXM 330ml.', 'TXM line canned coconut drink 330ml.',
    'Nước dừa tươi đóng lon tiện lợi, giữ trọn vị thanh khiết.', 'Convenient canned coconut water preserving pure taste.',
    14500.00, 'VND', 'HIDDEN', 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước dừa tươi, đường mía.', 'Fresh coconut water, cane sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Lon 330ml tiện lợi; hỗ trợ OEM/ODM.', 'Convenient 330ml can; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/TXM.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 15..20: Nước Uống Có Ga
(
    'CGF-SPK-330-015', 'Nước Trái Cây Có Ga Vị Xoài 330ml', 'Sparkling Mango 330ml', 'sparkling-mango',
    'Nước trái cây có ga vị xoài 330ml.', 'Sparkling mango fruit drink 330ml.',
    'Bọt ga sảng khoái kết hợp hương xoài chín nhiệt đới.', 'Crisp carbonation paired with ripe tropical mango flavor.',
    15000.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép xoài, đường.', 'Carbonated water, mango juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Ga mịn sảng khoái; hỗ trợ OEM/ODM.', 'Fine refreshing fizz; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Sparkling-mango.png',
    TRUE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-016', 'Nước Trái Cây Có Ga Vị Chanh Dây 330ml', 'Sparkling Passionfruit 330ml', 'sparkling-passionfruit',
    'Nước trái cây có ga vị chanh dây 330ml.', 'Sparkling passionfruit drink 330ml.',
    'Hương chanh dây chua thanh kết hợp ga mát lạnh.', 'Tangy passionfruit aroma with chilled carbonation.',
    15000.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép chanh dây, đường.', 'Carbonated water, passionfruit juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Vị chanh dây tự nhiên; hỗ trợ OEM/ODM.', 'Natural passionfruit notes; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Sparkling-passionfruit.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-017', 'Nước Trái Cây Có Ga Vị Dứa 330ml', 'Sparkling Pineapple 330ml', 'sparkling-pineapple',
    'Nước trái cây có ga vị dứa 330ml.', 'Sparkling pineapple drink 330ml.',
    'Vị dứa nhiệt đới tươi mát cùng bọt ga sảng khoái.', 'Fresh tropical pineapple taste with lively carbonation.',
    15000.00, 'VND', 'HIDDEN', 17000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép dứa, đường.', 'Carbonated water, pineapple juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Sảng khoái tức thì; hỗ trợ OEM/ODM.', 'Instant refreshment; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Sparkling-pineapple.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-018', 'Nước Trái Cây Có Ga Vị Mãng Cầu 330ml', 'Sparkling Soursop 330ml', 'sparkling-soursop',
    'Nước trái cây có ga vị mãng cầu xiêm 330ml.', 'Sparkling soursop drink 330ml.',
    'Hương mãng cầu xiêm đặc trưng miền Nam hòa quyện bọt ga nhẹ.', 'Signature southern soursop flavor with crisp bubbles.',
    15000.00, 'VND', 'HIDDEN', 16000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép mãng cầu, đường.', 'Carbonated water, soursop juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Hương mãng cầu độc đáo; hỗ trợ OEM/ODM.', 'Unique soursop profile; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Sparkling-soursop.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-019', 'Nước Trái Cây Có Ga Vị Me 330ml', 'Sparkling Tamarind 330ml', 'sparkling-tamarind',
    'Nước trái cây có ga vị me 330ml.', 'Sparkling tamarind drink 330ml.',
    'Vị me chua ngọt hài hòa kết hợp bọt ga kích thích vị giác.', 'Balanced sweet-and-sour tamarind with sparkling fizz.',
    15000.00, 'VND', 'HIDDEN', 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, chiết xuất me, đường.', 'Carbonated water, tamarind extract, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Chua ngọt kích thích vị giác; hỗ trợ OEM/ODM.', 'Zesty sweet-sour taste; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Sparkling-tamarind.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-SPK-330-020', 'Nước Trái Cây Có Ga Vị Dưa Hấu 330ml', 'Sparkling Watermelon 330ml', 'sparkling-watermelon',
    'Nước trái cây có ga vị dưa hấu 330ml.', 'Sparkling watermelon drink 330ml.',
    'Hương dưa hấu thanh mát kết hợp ga nhẹ giải khát mùa hè.', 'Refreshing watermelon notes with light carbonation.',
    15000.00, 'VND', 'HIDDEN', 17000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước bão hòa CO2, nước ép dưa hấu, đường.', 'Carbonated water, watermelon juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Giải nhiệt sảng khoái; hỗ trợ OEM/ODM.', 'Cooling fizz; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Sparkling-watermelon.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 21..23: Nước Ép Trái Cây (PET 500ml)
(
    'CGF-FJU-500-021', 'Nước Ép Dâu Chai PET 500ml', 'Strawberry Juice PET 500ml', 'dau-pet-bottle-500ml',
    'Nước ép dâu chai PET 500ml thơm ngọt tự nhiên.', 'Strawberry juice in 500ml PET bottle.',
    'Nước ép dâu tây thanh ngọt đóng chai PET 500ml tiện lợi.', 'Sweet strawberry juice packed in a convenient 500ml PET bottle.',
    16000.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, nước ép dâu cô đặc, đường.', 'Water, concentrated strawberry juice, sugar.',
    500, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Chai PET 500ml tiện mang theo; hỗ trợ OEM/ODM.', 'Convenient 500ml PET bottle; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/dau Pet bottle 500ml.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-FJU-500-022', 'Nước Ép Dưa Hấu Chai PET 500ml', 'Watermelon Juice PET 500ml', 'dua-hau-pet-bottle-500ml',
    'Nước ép dưa hấu chai PET 500ml thanh mát.', 'Watermelon juice in 500ml PET bottle.',
    'Giữ trọn hương vị dưa hấu tươi mát trong chai PET 500ml.', 'Preserves fresh watermelon taste in a 500ml PET bottle.',
    16000.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, nước ép dưa hấu cô đặc, đường.', 'Water, concentrated watermelon juice, sugar.',
    500, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Giải nhiệt hiệu quả; hỗ trợ OEM/ODM.', 'Great daily hydration; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/dua hau Pet bottle 500ml.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
(
    'CGF-FJU-500-023', 'Nước Ép Chanh Dây Chai PET 500ml', 'Passionfruit Juice PET 500ml', 'passion-pet-bottle-500ml',
    'Nước ép chanh dây chai PET 500ml chua ngọt dịu nhẹ.', 'Passionfruit juice in 500ml PET bottle.',
    'Thức uống chanh dây thơm mát đóng chai PET 500ml.', 'Refreshing passionfruit drink in a 500ml PET bottle.',
    16000.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, nước ép chanh dây cô đặc, đường.', 'Water, concentrated passionfruit juice, sugar.',
    500, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Giàu vitamin C; hỗ trợ OEM/ODM.', 'Rich in vitamin C; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/Passion Pet bottle 500ml.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 24: Nước Nha Đam
(
    'CGF-ALO-500-024', 'Nước Nha Đam Nguyên Miếng 500ml', 'Aloe Vera Drink 500ml', 'aloe-pet-bottle-500ml',
    'Nước nha đam nguyên miếng chai PET 500ml.', 'Aloe vera drink with real chunks in 500ml PET bottle.',
    'Nước nha đam thanh mát kết hợp thịt nha đam cắt hạt lựu giòn ngon.', 'Refreshing aloe vera drink with crunchy diced aloe chunks.',
    16000.00, 'VND', 'HIDDEN', 20000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, thịt nha đam (20%), đường.', 'Water, aloe vera chunks (20%), sugar.',
    500, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Thịt nha đam giòn tự nhiên; hỗ trợ OEM/ODM.', 'Naturally crunchy aloe chunks; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/aloe Pet bottle 500ml.png',
    TRUE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 25: Thức Uống Sữa
(
    'CGF-MLK-330-025', 'Thức Uống Sữa Tiệt Trùng 330ml', 'Milk Drink 330ml', 'milk-drink-2',
    'Thức uống sữa đóng lon 330ml béo nhẹ thơm ngon.', 'Smooth ready-to-drink milk beverage 330ml.',
    'Thức uống sữa tiệt trùng đóng lon tiện lợi cho mọi lứa tuổi.', 'Convenient sterilized canned milk beverage for all ages.',
    15500.00, 'VND', 'HIDDEN', 15000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, sữa bột, đường, chất ổn định.', 'Water, milk powder, sugar, stabilizer.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    15, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Vị sữa êm dịu; hỗ trợ OEM/ODM.', 'Mild creamy taste; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/2.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 26: Nước Tăng Lực
(
    'CGF-ENG-250-026', 'Nước Tăng Lực Vitamin 250ml', 'Energy Drink 250ml', 'energy-drink-6',
    'Nước tăng lực bổ sung năng lượng 250ml.', 'Revitalizing energy drink 250ml.',
    'Bổ sung taurine và vitamin giúp tỉnh táo, tràn đầy năng lượng.', 'Formulated with taurine and vitamins for an energy boost.',
    13500.00, 'VND', 'HIDDEN', 22000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, đường, taurine, vitamin nhóm B.', 'Water, sugar, taurine, B vitamins.',
    250, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Tăng lực nhanh; hỗ trợ OEM/ODM.', 'Quick vitality boost; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/6.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 27: Cà Phê Đóng Lon
(
    'CGF-COF-250-027', 'Cà Phê Sữa Đóng Lon 250ml', 'Coffee Drink 250ml', 'coffee-drink-8',
    'Cà phê sữa đóng lon 250ml đậm đà tiện lợi.', 'Ready-to-drink canned coffee 250ml.',
    'Hương cà phê rang xay hài hòa vị sữa dịu nhẹ, mở lon uống ngay.', 'Balanced roasted coffee and smooth milk in a ready-to-drink can.',
    15000.00, 'VND', 'HIDDEN', 14000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, chiết xuất cà phê, sữa bột, đường.', 'Water, coffee extract, milk powder, sugar.',
    250, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    15, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Đậm vị cà phê; hỗ trợ OEM/ODM.', 'Rich coffee aroma; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/8.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 28: Kombucha
(
    'CGF-KMB-330-028', 'Trà Lên Men Kombucha 330ml', 'Kombucha 330ml', 'kombucha-9',
    'Trà lên men Kombucha thanh mát 330ml.', 'Fermented Kombucha tea drink 330ml.',
    'Thức uống trà lên men chua ngọt cân bằng, dễ uống mỗi ngày.', 'Balanced tangy-sweet fermented tea beverage for daily refreshment.',
    17500.00, 'VND', 'HIDDEN', 12000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, dịch lên men trà kombucha, nước ép trái cây, đường.', 'Water, kombucha ferment, fruit juice, sugar.',
    330, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Thức uống lên men hiện đại; hỗ trợ OEM/ODM.', 'Modern fermented tea; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/9.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 29: Nước Yến
(
    'CGF-BND-240-029', 'Nước Yến Chưng Đường Phèn 240ml', 'Bird Nest Drink 240ml', 'bird-nest-drink-10',
    'Nước yến chưng thanh đạm 240ml.', 'Nourishing bird nest drink 240ml.',
    'Thức uống yến chưng bồi bổ sức khỏe, đóng gói sang trọng tiện dụng.', 'Nourishing bird nest beverage in neat, convenient packaging.',
    28000.00, 'VND', 'HIDDEN', 10000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, tổ yến chưng, đường phèn.', 'Water, cooked bird nest, rock sugar.',
    240, '24 lon / thùng carton', '24 cans / carton',
    'Việt Nam', 'Vietnam',
    18, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Phù hợp biếu tặng & chăm sóc sức khỏe; hỗ trợ OEM/ODM.', 'Ideal for gifting & wellness; OEM/ODM supported.',
    'T/T 30/70', 400, 'CARTON', '/uploads/products/10.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
),
-- 30: Hạt Chia & Hạt É
(
    'CGF-CBS-290-030', 'Nước Hạt Chia & Hạt É 290ml', 'Chia and Basil Seed Drink 290ml', 'chia-basil-seed-11',
    'Nước hạt chia và hạt é thanh mát 290ml.', 'Refreshing chia and basil seed drink 290ml.',
    'Kết hợp hạt chia và hạt é giàu chất xơ, giải nhiệt hiệu quả.', 'Combines dietary-fiber-rich chia and basil seeds for cooling hydration.',
    14000.00, 'VND', 'HIDDEN', 18000, 'Công Ty TNHH Chế Biến Thương Mại Thực Phẩm Châu Giang',
    'Nước, hạt chia, hạt é, đường, hương trái cây.', 'Water, chia seeds, basil seeds, sugar, fruit flavor.',
    290, '24 chai / thùng carton', '24 bottles / carton',
    'Việt Nam', 'Vietnam',
    12, 'Nội địa & Xuất khẩu', 'Domestic & Export',
    'Giàu chất xơ tự nhiên; hỗ trợ OEM/ODM.', 'Rich in natural fiber; OEM/ODM supported.',
    'T/T 30/70', 500, 'CARTON', '/uploads/products/11.png',
    FALSE, 'ACTIVE', @uid_admin, @uid_admin
)
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    name_en = VALUES(name_en),
    slug = VALUES(slug),
    short_description = VALUES(short_description),
    short_description_en = VALUES(short_description_en),
    description = VALUES(description),
    description_en = VALUES(description_en),
    price = VALUES(price),
    currency = VALUES(currency),
    price_visibility = VALUES(price_visibility),
    stock_quantity = VALUES(stock_quantity),
    manufacturer = VALUES(manufacturer),
    raw_materials = VALUES(raw_materials),
    raw_materials_en = VALUES(raw_materials_en),
    volume_ml = VALUES(volume_ml),
    packing_specification = VALUES(packing_specification),
    packing_specification_en = VALUES(packing_specification_en),
    place_of_origin = VALUES(place_of_origin),
    place_of_origin_en = VALUES(place_of_origin_en),
    shelf_life_months = VALUES(shelf_life_months),
    sales_locations = VALUES(sales_locations),
    sales_locations_en = VALUES(sales_locations_en),
    selling_points = VALUES(selling_points),
    selling_points_en = VALUES(selling_points_en),
    payment_terms = VALUES(payment_terms),
    moq_quantity = VALUES(moq_quantity),
    moq_unit = VALUES(moq_unit),
    thumbnail_url = VALUES(thumbnail_url),
    is_featured = VALUES(is_featured),
    status = VALUES(status),
    updated_by = VALUES(updated_by);

-- ============================================================
-- 3.1 GÁN DANH MỤC CHÍNH (2 bước)
-- ============================================================
UPDATE product_category_mappings pcm
JOIN products p ON p.id = pcm.product_id
SET pcm.is_primary = FALSE
WHERE p.sku LIKE 'CGF-%';

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_coconut_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-COC-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_sparkling_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-SPK-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_fresh_juice, TRUE FROM products p WHERE p.sku LIKE 'CGF-FJU-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_aloe_vera, TRUE FROM products p WHERE p.sku LIKE 'CGF-ALO-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_milk_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-MLK-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_energy_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-ENG-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_coffee_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-COF-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_kombucha, TRUE FROM products p WHERE p.sku LIKE 'CGF-KMB-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_bird_nest_drink, TRUE FROM products p WHERE p.sku LIKE 'CGF-BND-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

INSERT INTO product_category_mappings (product_id, category_id, is_primary)
SELECT p.id, @cat_chia_basil, TRUE FROM products p WHERE p.sku LIKE 'CGF-CBS-%'
ON DUPLICATE KEY UPDATE is_primary = TRUE;

-- ============================================================
-- 3.2 ĐỒNG BỘ ẢNH CHÍNH (3 bước)
-- ============================================================
-- Bước 1: bỏ primary cũ
UPDATE product_images pi
JOIN products p ON p.id = pi.product_id
SET pi.is_primary = FALSE
WHERE p.sku LIKE 'CGF-%';

-- Bước 2: đảm bảo mỗi sản phẩm có ảnh sort_order = 1
INSERT INTO product_images (product_id, image_url, alt_text, sort_order, is_primary)
SELECT p.id, p.thumbnail_url, p.name, 1, FALSE
FROM products p
WHERE p.thumbnail_url IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM product_images pi
      WHERE pi.product_id = p.id AND pi.sort_order = 1
  );

-- Bước 3: set ảnh sort_order = 1 làm primary
UPDATE product_images pi
JOIN products p ON p.id = pi.product_id
SET pi.is_primary = TRUE
WHERE p.sku LIKE 'CGF-%' AND pi.sort_order = 1;

-- ============================================================
-- 3.3 CHỨNG NHẬN
-- ============================================================
INSERT INTO company_certifications (cert_code, cert_name, issued_by, certificate_number, issued_date, valid_until, certificate_url, notes)
SELECT 'ISO22000', 'ISO 22000 Food Safety Management',
       'Tổ chức chứng nhận được công nhận',
       NULL, NULL, NULL, NULL,
       'Chỉ cập nhật khi có hồ sơ chứng nhận thực tế của nhà máy.'
WHERE NOT EXISTS (SELECT 1 FROM company_certifications WHERE cert_code = 'ISO22000');

INSERT INTO company_certifications (cert_code, cert_name, issued_by, certificate_number, issued_date, valid_until, certificate_url, notes)
SELECT 'HACCP', 'HACCP Food Safety Management',
       'Tổ chức chứng nhận được công nhận',
       NULL, NULL, NULL, NULL,
       'Chỉ cập nhật khi có hồ sơ chứng nhận thực tế của nhà máy.'
WHERE NOT EXISTS (SELECT 1 FROM company_certifications WHERE cert_code = 'HACCP');

-- ============================================================
-- 4. DỊCH VỤ & ẢNH DỊCH VỤ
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
    'PUBLISHED', 1, '2026-11-15 09:00:00', @uid_admin, @uid_admin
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
    'PUBLISHED', 2, '2026-11-20 10:00:00', @uid_admin, @uid_admin
)
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    title_en = VALUES(title_en),
    short_description = VALUES(short_description),
    short_description_en = VALUES(short_description_en),
    content = VALUES(content),
    content_en = VALUES(content_en),
    thumbnail_url = VALUES(thumbnail_url),
    status = VALUES(status),
    sort_order = VALUES(sort_order),
    published_at = VALUES(published_at),
    updated_by = VALUES(updated_by);

SELECT id INTO @srv_oem FROM services WHERE slug = 'gia-cong-thuc-pham-do-uong-oem-odm' LIMIT 1;

INSERT INTO service_images (service_id, image_url, alt_text, sort_order)
SELECT @srv_oem, '/uploads/services/production-line-1.jpg', 'Dây chuyền đóng gói tại nhà máy', 1
WHERE NOT EXISTS (
    SELECT 1 FROM service_images WHERE service_id = @srv_oem AND sort_order = 1
);

-- ============================================================
-- 5. DANH MỤC TIN TỨC, BÀI VIẾT & THƯ VIỆN ẢNH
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
    1, TRUE
),
(
    'Sự Kiện & Triển Lãm',
    'Events & Exhibitions',
    'su-kien-trien-lam',
    'Các hội chợ ngành thực phẩm, đồ uống và sự kiện kết nối đối tác.',
    'Food and beverage trade shows, exhibitions, and partner networking events.',
    2, TRUE
)
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    name_en = VALUES(name_en),
    description = VALUES(description),
    description_en = VALUES(description_en),
    sort_order = VALUES(sort_order),
    is_active = VALUES(is_active);

SELECT id INTO @ncat_company FROM news_categories WHERE slug = 'tin-tuc-cong-ty' LIMIT 1;
SELECT id INTO @ncat_event FROM news_categories WHERE slug = 'su-kien-trien-lam' LIMIT 1;

INSERT INTO news (
    news_category_id, author_id, title, title_en, slug,
    summary, summary_en, content, content_en,
    image_url, video_url, seo_title, seo_title_en, seo_description, seo_description_en,
    event_type, status, is_featured, published_at, created_by, updated_by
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
    'Chuẩn hóa quy trình sản xuất đồ uống xuất khẩu | Châu Giang Food',
    'Strengthening Export Beverage Production Standards | Chau Giang Food',
    'Châu Giang Food nâng cao tiêu chuẩn sản xuất nước dừa và đồ uống trái cây phục vụ xuất khẩu quốc tế.',
    'Chau Giang Food enhances coconut and fruit beverage manufacturing standards for global export.',
    'NEWS', 'PUBLISHED', TRUE, '2026-11-25 08:00:00', @uid_editor, @uid_admin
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
    'Kết nối đối tác phân phối & OEM/ODM cuối năm 2026 | Châu Giang Food',
    'Year-End 2026 Distributor & OEM/ODM Networking | Chau Giang Food',
    'Sự kiện kết nối đối tác phân phối sỉ và gia công OEM/ODM cùng Châu Giang Food.',
    'Distributor and OEM/ODM private label networking event hosted by Chau Giang Food.',
    'EVENT', 'PUBLISHED', FALSE, '2026-12-01 14:00:00', @uid_editor, @uid_editor
)
ON DUPLICATE KEY UPDATE
    news_category_id = VALUES(news_category_id),
    title = VALUES(title),
    title_en = VALUES(title_en),
    summary = VALUES(summary),
    summary_en = VALUES(summary_en),
    content = VALUES(content),
    content_en = VALUES(content_en),
    image_url = VALUES(image_url),
    video_url = VALUES(video_url),
    seo_title = VALUES(seo_title),
    seo_title_en = VALUES(seo_title_en),
    seo_description = VALUES(seo_description),
    seo_description_en = VALUES(seo_description_en),
    event_type = VALUES(event_type),
    status = VALUES(status),
    is_featured = VALUES(is_featured),
    published_at = VALUES(published_at),
    updated_by = VALUES(updated_by);

SELECT id INTO @news_export FROM news WHERE slug = 'chau-giang-food-day-manh-chuan-hoa-quy-trinh-san-xuat-do-uong-xuat-khau' LIMIT 1;

INSERT INTO news_images (news_id, image_url, caption, caption_en, sort_order)
SELECT @news_export, '/uploads/news/export-line-1.jpg', 'Kiểm tra chất lượng lô hàng xuất khẩu', 'Export batch quality inspection', 1
WHERE NOT EXISTS (
    SELECT 1 FROM news_images WHERE news_id = @news_export AND sort_order = 1
);

INSERT INTO news_images (news_id, image_url, caption, caption_en, sort_order)
SELECT @news_export, '/uploads/news/export-line-2.jpg', 'Khu vực đóng gói thành phẩm đạt chuẩn', 'Standardized finished goods packaging area', 2
WHERE NOT EXISTS (
    SELECT 1 FROM news_images WHERE news_id = @news_export AND sort_order = 2
);

-- ============================================================
-- 6. TUYỂN DỤNG & HỒ SƠ ỨNG TUYỂN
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
    'FULL_TIME', 2,
    'Tốt nghiệp chuyên ngành Công nghệ thực phẩm hoặc liên quan; cẩn thận, nắm cơ bản về vệ sinh an toàn thực phẩm.',
    'Degree in Food Technology or related field; detail-oriented with basic food safety knowledge.',
    'Lương thỏa thuận theo năng lực, phụ cấp cơm trưa, bảo hiểm đầy đủ theo quy định.',
    'Competitive salary, lunch allowance, full statutory insurance.',
    10000000.00, 14000000.00, '2026-12-31', 'OPEN', @uid_admin, @uid_admin
),
(
    'EXP-2026-02',
    'Nhân Viên Xuất Nhập Khẩu & Chứng Từ',
    'Import-Export & Documentation Executive',
    'Supply Chain & Export',
    'TP. Hồ Chí Minh',
    'FULL_TIME', 1,
    'Biết đọc hiểu chứng từ xuất khẩu cơ bản, giao tiếp tiếng Anh ở mức làm việc được, kỹ năng phối hợp tốt.',
    'Familiar with basic export documents, working-level English, strong coordination skills.',
    'Thưởng hiệu quả công việc, môi trường làm việc năng động, cơ hội gắn bó lâu dài.',
    'Performance bonus, collaborative environment, long-term career growth.',
    12000000.00, 16000000.00, '2027-01-15', 'OPEN', @uid_admin, @uid_admin
)
ON DUPLICATE KEY UPDATE
    position_name = VALUES(position_name),
    position_name_en = VALUES(position_name_en),
    department = VALUES(department),
    location = VALUES(location),
    employment_type = VALUES(employment_type),
    quantity = VALUES(quantity),
    requirements = VALUES(requirements),
    requirements_en = VALUES(requirements_en),
    benefits = VALUES(benefits),
    benefits_en = VALUES(benefits_en),
    salary_min = VALUES(salary_min),
    salary_max = VALUES(salary_max),
    deadline = VALUES(deadline),
    status = VALUES(status),
    updated_by = VALUES(updated_by);

SELECT id INTO @rec_qc FROM recruitment WHERE position_code = 'QC-2026-01' LIMIT 1;

INSERT INTO recruitment_applications (
    recruitment_id, full_name, email, phone, cover_letter, cv_url, status, internal_note, reviewed_by, reviewed_at
)
SELECT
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
WHERE NOT EXISTS (
    SELECT 1 FROM recruitment_applications
    WHERE recruitment_id = @rec_qc AND email = 'minhanh.qc@example.com'
);

-- ============================================================
-- 7. ĐỐI TÁC B2B & YÊU CẦU LIÊN HỆ
-- ============================================================
INSERT INTO companies (
    company_name, tax_code, country, website, business_type, notes
)
SELECT
    'Công Ty TNHH Thương Mại Nam Phương',
    '0312345678',
    'Vietnam',
    'https://namphuongtrade.vn',
    'DISTRIBUTOR',
    'Đối tác phân phối kênh siêu thị và đại lý khu vực miền Nam.'
WHERE NOT EXISTS (
    SELECT 1 FROM companies WHERE tax_code = '0312345678'
);

SELECT id INTO @comp_namphuong FROM companies WHERE tax_code = '0312345678' LIMIT 1;

INSERT INTO company_contacts (
    company_id, full_name, job_title, email, phone, is_primary
)
SELECT
    @comp_namphuong,
    'Trần Quốc Bảo',
    'Trưởng phòng Thu mua',
    'purchasing@namphuongtrade.vn',
    '0909887766',
    TRUE
WHERE NOT EXISTS (
    SELECT 1 FROM company_contacts
    WHERE company_id = @comp_namphuong AND email = 'purchasing@namphuongtrade.vn'
);

SELECT id INTO @contact_namphuong
FROM company_contacts
WHERE company_id = @comp_namphuong
  AND email = 'purchasing@namphuongtrade.vn'
LIMIT 1;

INSERT INTO contact_requests (
    company_id, company_contact_id, inquiry_type,
    full_name, company_name, phone, email, subject, support_info,
    source_page, status, response_note, responded_by, responded_at
)
SELECT
    @comp_namphuong,
    @contact_namphuong,
    'OEM_ODM',
    'Trần Quốc Bảo',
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
WHERE NOT EXISTS (
    SELECT 1 FROM contact_requests
    WHERE email = 'purchasing@namphuongtrade.vn' AND subject = 'Yêu cầu báo giá & MOQ Coconut Drink 490ml'
);

INSERT INTO contact_requests (
    company_id, company_contact_id, inquiry_type,
    full_name, company_name, phone, email, subject, support_info,
    source_page, status, response_note, responded_by, responded_at
)
SELECT
    NULL,
    NULL,
    'WHOLESALE',
    'Đặng Hoàng Phúc',
    NULL,
    '0938119922',
    'phuc.dang@example.com',
    'Tư vấn sản phẩm Aloe Vera Drink',
    'Cho mình hỏi quy cách thùng và thời gian giao hàng cho đơn thử nghiệm tại TP.HCM.',
    '/contact',
    'UNANSWERED',
    NULL,
    NULL,
    NULL
WHERE NOT EXISTS (
    SELECT 1 FROM contact_requests
    WHERE email = 'phuc.dang@example.com' AND subject = 'Tư vấn sản phẩm Aloe Vera Drink'
);

-- ============================================================
-- 8. BANNERS, NỘI DUNG TRANG PUBLIC & CÀI ĐẶT HỆ THỐNG
-- ============================================================
INSERT INTO site_banners (
    placement, tag, tag_en, title, title_en,
    description, description_en, image_url,
    button_text, button_text_en, button_url,
    sort_order, is_active, updated_by
)
SELECT
    'HOME_HERO',
    'CHÂU GIANG BEVERAGE',
    'CHAU GIANG BEVERAGE',
    'Hương Vị Nhiệt Đới Trong Từng Giọt',
    'Tropical Vibes in Every Sip',
    'Nhà sản xuất nước dừa, nước ép trái cây và đối tác gia công OEM/ODM uy tín tại Việt Nam.',
    'Trusted coconut water, fruit juice manufacturer & OEM/ODM private label partner in Vietnam.',
    '/uploads/banners/hero-banner-1.jpg',
    'Khám phá sản phẩm',
    'Explore Products',
    '/products',
    1, TRUE, @uid_admin
WHERE NOT EXISTS (
    SELECT 1 FROM site_banners WHERE placement = 'HOME_HERO' AND sort_order = 1
);

INSERT INTO site_banners (
    placement, tag, tag_en, title, title_en,
    description, description_en, image_url,
    button_text, button_text_en, button_url,
    sort_order, is_active, updated_by
)
SELECT
    'NEWS_HERO',
    'TIN TỨC & SỰ KIỆN',
    'NEWS & EVENTS',
    'Cập Nhật Hoạt Động & Triển Lãm Quốc Tế',
    'Latest Updates & International Exhibitions',
    'Theo dõi hành trình vươn ra thị trường toàn cầu của Châu Giang Food.',
    'Follow Chau Giang Food on our journey to global markets.',
    '/uploads/banners/news-banner-1.jpg',
    'Xem bài viết',
    'Read Articles',
    '/news',
    1, TRUE, @uid_admin
WHERE NOT EXISTS (
    SELECT 1 FROM site_banners WHERE placement = 'NEWS_HERO' AND sort_order = 1
);

INSERT INTO site_contents (
    section_key, title, title_en, subtitle, subtitle_en,
    content, content_en, media_url, button_text, button_text_en, button_url,
    sort_order, is_active, updated_by
) VALUES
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
    1, TRUE, @uid_admin
)
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    title_en = VALUES(title_en),
    subtitle = VALUES(subtitle),
    subtitle_en = VALUES(subtitle_en),
    content = VALUES(content),
    content_en = VALUES(content_en),
    media_url = VALUES(media_url),
    button_text = VALUES(button_text),
    button_text_en = VALUES(button_text_en),
    button_url = VALUES(button_url),
    sort_order = VALUES(sort_order),
    is_active = VALUES(is_active),
    updated_by = VALUES(updated_by);

INSERT INTO site_settings (setting_key, setting_value, setting_type, description, updated_by) VALUES
('contact_email', 'chaugiangfood@gmail.com', 'TEXT', 'Email liên hệ', @uid_admin),
('contact_phone', '+(84) 903 722 771', 'TEXT', 'Số điện thoại liên hệ', @uid_admin),
('contact_address', 'KCN Tân Phú Trung, Củ Chi, TP. Hồ Chí Minh', 'TEXT', 'Địa chỉ công ty', @uid_admin),
('website_url', 'https://chaugiangfood.com', 'URL', 'Website chính thức', @uid_admin)
ON DUPLICATE KEY UPDATE
    setting_value = VALUES(setting_value),
    setting_type = VALUES(setting_type),
    description = VALUES(description),
    updated_by = VALUES(updated_by);

-- ============================================================
-- 9. NHẬT KÝ HOẠT ĐỘNG MẪU
-- ============================================================
SELECT id INTO @prod_coconut FROM products WHERE sku = 'CGF-COC-490-001' LIMIT 1;

INSERT INTO activity_logs (
    user_id, action, entity_type, entity_id, description, ip_address, user_agent
)
SELECT
    @uid_admin,
    'CREATE_PRODUCT',
    'products',
    @prod_coconut,
    'Tạo sản phẩm Nước Dừa 490ml (CGF-COC-490-001)',
    '127.0.0.1',
    'Mozilla/5.0 SeedScript'
WHERE @prod_coconut IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM activity_logs
      WHERE action = 'CREATE_PRODUCT' AND entity_type = 'products' AND entity_id = @prod_coconut
  );

-- ============================================================
-- 10. KIỂM TRA SAU SEED
-- ============================================================
SELECT 'Số sản phẩm' AS kpi, COUNT(*) AS total FROM products
UNION ALL SELECT 'Sản phẩm thiếu danh mục chính', COUNT(*) FROM products p
    WHERE NOT EXISTS (SELECT 1 FROM product_category_mappings m WHERE m.product_id = p.id AND m.is_primary = TRUE)
UNION ALL SELECT 'Sản phẩm thiếu ảnh chính', COUNT(*) FROM products p
    WHERE NOT EXISTS (SELECT 1 FROM product_images i WHERE i.product_id = p.id AND i.is_primary = TRUE)
UNION ALL SELECT 'Product có >1 danh mục chính', COUNT(*) FROM (
    SELECT product_id FROM product_category_mappings WHERE is_primary = TRUE GROUP BY product_id HAVING COUNT(*) > 1
) x
UNION ALL SELECT 'Product có >1 ảnh chính', COUNT(*) FROM (
    SELECT product_id FROM product_images WHERE is_primary = TRUE GROUP BY product_id HAVING COUNT(*) > 1
) y;

COMMIT;

SET SQL_SAFE_UPDATES = 1;



USE chaugiang_food;
SET NAMES utf8mb4;

INSERT INTO news (
  news_category_id, author_id, title, title_en, slug,
  summary, summary_en, content, content_en,
  image_url, video_url, seo_title, seo_title_en, seo_description, seo_description_en,
  event_type, status, is_featured, published_at, created_by, updated_by
)
SELECT
  nc.id,
  u.id,
  'Khám Phá Bộ Sưu Tập Cà Phê Đóng Lon Nhãn Riêng Của Châu Giang Food',
  'Discover Chau Giang Beverage’s Private Label Coffee Collection',
  'kham-pha-bo-suu-tap-ca-phe-dong-lon-nhan-rieng-chau-giang-food',
  'Tìm hiểu dòng cà phê đóng lon tiện lợi, tùy chỉnh hương vị & bao bì OEM/ODM cùng Châu Giang Food.',
  'Explore ready-to-drink private label coffee with custom flavors, packaging, and OEM/ODM manufacturing.',
  CONCAT(
    '<h2>Khám Phá Bộ Sưu Tập Cà Phê Nhãn Riêng</h2>',
    '<p>Châu Giang Food phát triển các dòng thức uống cà phê đóng lon/chai đáp ứng nhu cầu tiêu dùng nhanh và xuất khẩu.</p>',
    '<h3>1. Cảm Hứng Từ Văn Hóa Cà Phê Việt</h3>',
    '<p>Giữ nét đậm đà đặc trưng kết hợp quy trình chế biến khép kín hiện đại.</p>',
    '<h3>2. Đa Dạng Hương Vị Cho Từng Thị Trường</h3>',
    '<p>Dễ dàng điều chỉnh độ đậm, độ ngọt và độ béo phù hợp khẩu vị từng khu vực.</p>',
    '<h3>3. Quy Cách Đóng Lon &amp; Chai Tiện Lợi</h3>',
    '<p>Phù hợp kênh siêu thị, cửa hàng tiện lợi, chuỗi F&amp;B và phân phối quốc tế.</p>',
    '<h3>4. Thiết Kế Cho Thương Hiệu Nhãn Riêng</h3>',
    '<p>Hỗ trợ xây dựng nhận diện riêng giúp thương hiệu nổi bật trên kệ hàng.</p>',
    '<h2>Tùy Chọn Cá Nhân Hóa Cà Phê OEM / ODM</h2>',
    '<p>Linh hoạt từ công thức hương vị đến bao bì theo định vị thương hiệu của đối tác.</p>',
    '<h3>1. Tùy Chỉnh Hương Vị Cà Phê</h3>',
    '<p>Phối trộn hương vị theo yêu cầu đơn hàng và thị trường mục tiêu.</p>',
    '<h3>2. Thiết Kế Bao Bì Riêng</h3>',
    '<p>Hỗ trợ quy cách lon/chai, thùng carton và nhãn mác theo tiêu chuẩn thị trường.</p>',
    '<h3>3. Đồng Bộ Nhận Diện Thương Hiệu</h3>',
    '<p>Đảm bảo tính nhất quán từ hình ảnh sản phẩm đến tài liệu trưng bày.</p>',
    '<h2>Từ Ý Tưởng Đến Thành Phẩm: Quy Trình OEM / ODM</h2>',
    '<p>Đồng hành từ bước nghiên cứu mẫu thử, kiểm nghiệm chất lượng đến sản xuất hàng loạt và đóng gói xuất khẩu.</p>',
    '<h2>Vì Sao Chọn Châu Giang Food Làm Đối Tác Sản Xuất?</h2>',
    '<p>Nhà máy tập trung vào sự ổn định chất lượng, tiến độ giao hàng và hỗ trợ đối tác B2B.</p>',
    '<h3>1. Kinh Nghiệm Sản Xuất Đồ Uống</h3>',
    '<p>Vận hành quy trình sản xuất đồ uống và thực phẩm đóng gói nhiều năm.</p>',
    '<h3>2. Nhà Máy &amp; Dây Chuyền Hiện Đại</h3>',
    '<p>Kiểm soát chất lượng xuyên suốt từng lô sản xuất.</p>',
    '<h3>3. Tiêu Chuẩn An Toàn Thực Phẩm</h3>',
    '<p>Tuân thủ quy định vệ sinh an toàn thực phẩm và kiểm soát chất lượng.</p>',
    '<h3>4. Kinh Nghiệm Xuất Khẩu</h3>',
    '<p>Hỗ trợ quy cách đóng gói và chứng từ phục vụ xuất khẩu.</p>',
    '<h2>Câu Hỏi Thường Gặp (FAQs)</h2>',
    '<p>Giải đáp nhanh các thắc mắc phổ biến khi đặt gia công cà phê nhãn riêng.</p>',
    '<h3>1. Cà phê nhãn riêng (Private Label Coffee) là gì?</h3>',
    '<p>Là sản phẩm do nhà máy sản xuất theo công thức/tiêu chuẩn và mang thương hiệu riêng của đối tác.</p>',
    '<h3>2. Tôi có thể dùng logo và thiết kế bao bì riêng không?</h3>',
    '<p>Có, đối tác sử dụng logo, thiết kế và nhận diện thương hiệu riêng của mình.</p>',
    '<h3>3. MOQ cho sản xuất cà phê nhãn riêng là bao nhiêu?</h3>',
    '<p>MOQ phụ thuộc vào quy cách lon/chai và yêu cầu bao bì; liên hệ để nhận báo giá chi tiết.</p>',
    '<h3>4. Bắt đầu dự án cùng Châu Giang Food như thế nào?</h3>',
    '<p>Gửi yêu cầu hương vị, sản lượng dự kiến và thị trường mục tiêu qua trang Liên hệ để được tư vấn.</p>',
    '<h2>Bắt Đầu Dòng Cà Phê Nhãn Riêng Cùng Châu Giang Food</h2>',
    '<p>Liên hệ đội ngũ Châu Giang Food để trao đổi mẫu thử, MOQ và kế hoạch sản xuất.</p>'
  ),
  CONCAT(
    '<h2>Discover Chau Giang Beverage’s Private Label Coffee Collection</h2>',
    '<p>Chau Giang Food develops ready-to-drink coffee lines tailored for convenience and export markets.</p>',
    '<h3>1. Inspired by Vietnamese Coffee Culture</h3>',
    '<p>Rich coffee character crafted with modern processing controls.</p>',
    '<h3>2. Diverse Coffee Flavors for Different Consumer Preferences</h3>',
    '<p>Adjustable sweetness, crema/milk balance, and roast intensity.</p>',
    '<h3>3. Convenient Ready-to-Drink Format</h3>',
    '<p>Ideal for retail shelves, convenience stores, and global distribution.</p>',
    '<h3>4. Designed for Private Label Branding</h3>',
    '<p>Built to showcase your own brand identity on shelf.</p>',
    '<h2>Private Label Coffee Customization Options</h2>',
    '<p>Flexible customization across recipe formulation and packaging formats.</p>',
    '<h3>1. Customize Your Coffee Flavors</h3>',
    '<p>Fine-tune flavor profiles to match target consumer preferences.</p>',
    '<h3>2. Create Your Own Coffee Packaging</h3>',
    '<p>Support for can/bottle specs, cartons, and market labeling.</p>',
    '<h3>3. Build a Consistent Coffee Brand Identity</h3>',
    '<p>Cohesive product presentation aligned with your brand guidelines.</p>',
    '<h2>From Product Concept to Finished Coffee: OEM/ODM Process</h2>',
    '<p>Step-by-step support from sample development and quality checks to mass production.</p>',
    '<h2>Why Partner with Chau Giang Food as Your Private Label Coffee Manufacturer?</h2>',
    '<p>Focused on batch consistency, reliable lead times, and B2B partner support.</p>',
    '<h3>1. Experienced Beverage Manufacturing Partner</h3>',
    '<p>Practical experience producing and packing beverage lines.</p>',
    '<h3>2. Advanced Manufacturing Facilities</h3>',
    '<p>Structured production and quality inspection workflows.</p>',
    '<h3>3. International Quality Standards</h3>',
    '<p>Aligned with food safety and quality assurance practices.</p>',
    '<h3>4. Global Export Experience</h3>',
    '<p>Familiar with export packaging and documentation requirements.</p>',
    '<h2>FAQs</h2>',
    '<p>Common questions about private label coffee production.</p>',
    '<h3>1. What is private label coffee?</h3>',
    '<p>Coffee produced by a manufacturer and sold under your own brand name.</p>',
    '<h3>2. Can I use my own brand logo and packaging design?</h3>',
    '<p>Yes, your brand logo and packaging artwork are used for private label runs.</p>',
    '<h3>3. What is the MOQ for private label coffee production?</h3>',
    '<p>MOQ depends on packaging format and customization; contact us for a quote.</p>',
    '<h3>4. How can I start a private label coffee project with Chau Giang Food?</h3>',
    '<p>Reach out via the Contact page with your target flavor, volume, and destination market.</p>',
    '<h2>Create Your Own Private Label Coffee with Chau Giang Beverage</h2>',
    '<p>Connect with Chau Giang Food to discuss samples, MOQ, and production timelines.</p>'
  ),
  '/uploads/news/coffee-private-label.jpg',
  NULL,
  'Cà Phê Đóng Lon Nhãn Riêng OEM/ODM | Châu Giang Food',
  'Private Label Canned Coffee OEM/ODM | Chau Giang Food',
  'Gia công cà phê đóng lon nhãn riêng, tùy chỉnh hương vị và bao bì cùng Châu Giang Food.',
  'Private label ready-to-drink coffee manufacturing with custom flavor and packaging.',
  'NEWS',
  'PUBLISHED',
  TRUE,
  '2026-12-10 09:00:00',
  u.id,
  u.id
FROM news_categories nc
CROSS JOIN users u
WHERE nc.slug = 'tin-tuc-cong-ty'
  AND u.email = 'admin@chaugiangfood.com'
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  title_en = VALUES(title_en),
  summary = VALUES(summary),
  summary_en = VALUES(summary_en),
  content = VALUES(content),
  content_en = VALUES(content_en),
  status = VALUES(status),
  is_featured = VALUES(is_featured),
  published_at = VALUES(published_at);
  
  
  select * from contact_requests
  