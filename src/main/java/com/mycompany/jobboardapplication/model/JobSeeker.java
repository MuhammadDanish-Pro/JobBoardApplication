/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.mycompany.jobboardapplication.model;

/**
 *
 * @author Muhammad Danish
 */
public class JobSeeker {

    private int seekerId;
    private String fullname;
    private String resume;
    private String workExperience;
    private String educationLevel;
    private int userId;

    public JobSeeker() {
    }

    public JobSeeker(String fullname, String resume, String workExperience, String educationLevel, int userId) {
        this.fullname = fullname;
        this.resume = resume;
        this.workExperience = workExperience;
        this.educationLevel = educationLevel;
        this.userId = userId;
    }

    public int getSeekerId() {
        return seekerId;
    }

    public void setSeekerId(int seekerId) {
        this.seekerId = seekerId;
    }

    public String getFullname() {
        return fullname;
    }

    public void setFullname(String fullname) {
        this.fullname = fullname;
    }

    public String getResume() {
        return resume;
    }

    public void setResume(String resume) {
        this.resume = resume;
    }

    public String getWorkExperience() {
        return workExperience;
    }

    public void setWorkExperience(String workExperience) {
        this.workExperience = workExperience;
    }

    public String getEducationLevel() {
        return educationLevel;
    }

    public void setEducationLevel(String educationLevel) {
        this.educationLevel = educationLevel;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }
}