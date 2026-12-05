package com.healthcare.servlet;

import com.healthcare.service.PasswordResetService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {

    private static final int MIN_PASSWORD_LENGTH = 8;

    private final PasswordResetService resetService = new PasswordResetService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        ensureCsrfToken(req);
        String token = req.getParameter("token");
        String portal = sanitizePortal(req.getParameter("portal"));

        req.setAttribute("token", token != null ? token.trim() : "");
        req.setAttribute("portal", portal);

        if (token == null || token.isBlank()) {
            req.setAttribute("errorMessage", "Invalid or missing password reset token.");
        }
        req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        ensureCsrfToken(req);
        String token = req.getParameter("token");
        String portal = sanitizePortal(req.getParameter("portal"));
        String newPassword = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        String trimmedToken = token != null ? token.trim() : "";
        req.setAttribute("token", trimmedToken);
        req.setAttribute("portal", portal);

        if (trimmedToken.isEmpty()) {
            req.setAttribute("errorMessage", "Invalid or missing password reset token.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        if (newPassword == null || newPassword.length() < MIN_PASSWORD_LENGTH) {
            req.setAttribute(
                    "errorMessage",
                    "Password must be at least " + MIN_PASSWORD_LENGTH + " characters long."
            );
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("errorMessage", "Passwords do not match.");
            req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
            return;
        }

        boolean updated = resetService.resetPassword(trimmedToken, newPassword);
        if (updated) {
            req.setAttribute("successMessage", "Your password has been updated. You can now sign in.");
        } else {
            req.setAttribute("errorMessage", "This reset link is invalid, expired, or has already been used.");
        }

        req.getRequestDispatcher("/reset-password.jsp").forward(req, resp);
    }

    private void ensureCsrfToken(HttpServletRequest req) {
        HttpSession session = req.getSession(true);
        Object existing = session.getAttribute("csrf");
        String token;
        if (existing instanceof String && !((String) existing).isEmpty()) {
            token = (String) existing;
        } else {
            token = UUID.randomUUID().toString();
            session.setAttribute("csrf", token);
        }
        req.setAttribute("csrf", token);
    }

    private String sanitizePortal(String rawPortal) {
        if (rawPortal == null) {
            return "patient";
        }
        String normalized = rawPortal.trim().toLowerCase();
        if ("admin".equals(normalized)) {
            return "admin";
        }
        if ("doctor".equals(normalized)) {
            return "doctor";
        }
        return "patient";
    }
}