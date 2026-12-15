
package com.mycompany.jobboardapplication.model;

import java.math.BigDecimal;

/**
 *
 * @author COLORFUL
 */
public record AdminJob(int jobId, String title, String description,
        BigDecimal salary, String type, String employerName, String companyName) { }
