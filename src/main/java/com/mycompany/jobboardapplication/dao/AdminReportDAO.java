package com.mycompany.jobboardapplication.dao;

import com.mycompany.jobboardapplication.model.AdminReport;
import com.mycompany.jobboardapplication.model.AdminReport.Count;
import java.sql.*;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.*;

/**
 *
 * @author COLORFUL
 */
public class AdminReportDAO {
    private static final String PERIOD = " WHERE applied_date >= ? AND applied_date < ? ";

    public AdminReport generate(LocalDate from, LocalDate to)
            throws SQLException, ClassNotFoundException {
        if (from == null || to == null || from.isAfter(to) ||
                from.isBefore(LocalDate.of(1000,1,1)) || to.isAfter(LocalDate.of(9998,12,31)) ||
                to.isAfter(from.plusYears(5))) throw new IllegalArgumentException("Invalid report period");
        try (Connection c = DBConnection.getConnection()) {
            c.setReadOnly(true);
            c.setTransactionIsolation(Connection.TRANSACTION_REPEATABLE_READ);
            c.setAutoCommit(false);
            try {
                long[] totals = new long[5];
                String sql = "SELECT (SELECT COUNT(*) FROM employer), (SELECT COUNT(*) FROM job_seeker), "
                        + "(SELECT COUNT(*) FROM jobs), (SELECT COUNT(*) FROM company), (SELECT COUNT(*) FROM job_saved)";
                try (PreparedStatement p = c.prepareStatement(sql); ResultSet r = p.executeQuery()) {
                    if (!r.next()) throw new SQLException("Missing totals");
                    for (int i=0;i<5;i++) totals[i]=r.getLong(i+1);
                }
                List<Count> types = complete(query(c, "SELECT type, COUNT(*) FROM jobs GROUP BY type", null, null),
                        List.of("FULL_TIME","PART_TIME","CONTRACT","INTERNSHIP","FREELANCE"));
                List<Count> statuses = complete(query(c, "SELECT status, COUNT(*) FROM applications" + PERIOD + "GROUP BY status", from, to),
                        List.of("PENDING","REVIEWED","ACCEPTED","REJECTED"));
                List<Count> companies = query(c, "SELECT CONCAT(c.company_name, ' (#', c.company_id, ')'), COUNT(j.jobs_id) "
                        + "FROM company c LEFT JOIN employer e ON e.company_id=c.company_id "
                        + "LEFT JOIN jobs j ON j.employer_id=e.employer_id GROUP BY c.company_id,c.company_name "
                        + "HAVING COUNT(j.jobs_id)>0 ORDER BY COUNT(j.jobs_id) DESC,c.company_id LIMIT 10", null, null);
                List<Count> rawMonths = query(c, "SELECT DATE_FORMAT(applied_date, '%Y-%m'), COUNT(*) FROM applications" + PERIOD
                        + "GROUP BY DATE_FORMAT(applied_date, '%Y-%m') ORDER BY 1", from, to);
                List<String> months = new ArrayList<>();
                for (YearMonth m=YearMonth.from(from); !m.isAfter(YearMonth.from(to)); m=m.plusMonths(1)) months.add(m.toString());
                AdminReport report = new AdminReport(from,to,totals[0],totals[1],totals[2],totals[3],totals[4],types,statuses,companies,complete(rawMonths,months));
                c.commit();
                return report;
            } catch (SQLException | RuntimeException ex) {
                try { c.rollback(); } catch (SQLException rollback) { ex.addSuppressed(rollback); }
                throw ex;
            }
        }
    }
    private List<Count> query(Connection c, String sql, LocalDate from, LocalDate to) throws SQLException {
        List<Count> rows = new ArrayList<>();
        try (PreparedStatement p = c.prepareStatement(sql)) {
            if (from != null) {
                p.setString(1, from + " 00:00:00");
                p.setString(2, to.plusDays(1) + " 00:00:00");
            }
            try (ResultSet r=p.executeQuery()) { while(r.next()) rows.add(new Count(r.getString(1),r.getLong(2))); }
        }
        return List.copyOf(rows);
    }
    private List<Count> complete(List<Count> rows, List<String> labels) {
        Map<String,Long> values = new LinkedHashMap<>();
        for (String label:labels) values.put(label,0L);
        for (Count row:rows) values.put(row.label(),row.count());
        return values.entrySet().stream().map(e->new Count(e.getKey(),e.getValue())).toList();
    }
}
