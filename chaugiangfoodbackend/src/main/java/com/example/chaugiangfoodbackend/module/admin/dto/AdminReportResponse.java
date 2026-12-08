package com.example.chaugiangfoodbackend.module.admin.dto;

import java.util.List;

public record AdminReportResponse(
        long products,
        long activeProducts,
        long publishedArticles,
        long openPositions,
        long newApplications,
        long unansweredContacts,
        long applicationsLast30Days,
        long contactsLast30Days,
        List<MonthlyActivity> monthlyActivity
) {
    public record MonthlyActivity(String month, long applications, long contacts) {}
}
