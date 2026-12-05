package com.healthcare.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.healthcare.dao.AppointmentDAO;
import com.healthcare.dao.ScheduleDAO;
import com.healthcare.dao.SettingsDAO;
import com.healthcare.dao.UserDAO;
import com.healthcare.model.Appointment;
import com.healthcare.model.AppointmentStatus;
import com.healthcare.model.Doctor;
import com.healthcare.model.Patient;
import com.healthcare.model.Schedule;
import com.healthcare.util.ValidationException;
import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class AppointmentServiceTest {

    private AppointmentDAO appointmentDAO;
    private ScheduleDAO scheduleDAO;
    private UserDAO userDAO;
    private SettingsDAO settingsDAO;
    private AppointmentService service;

    @BeforeEach
    void setUp() {
        appointmentDAO = mock(AppointmentDAO.class);
        scheduleDAO = mock(ScheduleDAO.class);
        userDAO = mock(UserDAO.class);
        settingsDAO = mock(SettingsDAO.class);
        Clock fixedClock = Clock.fixed(Instant.parse("2026-12-05T10:00:00Z"), ZoneOffset.UTC);
        service = new AppointmentService(appointmentDAO, scheduleDAO, userDAO, settingsDAO, fixedClock);
    }

    @Test
    void book_atomicSuccess_whenSlotIsFreeAndWithinShift() throws Exception {
        LocalDate targetDate = LocalDate.of(2026, 12, 7);
        LocalTime slotTime = LocalTime.of(10, 0);

        Doctor doc = new Doctor();
        doc.setId(10);
        doc.setActive(true);

        Patient pat = new Patient();
        pat.setId(20);
        pat.setActive(true);

        Schedule shift = new Schedule();
        shift.setDoctorId(10);
        shift.setStartTime(LocalTime.of(9, 0));
        shift.setEndTime(LocalTime.of(17, 0));

        when(userDAO.findById(10)).thenReturn(doc);
        when(userDAO.findById(20)).thenReturn(pat);
        when(settingsDAO.getAll()).thenReturn(Map.of("slot_minutes", "30", "max_advance_days", "30"));
        when(scheduleDAO.findByDoctorAndDay(10, targetDate.getDayOfWeek())).thenReturn(List.of(shift));
        when(appointmentDAO.bookedTimes(10, targetDate)).thenReturn(List.of(LocalTime.of(11, 0)));
        when(appointmentDAO.insertAtomically(any(Appointment.class), eq(30))).thenReturn(42);

        int createdId = service.book(20, 10, targetDate, slotTime, "Checkup");

        assertEquals(42, createdId);
        verify(appointmentDAO).insertAtomically(any(Appointment.class), eq(30));
    }

    @Test
    void book_rejectsConflictingSlot() throws Exception {
        LocalDate targetDate = LocalDate.of(2026, 12, 7);
        LocalTime slotTime = LocalTime.of(10, 15);

        Doctor doc = new Doctor();
        doc.setId(10);
        doc.setActive(true);

        Patient pat = new Patient();
        pat.setId(20);
        pat.setActive(true);

        Schedule shift = new Schedule();
        shift.setDoctorId(10);
        shift.setStartTime(LocalTime.of(9, 0));
        shift.setEndTime(LocalTime.of(17, 0));

        when(userDAO.findById(10)).thenReturn(doc);
        when(userDAO.findById(20)).thenReturn(pat);
        when(settingsDAO.getAll()).thenReturn(Map.of("slot_minutes", "30", "max_advance_days", "30"));
        when(scheduleDAO.findByDoctorAndDay(10, targetDate.getDayOfWeek())).thenReturn(List.of(shift));
        when(appointmentDAO.bookedTimes(10, targetDate)).thenReturn(List.of(LocalTime.of(10, 0)));

        assertThrows(ValidationException.class,
                () -> service.book(20, 10, targetDate, slotTime, "Overlap"));

        verify(appointmentDAO, never()).insertAtomically(any(), any(Integer.class));
    }

    @Test
    void cancelByPatient_rejectsOtherPatientOrNonBookedStatus() throws Exception {
        Appointment appt = new Appointment();
        appt.setId(5);
        appt.setPatientId(99);
        appt.setStatus(AppointmentStatus.BOOKED);

        when(appointmentDAO.findById(5)).thenReturn(appt);

        assertThrows(ValidationException.class, () -> service.cancelByPatient(5, 20));
        verify(appointmentDAO, never()).updateStatus(any(Integer.class), any());
    }
}