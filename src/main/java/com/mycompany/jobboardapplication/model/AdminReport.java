package com.mycompany.jobboardapplication.model;

import java.util.List;
import java.time.LocalDate;

/**
 *
 * @author COLORFUL
 */
public record AdminReport(LocalDate from, LocalDate to, long employers,
        long applicants, long jobs, long companies, long savedJobs,
        List<Count> employmentTypes, List<Count> applicationStatuses,
        List<Count> topCompanies, List<Count> monthlyApplications) {
    public record Count(String label, long count) {}
    public long totalApplications() {
        return applicationStatuses.stream().mapToLong(Count::count).sum();
    }
    public long statusCount(String status) {
        return applicationStatuses.stream().filter(c -> c.label().equals(status))
                .mapToLong(Count::count).sum();
    }
    public double acceptanceRate() {
        return totalApplications() == 0 ? 0.0 : 100.0 * statusCount("ACCEPTED") / totalApplications();
    }
}
