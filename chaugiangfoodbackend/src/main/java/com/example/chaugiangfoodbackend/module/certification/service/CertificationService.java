package com.example.chaugiangfoodbackend.module.certification.service;

import com.example.chaugiangfoodbackend.entity.CompanyCertification;
import com.example.chaugiangfoodbackend.module.certification.dto.CertificationRequest;
import com.example.chaugiangfoodbackend.module.certification.dto.CertificationResponse;
import com.example.chaugiangfoodbackend.repository.CompanyCertificationRepository;
import com.example.chaugiangfoodbackend.repository.ProductCertificateLinkRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.text.Normalizer;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Thư viện chứng nhận (bảng company_certifications): mỗi chứng nhận tải ảnh lên một lần,
 * sản phẩm chỉ chọn chứng nhận từ đây (bảng product_certificate_links).
 */
@Service
public class CertificationService {
    private static final int MAX_CODE_LENGTH = 50;

    private final CompanyCertificationRepository certificationRepository;
    private final ProductCertificateLinkRepository linkRepository;

    public CertificationService(CompanyCertificationRepository certificationRepository,
                                ProductCertificateLinkRepository linkRepository) {
        this.certificationRepository = certificationRepository;
        this.linkRepository = linkRepository;
    }

    @Transactional(readOnly = true)
    public List<CertificationResponse> list() {
        Map<Long, Long> counts = new HashMap<>();
        for (Object[] row : linkRepository.countActiveProductsByCertification()) {
            counts.put((Long) row[0], (Long) row[1]);
        }
        return certificationRepository.findAllByOrderByCertNameAsc().stream()
                .map(certification -> CertificationResponse.from(
                        certification, counts.getOrDefault(certification.getId(), 0L)))
                .toList();
    }

    @Transactional
    public CertificationResponse create(CertificationRequest request) {
        CompanyCertification certification = new CompanyCertification();
        apply(certification, request, null);
        return CertificationResponse.from(certificationRepository.save(certification), 0);
    }

    @Transactional
    public CertificationResponse update(Long id, CertificationRequest request) {
        CompanyCertification certification = getById(id);
        apply(certification, request, id);
        CompanyCertification saved = certificationRepository.save(certification);
        long productCount = linkRepository.countActiveProductsByCertification().stream()
                .filter(row -> id.equals(row[0]))
                .mapToLong(row -> (Long) row[1])
                .findFirst()
                .orElse(0);
        return CertificationResponse.from(saved, productCount);
    }

    /** Xóa chứng nhận; liên kết với sản phẩm tự xóa theo (ON DELETE CASCADE). */
    @Transactional
    public void delete(Long id) {
        certificationRepository.delete(getById(id));
    }

    private CompanyCertification getById(Long id) {
        return certificationRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Certification not found"));
    }

    private void apply(CompanyCertification certification, CertificationRequest request, Long id) {
        if (request.issuedDate() != null && request.validUntil() != null
                && request.validUntil().isBefore(request.issuedDate())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Valid-until date is before issued date");
        }
        String name = request.certName().trim();
        String requestedCode = blankToNull(request.certCode());
        certification.setCertName(name);
        certification.setCertCode(uniqueCode(requestedCode == null ? name : requestedCode, id));
        certification.setIssuedBy(blankToNull(request.issuedBy()));
        certification.setCertificateNumber(blankToNull(request.certificateNumber()));
        certification.setIssuedDate(request.issuedDate());
        certification.setValidUntil(request.validUntil());
        certification.setCertificateUrl(blankToNull(request.certificateUrl()));
        certification.setNotes(blankToNull(request.notes()));
    }

    /** Mã chứng nhận dạng ISO22000 / HACCP: chữ in hoa và số, không trùng với chứng nhận khác. */
    private String uniqueCode(String source, Long excludedId) {
        String base = Normalizer.normalize(source, Normalizer.Form.NFD)
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replace('đ', 'd').replace('Đ', 'D')
                .toUpperCase(Locale.ROOT)
                .replaceAll("[^A-Z0-9]+", "");
        if (base.isEmpty()) base = "CERT";
        base = base.substring(0, Math.min(base.length(), MAX_CODE_LENGTH - 3));

        String candidate = base;
        int suffix = 2;
        while (codeTaken(candidate, excludedId)) {
            candidate = base + suffix++;
        }
        return candidate;
    }

    private boolean codeTaken(String code, Long excludedId) {
        return excludedId == null
                ? certificationRepository.existsByCertCode(code)
                : certificationRepository.existsByCertCodeAndIdNot(code, excludedId);
    }

    private static String blankToNull(String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }
}
