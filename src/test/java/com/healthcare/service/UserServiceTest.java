package com.healthcare.service;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.healthcare.dao.UserDAO;
import com.healthcare.model.Patient;
import com.healthcare.model.User;
import com.healthcare.util.PasswordUtil;
import com.healthcare.util.ValidationException;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class UserServiceTest {

    private UserDAO userDAO;
    private UserService userService;

    @BeforeEach
    void setUp() {
        userDAO = mock(UserDAO.class);
        userService = new UserService(userDAO);
    }

    @Test
    void authenticate_succeedsForActiveUserWithValidPassword() throws Exception {
        Patient p = new Patient();
        p.setId(1);
        p.setEmail("alice@example.com");
        p.setActive(true);
        p.setPasswordHash(PasswordUtil.hash("Secret123!"));

        when(userDAO.findByEmail("alice@example.com")).thenReturn(p);

        User authenticated = userService.authenticate("alice@example.com", "Secret123!");
        assertNotNull(authenticated);
        assertEquals(1, authenticated.getId());
    }

    @Test
    void authenticate_rejectsDisabledAccount() throws Exception {
        Patient p = new Patient();
        p.setId(2);
        p.setEmail("disabled@example.com");
        p.setActive(false);
        p.setPasswordHash(PasswordUtil.hash("Secret123!"));

        when(userDAO.findByEmail("disabled@example.com")).thenReturn(p);

        assertThrows(ValidationException.class,
                () -> userService.authenticate("disabled@example.com", "Secret123!"));
    }

    @Test
    void authenticate_rejectsWrongPassword() throws Exception {
        Patient p = new Patient();
        p.setId(3);
        p.setEmail("bob@example.com");
        p.setActive(true);
        p.setPasswordHash(PasswordUtil.hash("Secret123!"));

        when(userDAO.findByEmail("bob@example.com")).thenReturn(p);

        assertThrows(ValidationException.class,
                () -> userService.authenticate("bob@example.com", "WrongPass!"));
    }
}