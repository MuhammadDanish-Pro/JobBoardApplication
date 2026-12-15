
package com.mycompany.jobboardapplication.model;

/**
 *
 * @author COLORFUL
 */
public record AdminApplicant(int seekerId, String username, String fullname,
        String email, String phoneNumber, String educationLevel, String workExperience) {}

