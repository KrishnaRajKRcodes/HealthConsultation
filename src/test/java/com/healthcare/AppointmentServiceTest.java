package com.healthcare;

import com.healthcare.dao.AppointmentDAO;
import com.healthcare.dao.ScheduleDAO;
import com.healthcare.dao.SettingsDAO;
import com.healthcare.dao.UserDAO;
import com.healthcare.model.Appointment;
import com.healthcare.model.AppointmentStatus;
import com.healthcare.model.Doctor;
import com.healthcare.model.Patient;
import com.healthcare.model.Schedule;
import com.healthcare.service.AppointmentService;
import com.healthcare.util.ValidationException;
import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

public class AppointmentServiceTest {

    private Doctor activeDoctor(int id) {
        Doctor doctor = new Doctor();
        doctor.setId(id);
        doctor.setName("Dr. Test");
        doctor.setActive(true);
        return doctor;
    }

    private Patient activePatient(int id) {
        Patient patient = new Patient();
        patient.setId(id);
        patient.setName("Patient Test");
        patient.setActive(true);
        return patient;
    }

    private Schedule workingHours(LocalTime start, LocalTime end) {
        Schedule schedule = new Schedule();
        schedule.setStartTime(start);
        schedule.setEndTime(end);
        return schedule;
    }

    @Test
    public void testBookingWithInvalidDoctor() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        when(userDAO.findById(1)).thenReturn(null);

        assertThrows(
                ValidationException.class,
                () -> service.book(2, 1, LocalDate.now().plusDays(1), LocalTime.of(10, 0), "General checkup")
        );

        verify(appointmentDAO, never()).insertAtomically(any(), anyInt());
    }

    @Test
    public void testBookingWithInvalidPatient() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        when(userDAO.findById(1)).thenReturn(activeDoctor(1));
        when(userDAO.findById(2)).thenReturn(null);

        assertThrows(
                ValidationException.class,
                () -> service.book(2, 1, LocalDate.now().plusDays(1), LocalTime.of(10, 0), "General checkup")
        );

        verify(appointmentDAO, never()).insertAtomically(any(), anyInt());
    }

    @Test
    public void testBookingInThePast() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        when(userDAO.findById(1)).thenReturn(activeDoctor(1));
        when(userDAO.findById(2)).thenReturn(activePatient(2));
        when(settingsDAO.getAll()).thenReturn(Map.of("slot_minutes", "30", "max_advance_days", "30"));

        assertThrows(
                ValidationException.class,
                () -> service.book(2, 1, LocalDate.now().minusDays(1), LocalTime.of(10, 0), "General checkup")
        );

        verify(appointmentDAO, never()).insertAtomically(any(), anyInt());
    }

    @Test
    public void testBookingOutsideDoctorSchedule() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        when(userDAO.findById(1)).thenReturn(activeDoctor(1));
        when(userDAO.findById(2)).thenReturn(activePatient(2));
        when(settingsDAO.getAll()).thenReturn(Map.of("slot_minutes", "30", "max_advance_days", "30"));
        when(scheduleDAO.findByDoctorAndDay(eq(1), any(DayOfWeek.class)))
                .thenReturn(Collections.emptyList());

        assertThrows(
                ValidationException.class,
                () -> service.book(2, 1, LocalDate.now().plusDays(1), LocalTime.of(10, 0), "General checkup")
        );

        verify(appointmentDAO, never()).insertAtomically(any(), anyInt());
    }

    @Test
    public void testDoubleBookingIsRejected() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        when(userDAO.findById(1)).thenReturn(activeDoctor(1));
        when(userDAO.findById(2)).thenReturn(activePatient(2));
        when(settingsDAO.getAll()).thenReturn(Map.of("slot_minutes", "30", "max_advance_days", "30"));
        when(scheduleDAO.findByDoctorAndDay(eq(1), any(DayOfWeek.class)))
                .thenReturn(List.of(workingHours(LocalTime.of(9, 0), LocalTime.of(17, 0))));
        when(appointmentDAO.bookedTimes(eq(1), any(LocalDate.class)))
                .thenReturn(List.of(LocalTime.of(10, 0)));

        assertThrows(
                ValidationException.class,
                () -> service.book(2, 1, LocalDate.now().plusDays(1), LocalTime.of(10, 0), "General checkup")
        );

        verify(appointmentDAO, never()).insertAtomically(any(), anyInt());
    }

    @Test
    public void testConcurrentBookingOnlyAllowsOneWinner() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        when(userDAO.findById(1)).thenReturn(activeDoctor(1));
        when(userDAO.findById(2)).thenReturn(activePatient(2));
        when(userDAO.findById(3)).thenReturn(activePatient(3));
        when(settingsDAO.getAll()).thenReturn(Map.of("slot_minutes", "30", "max_advance_days", "30"));
        when(scheduleDAO.findByDoctorAndDay(eq(1), any(DayOfWeek.class)))
                .thenReturn(List.of(workingHours(LocalTime.of(9, 0), LocalTime.of(17, 0))));
        when(appointmentDAO.bookedTimes(eq(1), any(LocalDate.class)))
                .thenReturn(Collections.emptyList());

        AtomicInteger counter = new AtomicInteger(100);
        when(appointmentDAO.insertAtomically(any(Appointment.class), eq(30)))
                .thenAnswer(inv -> {
                    synchronized (counter) {
                        if (counter.get() > 100) {
                            throw new ValidationException("That time slot is already booked.");
                        }
                        return counter.incrementAndGet();
                    }
                });

        LocalDate targetDate = LocalDate.now().plusDays(1);
        LocalTime targetTime = LocalTime.of(11, 0);

        CountDownLatch ready = new CountDownLatch(2);
        CountDownLatch start = new CountDownLatch(1);
        AtomicInteger successes = new AtomicInteger(0);
        AtomicInteger conflicts = new AtomicInteger(0);

        ExecutorService pool = Executors.newFixedThreadPool(2);
        try {
            Future<?> f1 = pool.submit(() -> {
                ready.countDown();
                start.await(5, TimeUnit.SECONDS);
                try {
                    service.book(2, 1, targetDate, targetTime, "Checkup");
                    successes.incrementAndGet();
                } catch (ValidationException e) {
                    conflicts.incrementAndGet();
                }
                return null;
            });

            Future<?> f2 = pool.submit(() -> {
                ready.countDown();
                start.await(5, TimeUnit.SECONDS);
                try {
                    service.book(3, 1, targetDate, targetTime, "Checkup");
                    successes.incrementAndGet();
                } catch (ValidationException e) {
                    conflicts.incrementAndGet();
                }
                return null;
            });

            assertTrue(ready.await(5, TimeUnit.SECONDS));
            start.countDown();
            f1.get(5, TimeUnit.SECONDS);
            f2.get(5, TimeUnit.SECONDS);
        } finally {
            pool.shutdownNow();
        }

        assertEquals(1, successes.get());
        assertEquals(1, conflicts.get());
    }

    @Test
    public void testCancelAppointment() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        Appointment appointment = new Appointment();
        appointment.setId(1);
        appointment.setPatientId(2);
        appointment.setStatus(AppointmentStatus.BOOKED);

        when(appointmentDAO.findById(1)).thenReturn(appointment);

        service.cancelByPatient(1, 2);

        verify(appointmentDAO).updateStatus(1, AppointmentStatus.CANCELLED);
    }

    @Test
    public void testCancelAppointmentWithWrongPatient() throws Exception {
        AppointmentDAO appointmentDAO = mock(AppointmentDAO.class);
        ScheduleDAO scheduleDAO = mock(ScheduleDAO.class);
        UserDAO userDAO = mock(UserDAO.class);
        SettingsDAO settingsDAO = mock(SettingsDAO.class);

        AppointmentService service = new AppointmentService(
                appointmentDAO, scheduleDAO, userDAO, settingsDAO
        );

        Appointment appointment = new Appointment();
        appointment.setId(1);
        appointment.setPatientId(2);
        appointment.setStatus(AppointmentStatus.BOOKED);

        when(appointmentDAO.findById(1)).thenReturn(appointment);

        assertThrows(
                ValidationException.class,
                () -> service.cancelByPatient(1, 99)
        );

        verify(appointmentDAO, never()).updateStatus(anyInt(), any());
    }
}