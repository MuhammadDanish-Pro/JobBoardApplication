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
public class JobSaved {

    private int jobSavedId;
    private LocalDateTime savedDate;
    private int jobsId;
    private int seekerId;

    public JobSaved() {
    }

    public JobSaved(LocalDateTime savedDate, int jobsId, int seekerId) {
        this.savedDate = savedDate;
        this.jobsId = jobsId;
        this.seekerId = seekerId;
    }

    public int getJobSavedId() {
        return jobSavedId;
    }

    public void setJobSavedId(int jobSavedId) {
        this.jobSavedId = jobSavedId;
    }

    public LocalDateTime getSavedDate() {
        return savedDate;
    }

    public void setSavedDate(LocalDateTime savedDate) {
        this.savedDate = savedDate;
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