
package com.mycompany.jobboardapplication.model;

public class AdminDashboardStats {

    private long totalEmployers;
    private long totalApplicants;
    private long totalJobs;
    private long totalCompanies;

    // Default constructor
    public AdminDashboardStats() {
    }

    // Parameterized constructor
    public AdminDashboardStats(long totalEmployers,
                               long totalApplicants,
                               long totalJobs,
                               long totalCompanies) {

        this.totalEmployers = totalEmployers;
        this.totalApplicants = totalApplicants;
        this.totalJobs = totalJobs;
        this.totalCompanies = totalCompanies;
    }

    // Getter and setter methods
    public long getTotalEmployers() {
        return totalEmployers;
    }

    public void setTotalEmployers(long totalEmployers) {
        this.totalEmployers = totalEmployers;
    }

    public long getTotalApplicants() {
        return totalApplicants;
    }

    public void setTotalApplicants(long totalApplicants) {
        this.totalApplicants = totalApplicants;
    }

    public long getTotalJobs() {
        return totalJobs;
    }

    public void setTotalJobs(long totalJobs) {
        this.totalJobs = totalJobs;
    }

    public long getTotalCompanies() {
        return totalCompanies;
    }

    public void setTotalCompanies(long totalCompanies) {
        this.totalCompanies = totalCompanies;
    }
}
