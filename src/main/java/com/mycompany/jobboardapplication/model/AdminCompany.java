
package com.mycompany.jobboardapplication.model;

/**
 *
 * @author COLORFUL
 */
public record AdminCompany(int companyId, String companyName,
        String companyAddress, String website, long employerCount, long jobCount) {}
