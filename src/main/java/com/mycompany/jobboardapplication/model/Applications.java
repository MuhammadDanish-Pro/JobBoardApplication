/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.model;

import java.time.LocalDateTime;

/**
 *
 * @author Muhammad Danish
 */
public class Applications {

    private int applicationId;
    private String coverLetter;
    private String status;
    private LocalDateTime appliedDate;
    private int jobsId;
    private int seekerId;

    public Applications() {
    }

    public Applications(String coverLetter, String status, LocalDateTime appliedDate, int jobsId, int seekerId) {
        this.coverLetter = coverLetter;
        this.status = status;
        this.appliedDate = appliedDate;
        this.jobsId = jobsId;
        this.seekerId = seekerId;
    }

    public int getApplicationId() {
        return applicationId;
    }

    public void setApplicationId(int applicationId) {
        this.applicationId = applicationId;
    }

    public String getCoverLetter() {
        return coverLetter;
    }

    public void setCoverLetter(String coverLetter) {
        this.coverLetter = coverLetter;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getAppliedDate() {
        return appliedDate;
    }

    public void setAppliedDate(LocalDateTime appliedDate) {
        this.appliedDate = appliedDate;
    }

    public int getJobsId() {
        return jobsId;
    }

    public void setJobsId(int jobsId) {
        this.jobsId = jobsId;
    }

    public int getSeekerId() {
        return seekerId;
    }

    public void setSeekerId(int seekerId) {
        this.seekerId = seekerId;
    }
}
