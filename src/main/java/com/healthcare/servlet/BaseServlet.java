package com.healthcare.servlet;

import com.healthcare.model.Role;
import com.healthcare.model.User;
import com.healthcare.util.ValidationException;
import java.io.IOException;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Shared servlet helpers for session user/role checks, CSRF verification,
 * Post/Redirect/Get flash messages, and JSP rendering.
 */
public abstract class BaseServlet extends HttpServlet {

    private static final int DEFAULT_SESSION_TIMEOUT_SECONDS = 30 * 60;

    protected User currentUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) {
            return null;
        }
        Object u = s.getAttribute("user");
        return (u instanceof User) ? (User) u : null;
    }

    protected User requireAuthenticatedUser(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        User me = currentUser(req);
        if (me == null || !me.isActive()) {
            redirect(req, resp, "/login");
            return null;
        }
        return me;
    }

    protected User requireRole(HttpServletRequest req, HttpServletResponse resp, Role requiredRole)
            throws IOException {
        User me = requireAuthenticatedUser(req, resp);
        if (me == null) {
            return null;
        }
        if (me.getRole() != requiredRole) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied.");
            return null;
        }
        return me;
    }

    protected HttpSession establishAuthenticatedSession(HttpServletRequest req, User user) {
        HttpSession existing = req.getSession(false);
        if (existing != null) {
            existing.invalidate();
        }
        HttpSession fresh = req.getSession(true);
        fresh.setMaxInactiveInterval(DEFAULT_SESSION_TIMEOUT_SECONDS);
        fresh.setAttribute("user", user);
        fresh.setAttribute("csrf", UUID.randomUUID().toString());
        return fresh;
    }

    protected void verifyCsrfToken(HttpServletRequest req) throws ValidationException {
        HttpSession s = req.getSession(false);
        String expected = s == null ? null : (String) s.getAttribute("csrf");
        String actual = req.getParameter("_csrf");
        if (expected == null || actual == null) {
            throw new ValidationException("Invalid or missing CSRF token.");
        }
        byte[] expBytes = expected.getBytes(StandardCharsets.UTF_8);
        byte[] actBytes = actual.getBytes(StandardCharsets.UTF_8);
        if (!MessageDigest.isEqual(expBytes, actBytes)) {
            throw new ValidationException("Invalid or missing CSRF token.");
        }
    }

    protected void flash(HttpServletRequest req, String type, String message) {
        req.getSession().setAttribute("flash", new String[]{type, message});
    }

    protected void render(HttpServletRequest req, HttpServletResponse resp, String view)
            throws ServletException, IOException {
        HttpSession s = req.getSession();
        if (s.getMaxInactiveInterval() <= 0) {
            s.setMaxInactiveInterval(DEFAULT_SESSION_TIMEOUT_SECONDS);
        }
        if (s.getAttribute("csrf") == null) {
            s.setAttribute("csrf", UUID.randomUUID().toString());
        }
        req.setAttribute("csrf", s.getAttribute("csrf"));
        Object f = s.getAttribute("flash");
        if (f != null) {
            req.setAttribute("flash", f);
            s.removeAttribute("flash");
        }
        req.getRequestDispatcher("/WEB-INF/views/" + view).forward(req, resp);
    }

    protected void redirect(HttpServletRequest req, HttpServletResponse resp, String path) throws IOException {
        resp.sendRedirect(req.getContextPath() + path);
    }

    protected String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v == null ? null : v.trim();
    }

    protected int intParam(HttpServletRequest req, String name) throws ValidationException {
        String raw = param(req, name);
        if (raw == null) {
            throw new ValidationException("Invalid request parameter: " + name);
        }
        try {
            return Integer.parseInt(raw);
        } catch (NumberFormatException e) {
            throw new ValidationException("Invalid request parameter: " + name);
        }
    }

    protected Role roleParam(HttpServletRequest req, String name) throws ValidationException {
        String raw = param(req, name);
        if (raw == null) {
            throw new ValidationException("Invalid role.");
        }
        try {
            return Role.valueOf(raw);
        } catch (IllegalArgumentException e) {
            throw new ValidationException("Invalid role.");
        }
    }
}