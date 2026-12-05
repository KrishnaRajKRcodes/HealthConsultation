package com.healthcare.filter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/** Rejects any POST whose _csrf parameter does not match the token stored in the session. */
@WebFilter("/*")
public class CsrfFilter implements Filter {
    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        if ("POST".equalsIgnoreCase(request.getMethod())) {
            HttpSession s = request.getSession(false);
            String expected = s == null ? null : (String) s.getAttribute("csrf");
            String actual = request.getParameter("_csrf");

            boolean valid = expected != null
                    && actual != null
                    && MessageDigest.isEqual(
                            expected.getBytes(StandardCharsets.UTF_8),
                            actual.getBytes(StandardCharsets.UTF_8)
                    );

            if (!valid) {
                response.sendError(
                        HttpServletResponse.SC_FORBIDDEN,
                        "Invalid or missing security token. Reload the page and try again."
                );
                return;
            }
        }
        chain.doFilter(req, res);
    }
}