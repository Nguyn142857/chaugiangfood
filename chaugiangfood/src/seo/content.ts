// Tiêu đề và mô tả SEO cho từng trang, theo ngôn ngữ.
// Khóa trùng với `name` của route trong src/router/index.ts.
// Chỉ dùng thông tin đã có trên website (thành lập 1990, HACCP, ISO 22000, Củ Chi...).
import type { LanguageCode } from '../i18n'

export interface SeoText {
  title: string
  description: string
}

type SeoTable = Record<string, SeoText>

const vi: SeoTable = {
  home: {
    title: 'Châu Giang Food – Nhà sản xuất nước giải khát OEM/ODM tại Việt Nam',
    description: 'Châu Giang Food sản xuất nước dừa, nước trái cây, nước có ga, sữa thực vật từ năm 1990. Nhận gia công OEM/ODM, private label và xuất khẩu toàn cầu.'
  },
  about: {
    title: 'Về chúng tôi',
    description: 'Thành lập năm 1990, Châu Giang Food là nhà sản xuất đồ uống tại Củ Chi, TP.HCM, cung cấp sản phẩm và giải pháp OEM/ODM cho đối tác trong và ngoài nước.'
  },
  'who-we-are': {
    title: 'Chúng tôi là ai',
    description: 'Câu chuyện, đội ngũ và giá trị cốt lõi của Châu Giang Food – nhà sản xuất nước giải khát Việt Nam từ năm 1990.'
  },
  'our-factory': {
    title: 'Nhà máy sản xuất',
    description: 'Nhà máy Châu Giang Food tại Khu công nghiệp Tân Phú Trung, Củ Chi, sản xuất đạt chứng nhận HACCP và ISO 22000.'
  },
  'company-profile': {
    title: 'Hồ sơ công ty',
    description: 'Hồ sơ năng lực Công ty TNHH Thương mại Chế biến Thực phẩm Châu Giang: lịch sử, ban lãnh đạo, nhà máy và thị trường.'
  },
  catalog: {
    title: 'Catalogue sản phẩm',
    description: 'Xem catalogue các dòng đồ uống của Châu Giang Food: nước dừa, nước trái cây, nước có ga, sữa thực vật và nhiều sản phẩm khác.'
  },
  products: {
    title: 'Sản phẩm',
    description: 'Danh mục sản phẩm nước giải khát Châu Giang Food: nước dừa, nước trái cây, nước có ga, sữa thực vật, nha đam. Hỗ trợ OEM/ODM theo yêu cầu.'
  },
  'product-detail': {
    title: 'Chi tiết sản phẩm',
    description: 'Thông tin chi tiết sản phẩm đồ uống Châu Giang Food, quy cách đóng gói và hỗ trợ gia công OEM/ODM.'
  },
  certificate: {
    title: 'Chứng nhận',
    description: 'Các chứng nhận an toàn thực phẩm và quản lý chất lượng quốc tế của Châu Giang Food.'
  },
  'beverage-products-development': {
    title: 'Phát triển sản phẩm đồ uống',
    description: 'Dịch vụ nghiên cứu và phát triển công thức đồ uống theo yêu cầu: nước dừa, nước trái cây, sữa thực vật, trà, cà phê và đồ uống chức năng.'
  },
  'beverage-packaging-design': {
    title: 'Thiết kế bao bì đồ uống',
    description: 'Dịch vụ thiết kế bao bì lon, chai PET và hộp giấy cho thương hiệu đồ uống của bạn.'
  },
  'beverage-private-label': {
    title: 'Gia công private label',
    description: 'Sản xuất đồ uống mang thương hiệu riêng (private label, OEM/ODM) cho thị trường nội địa và xuất khẩu.'
  },
  blog: {
    title: 'Tin tức & Sự kiện',
    description: 'Cập nhật hoạt động sản xuất, hội chợ triển lãm quốc tế và tin tức mới nhất từ Châu Giang Food.'
  },
  'news-detail': {
    title: 'Tin tức',
    description: 'Tin tức và sự kiện từ Châu Giang Food.'
  },
  contact: {
    title: 'Liên hệ',
    description: 'Liên hệ Châu Giang Food để nhận báo giá sản phẩm, tư vấn gia công OEM/ODM và hợp tác xuất khẩu.'
  },
  recruitment: {
    title: 'Tuyển dụng',
    description: 'Cơ hội nghề nghiệp tại Châu Giang Food. Xem vị trí đang tuyển và gửi hồ sơ ứng tuyển trực tuyến.'
  },
  'not-found': {
    title: 'Không tìm thấy trang',
    description: 'Trang bạn tìm không tồn tại hoặc đã được di chuyển.'
  }
}

const en: SeoTable = {
  home: {
    title: 'Chau Giang Food – Vietnam Beverage Manufacturer, OEM/ODM & Private Label',
    description: 'Chau Giang Food has produced coconut water, fruit juice, sparkling drinks and plant-based milk in Vietnam since 1990. OEM/ODM, private label and worldwide export.'
  },
  about: {
    title: 'About Us',
    description: 'Founded in 1990, Chau Giang Food is a beverage manufacturer in Cu Chi, Ho Chi Minh City, serving partners at home and abroad with products and OEM/ODM solutions.'
  },
  'who-we-are': {
    title: 'Who We Are',
    description: 'The story, people and core values of Chau Giang Food, a Vietnamese beverage manufacturer since 1990.'
  },
  'our-factory': {
    title: 'Our Factory',
    description: 'Chau Giang Food factory in Tan Phu Trung Industrial Park, Cu Chi, with HACCP and ISO 22000 certified production.'
  },
  'company-profile': {
    title: 'Company Profile',
    description: 'Company profile of Chau Giang Food Processing and Trading Co., Ltd.: history, leadership, factory and markets.'
  },
  catalog: {
    title: 'Product Catalogue',
    description: 'Browse the Chau Giang Food beverage catalogue: coconut water, fruit juice, sparkling drinks, plant-based milk and more.'
  },
  products: {
    title: 'Products',
    description: 'Chau Giang Food beverage range: coconut water, fruit juice, sparkling drinks, plant-based milk and aloe vera drinks. Custom OEM/ODM available.'
  },
  'product-detail': {
    title: 'Product Details',
    description: 'Product details, packaging options and OEM/ODM support for Chau Giang Food beverages.'
  },
  certificate: {
    title: 'Certificates',
    description: 'International food safety and quality management certificates held by Chau Giang Food.'
  },
  'beverage-products-development': {
    title: 'Beverage Product Development',
    description: 'Custom beverage formulation: coconut water, fruit juice, plant-based milk, tea, coffee and functional drinks.'
  },
  'beverage-packaging-design': {
    title: 'Beverage Packaging Design',
    description: 'Can, PET bottle and carton packaging design for your beverage brand.'
  },
  'beverage-private-label': {
    title: 'Beverage Private Label',
    description: 'Private label and OEM/ODM beverage manufacturing for domestic and export markets.'
  },
  blog: {
    title: 'News & Events',
    description: 'Production updates, international trade fairs and the latest news from Chau Giang Food.'
  },
  'news-detail': {
    title: 'News',
    description: 'News and events from Chau Giang Food.'
  },
  contact: {
    title: 'Contact Us',
    description: 'Contact Chau Giang Food for product quotations, OEM/ODM consulting and export partnerships.'
  },
  recruitment: {
    title: 'Careers',
    description: 'Career opportunities at Chau Giang Food. View open positions and apply online.'
  },
  'not-found': {
    title: 'Page Not Found',
    description: 'The page you are looking for does not exist or has been moved.'
  }
}

const zh: SeoTable = {
  home: {
    title: '珠江食品 – 越南饮料制造商，OEM/ODM 与自有品牌代工',
    description: '珠江食品自1990年起在越南生产椰子水、果汁、气泡饮料和植物奶，提供 OEM/ODM、自有品牌代工及全球出口服务。'
  },
  about: { title: '关于我们', description: '珠江食品成立于1990年，是位于胡志明市古芝的饮料制造商，为国内外合作伙伴提供产品与 OEM/ODM 解决方案。' },
  'who-we-are': { title: '我们是谁', description: '珠江食品的故事、团队与核心价值。' },
  'our-factory': { title: '我们的工厂', description: '珠江食品工厂位于古芝新富中工业区，生产通过 HACCP 和 ISO 22000 认证。' },
  'company-profile': { title: '公司简介', description: '珠江食品加工贸易有限公司简介：历史、领导团队、工厂与市场。' },
  catalog: { title: '产品目录', description: '浏览珠江食品饮料目录：椰子水、果汁、气泡饮料、植物奶等。' },
  products: { title: '产品', description: '珠江食品饮料产品：椰子水、果汁、气泡饮料、植物奶、芦荟饮料，支持 OEM/ODM 定制。' },
  'product-detail': { title: '产品详情', description: '珠江食品饮料产品详情、包装规格及 OEM/ODM 支持。' },
  certificate: { title: '认证', description: '珠江食品获得的国际食品安全与质量管理认证。' },
  'beverage-products-development': { title: '饮料产品开发', description: '定制饮料配方研发：椰子水、果汁、植物奶、茶、咖啡及功能饮料。' },
  'beverage-packaging-design': { title: '饮料包装设计', description: '为您的饮料品牌设计易拉罐、PET 瓶和纸盒包装。' },
  'beverage-private-label': { title: '饮料自有品牌代工', description: '面向国内及出口市场的自有品牌与 OEM/ODM 饮料生产。' },
  blog: { title: '新闻与活动', description: '珠江食品的生产动态、国际展会及最新新闻。' },
  'news-detail': { title: '新闻', description: '珠江食品新闻与活动。' },
  contact: { title: '联系我们', description: '联系珠江食品获取产品报价、OEM/ODM 咨询及出口合作。' },
  recruitment: { title: '招聘', description: '珠江食品职业机会，查看职位并在线申请。' },
  'not-found': { title: '页面未找到', description: '您访问的页面不存在或已被移动。' }
}

const ar: SeoTable = {
  home: {
    title: 'تشاو جيانغ فود – مصنع مشروبات في فيتنام، OEM/ODM وعلامات خاصة',
    description: 'تنتج تشاو جيانغ فود ماء جوز الهند والعصائر والمشروبات الغازية والحليب النباتي في فيتنام منذ عام 1990، مع خدمات OEM/ODM والعلامات الخاصة والتصدير.'
  },
  about: { title: 'من نحن', description: 'تأسست تشاو جيانغ فود عام 1990، وهي مصنع مشروبات في كو تشي، مدينة هو تشي منه، تخدم الشركاء محليًا ودوليًا.' },
  'who-we-are': { title: 'من نحن', description: 'قصة تشاو جيانغ فود وفريقها وقيمها الأساسية.' },
  'our-factory': { title: 'مصنعنا', description: 'مصنع تشاو جيانغ فود في المنطقة الصناعية تان فو ترونغ، كو تشي، بإنتاج حاصل على شهادتي HACCP وISO 22000.' },
  'company-profile': { title: 'ملف الشركة', description: 'ملف شركة تشاو جيانغ لتصنيع وتجارة الأغذية: التاريخ والقيادة والمصنع والأسواق.' },
  catalog: { title: 'كتالوج المنتجات', description: 'تصفح كتالوج مشروبات تشاو جيانغ فود: ماء جوز الهند والعصائر والمشروبات الغازية والحليب النباتي.' },
  products: { title: 'المنتجات', description: 'مجموعة مشروبات تشاو جيانغ فود مع إمكانية التصنيع حسب الطلب OEM/ODM.' },
  'product-detail': { title: 'تفاصيل المنتج', description: 'تفاصيل المنتج وخيارات التعبئة ودعم OEM/ODM.' },
  certificate: { title: 'الشهادات', description: 'شهادات سلامة الغذاء وإدارة الجودة الدولية لدى تشاو جيانغ فود.' },
  'beverage-products-development': { title: 'تطوير المشروبات', description: 'تطوير وصفات مشروبات مخصصة: ماء جوز الهند والعصائر والحليب النباتي والشاي والقهوة.' },
  'beverage-packaging-design': { title: 'تصميم عبوات المشروبات', description: 'تصميم العلب وزجاجات PET والعبوات الكرتونية لعلامتك التجارية.' },
  'beverage-private-label': { title: 'العلامات الخاصة', description: 'تصنيع المشروبات بعلامة خاصة وOEM/ODM للأسواق المحلية والتصدير.' },
  blog: { title: 'الأخبار والفعاليات', description: 'آخر أخبار الإنتاج والمعارض الدولية من تشاو جيانغ فود.' },
  'news-detail': { title: 'الأخبار', description: 'أخبار وفعاليات تشاو جيانغ فود.' },
  contact: { title: 'اتصل بنا', description: 'تواصل مع تشاو جيانغ فود للحصول على عروض الأسعار واستشارات OEM/ODM وشراكات التصدير.' },
  recruitment: { title: 'الوظائف', description: 'فرص العمل في تشاو جيانغ فود وتقديم الطلبات عبر الإنترنت.' },
  'not-found': { title: 'الصفحة غير موجودة', description: 'الصفحة التي تبحث عنها غير موجودة أو تم نقلها.' }
}

export const seoContent: Record<LanguageCode, SeoTable> = { vi, en, zh, ar }

export const siteName: Record<LanguageCode, string> = {
  vi: 'Châu Giang Food',
  en: 'Chau Giang Food',
  zh: '珠江食品',
  ar: 'تشاو جيانغ فود'
}
