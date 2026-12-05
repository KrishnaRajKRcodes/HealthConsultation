package com.healthcare.service;

import com.healthcare.dao.UserDAO;
import com.healthcare.model.Doctor;
import com.healthcare.model.Patient;
import com.healthcare.model.Role;
import com.healthcare.model.User;
import com.healthcare.model.UserFactory;
import com.healthcare.util.DAOException;
import com.healthcare.util.DBConnection;
import com.healthcare.util.PasswordUtil;
import com.healthcare.util.ValidationException;
import com.healthcare.util.ValidationUtil;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;

/** Business rules for accounts: validation, hashing, authentication. */
public class UserService {
    private final UserDAO userDAO;

    public UserService() {
        this(new UserDAO());
    }

    public UserService(UserDAO userDAO) {
        this.userDAO = userDAO;
    }

    public User authenticate(String email, String password) throws DAOException, ValidationException {
        String mail = ValidationUtil.email(email);
        User u = userDAO.findByEmail(mail);
        if (u == null || password == null || !PasswordUtil.verify(password, u.getPasswordHash())) {
            throw new ValidationException("Invalid email or password.");
        }
        if (!u.isActive()) {
            throw new ValidationException("This account has been disabled. Contact an administrator.");
        }
        return u;
    }

    /** extra = specialization (doctor) or date of birth yyyy-MM-dd (patient, optional). */
    public User createUser(String name, String email, String password, Role role, String phone, String extra)
            throws DAOException, ValidationException {
        User u = build(role, name, email, phone, extra);
        u.setPasswordHash(PasswordUtil.hash(ValidationUtil.password(password)));
        u.setId(userDAO.insert(u));
        return u;
    }

    public void updateUser(int id, String name, String email, Role role, String phone, String extra, boolean active)
            throws DAOException, ValidationException {
        User u = build(role, name, email, phone, extra);
        u.setId(id);
        u.setActive(active);
        if (!userDAO.update(u)) {
            throw new ValidationException("User not found.");
        }
    }

    /** Self-service profile update; optional password change runs in one transaction. */
    public User updateProfile(User current, String name, String phone, String extra, String newPassword)
            throws DAOException, ValidationException {
        User u = build(current.getRole(), name, current.getEmail(), phone, extra);
        u.setId(current.getId());
        u.setActive(current.isActive());

        String passwordHash = null;
        if (newPassword != null && !newPassword.isEmpty()) {
            passwordHash = PasswordUtil.hash(ValidationUtil.password(newPassword));
        }

        try (Connection c = DBConnection.get()) {
            boolean previousAutoCommit = c.getAutoCommit();
            c.setAutoCommit(false);
            try {
                if (!userDAO.update(c, u)) {
                    throw new ValidationException("Profile could not be updated.");
                }
                if (passwordHash != null) {
                    if (!userDAO.updatePassword(c, current.getId(), passwordHash)) {
                        throw new DAOException("Could not change password");
                    }
                }
                c.commit();
            } catch (ValidationException | DAOException e) {
                rollbackQuietly(c);
                throw e;
            } catch (Exception e) {
                rollbackQuietly(c);
                throw new DAOException("Could not update profile", e);
            } finally {
                try {
                    c.setAutoCommit(previousAutoCommit);
                } catch (SQLException ignored) {
                }
            }
        } catch (SQLException e) {
            throw new DAOException("Could not complete profile transaction", e);
        }

        return userDAO.findById(current.getId());
    }

    private void rollbackQuietly(Connection c) {
        try {
            c.rollback();
        } catch (SQLException ignored) {
        }
    }

    private User build(Role role, String name, String email, String phone, String extra) throws ValidationException {
        User u = UserFactory.create(role);
        u.setName(ValidationUtil.required(name, "Name"));
        u.setEmail(ValidationUtil.email(email));
        u.setPhone(ValidationUtil.optionalPhone(phone));
        if (u instanceof Doctor) {
            ((Doctor) u).setSpecialization(ValidationUtil.required(extra, "Specialization"));
        }
        if (u instanceof Patient) {
            LocalDate dob = ValidationUtil.optionalDate(extra, "Date of birth");
            if (dob != null && dob.isAfter(LocalDate.now())) {
                throw new ValidationException("Date of birth cannot be in the future.");
            }
            ((Patient) u).setDateOfBirth(dob);
        }
        return u;
    }
}