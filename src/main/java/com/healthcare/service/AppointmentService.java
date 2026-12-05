package com.healthcare.service;

import com.healthcare.dao.AppointmentDAO;
import com.healthcare.dao.ScheduleDAO;
import com.healthcare.dao.SettingsDAO;
import com.healthcare.dao.UserDAO;
import com.healthcare.model.Appointment;
import com.healthcare.model.AppointmentStatus;
import com.healthcare.model.Role;
import com.healthcare.model.Schedule;
import com.healthcare.model.User;
import com.healthcare.util.DAOException;
import com.healthcare.util.ValidationException;
import java.time.Clock;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * Scheduling rules: working hours, slot length, atomic no double-booking,
 * and advance booking window.
 */
public class AppointmentService {

    private static final int DEFAULT_SLOT_MINUTES = 30;
    private static final int DEFAULT_MAX_ADVANCE_DAYS = 60;

    private final AppointmentDAO appointmentDAO;
    private final ScheduleDAO scheduleDAO;
    private final UserDAO userDAO;
    private final SettingsDAO settingsDAO;
    private final Clock clock;

    public AppointmentService() {
        this(
                new AppointmentDAO(),
                new ScheduleDAO(),
                new UserDAO(),
                new SettingsDAO(),
                Clock.systemDefaultZone()
        );
    }

    public AppointmentService(
            AppointmentDAO appointmentDAO,
            ScheduleDAO scheduleDAO,
            UserDAO userDAO,
            SettingsDAO settingsDAO) {
        this(appointmentDAO, scheduleDAO, userDAO, settingsDAO, Clock.systemDefaultZone());
    }

    public AppointmentService(
            AppointmentDAO appointmentDAO,
            ScheduleDAO scheduleDAO,
            UserDAO userDAO,
            SettingsDAO settingsDAO,
            Clock clock) {
        this.appointmentDAO = Objects.requireNonNull(appointmentDAO, "appointmentDAO");
        this.scheduleDAO = Objects.requireNonNull(scheduleDAO, "scheduleDAO");
        this.userDAO = Objects.requireNonNull(userDAO, "userDAO");
        this.settingsDAO = Objects.requireNonNull(settingsDAO, "settingsDAO");
        this.clock = Objects.requireNonNull(clock, "clock");
    }

    public int book(int patientId, int doctorId, LocalDate date, LocalTime time, String reason)
            throws DAOException, ValidationException {

        if (date == null || time == null) {
            throw new ValidationException("Please select a valid date and time.");
        }

        User doctor = userDAO.findById(doctorId);
        User patient = userDAO.findById(patientId);

        if (doctor == null || doctor.getRole() != Role.DOCTOR || !doctor.isActive()) {
            throw new ValidationException("The selected doctor is not available.");
        }

        if (patient == null || patient.getRole() != Role.PATIENT || !patient.isActive()) {
            throw new ValidationException("The selected patient is invalid.");
        }

        Map<String, String> cfg = settingsDAO.getAll();
        int slot = parseIntOrDefault(cfg.get("slot_minutes"), DEFAULT_SLOT_MINUTES);
        int maxDays = parseIntOrDefault(cfg.get("max_advance_days"), DEFAULT_MAX_ADVANCE_DAYS);

        LocalDateTime nowDt = LocalDateTime.now(clock);
        LocalDate today = nowDt.toLocalDate();
        LocalDateTime requestedStart = LocalDateTime.of(date, time);

        if (requestedStart.isBefore(nowDt)) {
            throw new ValidationException("You cannot book an appointment in the past.");
        }

        if (date.isAfter(today.plusDays(maxDays))) {
            throw new ValidationException(
                    "Appointments can only be booked up to " + maxDays + " days ahead."
            );
        }

        List<Schedule> daySchedules = scheduleDAO.findByDoctorAndDay(doctorId, date.getDayOfWeek());
        if (!isWithinWorkingHours(daySchedules, time, slot)) {
            throw new ValidationException("The doctor does not work at that time.");
        }

        if (conflicts(appointmentDAO.bookedTimes(doctorId, date), time, slot)) {
            throw new ValidationException("That time slot is already booked.");
        }

        String cleanReason = (reason == null || reason.trim().isEmpty()) ? null : reason.trim();

        Appointment appointment = new Appointment();
        appointment.setPatientId(patientId);
        appointment.setDoctorId(doctorId);
        appointment.setDate(date);
        appointment.setTime(time);
        appointment.setReason(cleanReason);
        appointment.setStatus(AppointmentStatus.BOOKED);

        return appointmentDAO.insertAtomically(appointment, slot);
    }

    private boolean isWithinWorkingHours(List<Schedule> schedules, LocalTime startTime, int slotMinutes) {
        if (schedules == null || schedules.isEmpty() || slotMinutes <= 0) {
            return false;
        }
        LocalTime endTime = startTime.plusMinutes(slotMinutes);
        if (!endTime.isAfter(startTime)) {
            return false;
        }
        return schedules.stream().anyMatch(s ->
                s != null
                && s.getStartTime() != null
                && s.getEndTime() != null
                && !startTime.isBefore(s.getStartTime())
                && !endTime.isAfter(s.getEndTime())
        );
    }

    private boolean conflicts(List<LocalTime> booked, LocalTime t, int slotMinutes) {
        if (booked == null || booked.isEmpty()) {
            return false;
        }
        return booked.stream()
                .filter(Objects::nonNull)
                .anyMatch(b -> Math.abs(Duration.between(b, t).toMinutes()) < slotMinutes);
    }

    public List<LocalTime> freeSlots(int doctorId, LocalDate date) throws DAOException {
        if (date == null) {
            return List.of();
        }
        int slot = parseIntOrDefault(
                settingsDAO.getAll().get("slot_minutes"),
                settingsDAO.getInt("slot_minutes", DEFAULT_SLOT_MINUTES)
        );
        List<LocalTime> booked = appointmentDAO.bookedTimes(doctorId, date);
        LocalDate today = LocalDate.now(clock);
        LocalTime now = LocalTime.now(clock);
        List<LocalTime> out = new ArrayList<>();

        for (Schedule s : scheduleDAO.findByDoctorAndDay(doctorId, date.getDayOfWeek())) {
            if (s == null || s.getStartTime() == null || s.getEndTime() == null) {
                continue;
            }
            for (LocalTime t = s.getStartTime();
                 t.plusMinutes(slot).isAfter(t) && !t.plusMinutes(slot).isAfter(s.getEndTime());
                 t = t.plusMinutes(slot)) {
                out.add(t);
            }
        }

        return out.stream()
                .filter(t -> !date.equals(today) || t.isAfter(now))
                .filter(t -> !conflicts(booked, t, slot))
                .distinct()
                .sorted()
                .collect(Collectors.toList());
    }

    public void cancelByPatient(int appointmentId, int patientId)
            throws DAOException, ValidationException {

        Appointment a = appointmentDAO.findById(appointmentId);
        if (a == null || a.getPatientId() != patientId) {
            throw new ValidationException("Appointment not found.");
        }

        if (a.getStatus() != AppointmentStatus.BOOKED) {
            throw new ValidationException("Only booked appointments can be cancelled.");
        }

        appointmentDAO.updateStatus(appointmentId, AppointmentStatus.CANCELLED);
    }

    private int parseIntOrDefault(String raw, int fallback) {
        if (raw == null || raw.isBlank()) {
            return fallback;
        }
        try {
            int parsed = Integer.parseInt(raw.trim());
            return parsed > 0 ? parsed : fallback;
        } catch (NumberFormatException e) {
            return fallback;
        }
    }
}