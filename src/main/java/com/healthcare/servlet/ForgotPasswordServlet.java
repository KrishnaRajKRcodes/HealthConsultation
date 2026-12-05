package com.healthcare.servlet;

import com.healthcare.service.PasswordResetService;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.UUID;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    private final PasswordResetService resetService = new PasswordResetService();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        ensureCsrfToken(req);
        String portal = sanitizePortal(req.getParameter("portal"));
        req.setAttribute("portal", portal);
        req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        ensureCsrfToken(req);
        String portal = sanitizePortal(req.getParameter("portal"));
        String email = req.getParameter("email");

        req.setAttribute("portal", portal);
        req.setAttribute("submittedEmail", email != null ? email.trim() : "");

        String rawToken = resetService.createResetToken(email);
        if (rawToken != null) {
            String encodedToken = URLEncoder.encode(rawToken, StandardCharsets.UTF_8.name());
            String encodedPortal = URLEncoder.encode(portal, StandardCharsets.UTF_8.name());
            String resetLink = req.getContextPath()
                    + "/reset-password?token=" + encodedToken
                    + "&portal=" + encodedPortal;

            // Local dev aid while no email sender is wired up; remove/guard in production
            req.setAttribute("devResetLink", resetLink);
        }

        req.setAttribute(
                "infoMessage",
                "If an active account matches that email address, a password reset link has been generated."
        );
        req.getRequestDispatcher("/forgot-password.jsp").forward(req, resp);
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