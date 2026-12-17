package com.example.chaugiangfoodbackend;

import com.example.chaugiangfoodbackend.entity.ProductStatus;
import com.example.chaugiangfoodbackend.module.admin.service.AdminManagementService;
import com.example.chaugiangfoodbackend.repository.ProductsRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.test.web.servlet.MockMvc;

import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@ActiveProfiles("dev")
@AutoConfigureMockMvc
class ChaugiangfoodbackendApplicationTests {
    @Autowired
    private ProductsRepository productsRepository;

    @Autowired
    private AdminManagementService adminManagementService;

    @Autowired
    private MockMvc mockMvc;

    @Test
    void contextLoads() {
    }

    @Test
    void searchesActiveProductsWithOptionalCategoryFilter() {
        var result = productsRepository.search(null, ProductStatus.ACTIVE, null, null, PageRequest.of(0, 1));

        assertNotNull(result);
    }

    @Test
    void reportContainsSixMonthsOfActivity() {
        assertEquals(6, adminManagementService.getReport().monthlyActivity().size());
    }

    @Test
    @WithMockUser(authorities = "ROLE_ADMIN")
    void adminReportIsAvailableToAuthenticatedManagers() throws Exception {
        mockMvc.perform(get("/api/admin/reports"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.monthlyActivity.length()").value(6));
    }

    @Test
    void sitemapIsPublicAndListsMainPages() throws Exception {
        mockMvc.perform(get("/sitemap.xml"))
                .andExpect(status().isOk())
                .andExpect(content().string(org.hamcrest.Matchers.containsString("/products</loc>")))
                .andExpect(content().string(org.hamcrest.Matchers.containsString("hreflang=\"vi\"")));
        mockMvc.perform(get("/api/sitemap.xml")).andExpect(status().isOk());
    }

    @Test
    void adminEndpointsRejectUnauthenticatedRequests() throws Exception {
        mockMvc.perform(get("/api/admin/reports"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @Transactional
    @WithMockUser(authorities = "ROLE_ADMIN")
    void submittedContactAppearsInAdminContacts() throws Exception {
        mockMvc.perform(post("/api/contacts")
                        .contentType(APPLICATION_JSON)
                        .content("""
                                {
                                  "fullName": "Contact Flow Test",
                                  "phone": "+84900000000",
                                  "email": "flow-test@example.com",
                                  "subject": "OEM / ODM Private Label",
                                  "supportInfo": "Company / Brand: Example\\n\\nInquiry type: OEM / ODM Private Label\\n\\nTest inquiry",
                                  "sourcePage": "/contact"
                                }
                                """))
                .andExpect(status().isCreated());

        mockMvc.perform(get("/api/admin/contacts?page=0&size=100"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.content[0].fullName").value("Contact Flow Test"))
                .andExpect(jsonPath("$.content[0].subject")
                        .value("OEM / ODM Private Label"));
    }
}
