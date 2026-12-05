package com.healthcare.filter;

import com.healthcare.model.Role;
import com.healthcare.model.User;
import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Role-based access control for /admin, /doctor and /patient.
 */
@WebFilter(urlPatterns = {"/admin", "/doctor", "/patient"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(
            ServletRequest req,
            ServletResponse res,
            FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        // Prevent protected pages from being cached by the browser.
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setHeader("Expires", "0");

        HttpSession session = request.getSession(false);
        User user = session == null ? null : (User) session.getAttribute("user");

        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        if (!user.isActive()) {
            session.invalidate();
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String path = request.getServletPath();
        String roleName = path.substring(1).toUpperCase();

        Role required;
        try {
            required = Role.valueOf(roleName);
        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Invalid access area.");
            return;
        }

        if (user.getRole() != required) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "You do not have access to this area.");
            return;
        }

        chain.doFilter(request, response);
    }
}