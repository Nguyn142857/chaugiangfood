package com.example.chaugiangfoodbackend.module.product.dto;

/**
 * Mã cert_code dùng trong bảng product_certifications cho "Chứng nhận an toàn" của sản phẩm.
 * <ul>
 *   <li>{@code SAFETY}: phần chữ admin nhập (cert_name).</li>
 *   <li>{@code SAFETY_IMG_1}, {@code SAFETY_IMG_2}, …: từng ảnh chứng nhận, đường dẫn ảnh nằm ở certificate_url.
 *       Bảng có ràng buộc UNIQUE (product_id, cert_code) nên mỗi ảnh cần một mã riêng.</li>
 * </ul>
 */
public final class ProductCertificationCodes {
    public static final String SAFETY = "SAFETY";
    public static final String SAFETY_IMAGE_PREFIX = "SAFETY_IMG_";

    private ProductCertificationCodes() {
    }

    public static String safetyImage(int order) {
        return SAFETY_IMAGE_PREFIX + order;
    }

    public static boolean isSafetyImage(String certCode) {
        return certCode != null && certCode.startsWith(SAFETY_IMAGE_PREFIX);
    }

    public static boolean isSafety(String certCode) {
        return SAFETY.equals(certCode) || isSafetyImage(certCode);
    }

    public static int safetyImageOrder(String certCode) {
        try {
            return Integer.parseInt(certCode.substring(SAFETY_IMAGE_PREFIX.length()));
        } catch (RuntimeException exception) {
            return Integer.MAX_VALUE;
        }
    }
}
