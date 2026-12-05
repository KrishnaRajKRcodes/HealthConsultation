package com.healthcare.dao;

import com.healthcare.model.Appointment;
import com.healthcare.model.AppointmentStatus;
import com.healthcare.util.DAOException;
import com.healthcare.util.DBConnection;
import com.healthcare.util.ValidationException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class AppointmentDAO implements CrudDAO<Appointment> {

    private static final String BASE =
            "SELECT a.id,a.patient_id,a.doctor_id,a.appt_date,a.appt_time,a.status,a.reason,"
          + "p.name AS patient_name,d.name AS doctor_name FROM appointments a "
          + "JOIN users p ON a.patient_id=p.id JOIN users d ON a.doctor_id=d.id ";
    private static final String ORDER = " ORDER BY a.appt_date DESC, a.appt_time DESC";

    private Appointment map(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setId(rs.getInt("id"));
        a.setPatientId(rs.getInt("patient_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        a.setDate(rs.getDate("appt_date").toLocalDate());
        a.setTime(rs.getTime("appt_time").toLocalTime());
        a.setStatus(AppointmentStatus.valueOf(rs.getString("status")));
        a.setReason(rs.getString("reason"));
        a.setPatientName(rs.getString("patient_name"));
        a.setDoctorName(rs.getString("doctor_name"));
        return a;
    }

    private List<Appointment> query(String where, Object... args) throws DAOException {
        List<Appointment> list = new ArrayList<>();
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(BASE + where + ORDER)) {
            for (int i = 0; i < args.length; i++) {
                ps.setObject(i + 1, args[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
        } catch (SQLException e) {
            throw new DAOException("Could not load appointments", e);
        }
        return list;
    }

    @Override
    public int insert(Appointment a) throws DAOException {
        String sql = "INSERT INTO appointments(patient_id,doctor_id,appt_date,appt_time,status,reason) VALUES(?,?,?,?,?,?)";
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, a.getPatientId());
            ps.setInt(2, a.getDoctorId());
            ps.setDate(3, Date.valueOf(a.getDate()));
            ps.setTime(4, Time.valueOf(a.getTime()));
            ps.setString(5, a.getStatusName());
            ps.setString(6, a.getReason());
            ps.executeUpdate();
            try (ResultSet k = ps.getGeneratedKeys()) {
                return k.next() ? k.getInt(1) : 0;
            }
        } catch (SQLException e) {
            throw new DAOException("Could not book appointment: " + e.getMessage(), e);
        }
    }

    /**
     * Atomically books an appointment using a per-doctor/per-date lock row
     * so concurrent requests cannot double-book overlapping slots.
     */
    public int insertAtomically(Appointment a, int slotMinutes)
            throws DAOException, ValidationException {

        String upsertLockSql =
                "INSERT INTO doctor_booking_locks(doctor_id, booking_date) "
              + "VALUES(?, ?) "
              + "ON DUPLICATE KEY UPDATE doctor_id = VALUES(doctor_id)";

        String selectLockSql =
                "SELECT doctor_id FROM doctor_booking_locks "
              + "WHERE doctor_id=? AND booking_date=? "
              + "FOR UPDATE";

        String checkSql =
                "SELECT appt_time FROM appointments "
              + "WHERE doctor_id=? AND appt_date=? AND status='BOOKED'";

        String insertSql =
                "INSERT INTO appointments("
              + "patient_id,doctor_id,appt_date,appt_time,status,reason"
              + ") VALUES(?,?,?,?,?,?)";

        Date sqlDate = Date.valueOf(a.getDate());

        try (Connection c = DBConnection.get()) {
            boolean previousAutoCommit = c.getAutoCommit();
            c.setAutoCommit(false);

            try {
                try (PreparedStatement ps = c.prepareStatement(upsertLockSql)) {
                    ps.setInt(1, a.getDoctorId());
                    ps.setDate(2, sqlDate);
                    ps.executeUpdate();
                }

                try (PreparedStatement ps = c.prepareStatement(selectLockSql)) {
                    ps.setInt(1, a.getDoctorId());
                    ps.setDate(2, sqlDate);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new DAOException("Could not acquire booking lock.");
                        }
                    }
                }

                try (PreparedStatement ps = c.prepareStatement(checkSql)) {
                    ps.setInt(1, a.getDoctorId());
                    ps.setDate(2, sqlDate);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            LocalTime bookedTime = rs.getTime("appt_time").toLocalTime();
                            long minutesApart = Math.abs(
                                    Duration.between(bookedTime, a.getTime()).toMinutes()
                            );
                            if (minutesApart < slotMinutes) {
                                throw new ValidationException("That time slot is already booked.");
                            }
                        }
                    }
                }

                int generatedId = 0;
                try (PreparedStatement ps = c.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, a.getPatientId());
                    ps.setInt(2, a.getDoctorId());
                    ps.setDate(3, sqlDate);
                    ps.setTime(4, Time.valueOf(a.getTime()));
                    ps.setString(5, a.getStatusName());
                    ps.setString(6, a.getReason());
                    ps.executeUpdate();

                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            generatedId = keys.getInt(1);
                        }
                    }
                }

                c.commit();
                return generatedId;

            } catch (ValidationException e) {
                rollbackQuietly(c);
                throw e;
            } catch (SQLException e) {
                rollbackQuietly(c);
                throw new DAOException("Could not book appointment: " + e.getMessage(), e);
            } finally {
                try {
                    c.setAutoCommit(previousAutoCommit);
                } catch (SQLException ignored) {
                    // Connection will close cleanly in try-with-resources
                }
            }
        } catch (SQLException e) {
            throw new DAOException("Could not complete appointment booking.", e);
        }
    }

    private void rollbackQuietly(Connection c) {
        try {
            c.rollback();
        } catch (SQLException ignored) {
            // Preserve the original exception
        }
    }

    @Override
    public Appointment findById(int id) throws DAOException {
        List<Appointment> l = query("WHERE a.id=?", id);
        return l.isEmpty() ? null : l.get(0);
    }

    @Override
    public List<Appointment> findAll() throws DAOException {
        return query("");
    }

    public List<Appointment> findByPatient(int patientId) throws DAOException {
        return query("WHERE a.patient_id=?", patientId);
    }

    public List<Appointment> findByDoctor(int doctorId) throws DAOException {
        return query("WHERE a.doctor_id=?", doctorId);
    }

    @Override
    public boolean update(Appointment a) throws DAOException {
        String sql = "UPDATE appointments SET appt_date=?,appt_time=?,status=?,reason=? WHERE id=?";
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(a.getDate()));
            ps.setTime(2, Time.valueOf(a.getTime()));
            ps.setString(3, a.getStatusName());
            ps.setString(4, a.getReason());
            ps.setInt(5, a.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DAOException("Could not update appointment", e);
        }
    }

    public boolean updateStatus(int id, AppointmentStatus status) throws DAOException {
        String sql = "UPDATE appointments SET status=? WHERE id=?";
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, status.name());
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DAOException("Could not update status", e);
        }
    }

    @Override
    public boolean delete(int id) throws DAOException {
        String sql = "DELETE FROM appointments WHERE id=?";
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new DAOException("Could not delete appointment", e);
        }
    }

    /** Times already taken (status BOOKED) for a doctor on a date. */
    public List<LocalTime> bookedTimes(int doctorId, LocalDate date) throws DAOException {
        List<LocalTime> times = new ArrayList<>();
        String sql = "SELECT appt_time FROM appointments WHERE doctor_id=? AND appt_date=? AND status='BOOKED'";
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setDate(2, Date.valueOf(date));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    times.add(rs.getTime(1).toLocalTime());
                }
            }
        } catch (SQLException e) {
            throw new DAOException("Could not check availability", e);
        }
        return times;
    }

    /** Authorisation helper: has this doctor ever had an appointment with this patient? */
    public boolean hasRelationship(int doctorId, int patientId) throws DAOException {
        String sql = "SELECT 1 FROM appointments WHERE doctor_id=? AND patient_id=? LIMIT 1";
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setInt(2, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            throw new DAOException("Query failed", e);
        }
    }

    private Map<String, Integer> groupCount(String sql, List<String> seedKeys) throws DAOException {
        Map<String, Integer> m = new LinkedHashMap<>();
        for (String k : seedKeys) {
            m.put(k, 0);
        }
        try (Connection c = DBConnection.get();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                m.put(rs.getString(1), rs.getInt(2));
            }
        } catch (SQLException e) {
            throw new DAOException("Analytics failed", e);
        }
        return m;
    }

    public Map<String, Integer> countByStatus() throws DAOException {
        List<String> keys = new ArrayList<>();
        for (AppointmentStatus s : AppointmentStatus.values()) {
            keys.add(s.name());
        }
        return groupCount("SELECT status, COUNT(*) FROM appointments GROUP BY status", keys);
    }

    public Map<String, Integer> countPerDoctor() throws DAOException {
        return groupCount("SELECT d.name, COUNT(*) FROM appointments a JOIN users d ON a.doctor_id=d.id "
                + "GROUP BY d.name ORDER BY COUNT(*) DESC", Collections.emptyList());
    }
}