<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String portal = (String) request.getAttribute("portal");
    if (portal == null || portal.trim().isEmpty()) {
        portal = "patient";
    }
    String submittedEmail = (String) request.getAttribute("submittedEmail");
    String infoMessage = (String) request.getAttribute("infoMessage");
    String devResetLink = (String) request.getAttribute("devResetLink");
    String csrfToken = (String) request.getAttribute("csrf");
    if ((csrfToken == null || csrfToken.isEmpty()) && session != null) {
        Object sessCsrf = session.getAttribute("csrf");
        if (sessCsrf != null) {
            csrfToken = sessCsrf.toString();
        }
    }

    String loginHref = request.getContextPath() + "/login";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Forgot Password</title>
    <style>
        * {
            box-sizing: border-box;
        }
        body {
            font-family: "Segoe UI", Arial, sans-serif;
            background:
                radial-gradient(circle at 12% 14%, rgba(6, 182, 212, 0.18), transparent 42%),
                radial-gradient(circle at 88% 18%, rgba(99, 102, 241, 0.14), transparent 44%),
                radial-gradient(circle at 75% 88%, rgba(16, 185, 129, 0.15), transparent 46%),
                linear-gradient(155deg, #f8fafc 0%, #e9eff6 100%);
            margin: 0;
            min-height: 100vh;
            padding: 40px 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #0f172a;
        }
        .fp-shell {
            position: relative;
            width: 100%;
            max-width: 446px;
            background: rgba(255, 255, 255, 0.96);
            backdrop-filter: blur(12px);
            border: 1px solid rgba(226, 232, 240, 0.95);
            border-radius: 22px;
            padding: 32px 28px 28px;
            overflow: hidden;
            box-shadow:
                0 24px 50px rgba(15, 23, 42, 0.10),
                0 2px 6px rgba(15, 23, 42, 0.04);
        }
        .fp-shell::before {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #0d9488 0%, #0284c7 52%, #6366f1 100%);
        }
        .fp-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            margin-bottom: 18px;
        }
        .fp-icon-badge {
            width: 42px;
            height: 42px;
            border-radius: 13px;
            background: linear-gradient(135deg, rgba(13, 148, 136, 0.14) 0%, rgba(2, 132, 199, 0.16) 100%);
            border: 1px solid rgba(14, 165, 233, 0.25);
            color: #0f766e;
            font-size: 18px;
            font-weight: 800;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.7);
        }
        .fp-step-tag {
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.35px;
            color: #334155;
            background: #f1f5f9;
            border: 1px solid #e2e8f0;
            padding: 6px 11px;
            border-radius: 999px;
        }
        h2 {
            margin: 0 0 7px;
            font-size: 25px;
            font-weight: 800;
            letter-spacing: -0.025em;
            color: #0f172a;
        }
        .fp-subtitle {
            color: #64748b;
            font-size: 14px;
            line-height: 1.55;
            margin-bottom: 22px;
        }
        .fp-info {
            background: linear-gradient(135deg, #f0f9ff 0%, #eff6ff 100%);
            border: 1px solid #bae6fd;
            border-left: 4px solid #0284c7;
            color: #0c4a6e;
            padding: 12px 14px;
            border-radius: 12px;
            font-size: 13.5px;
            line-height: 1.5;
            margin-bottom: 18px;
        }
        .magic-card {
            background: linear-gradient(145deg, #0b1120 0%, #172554 100%);
            border: 1px solid rgba(125, 211, 252, 0.28);
            border-radius: 15px;
            padding: 16px;
            margin-bottom: 20px;
            color: #f8fafc;
            box-shadow: 0 14px 28px rgba(15, 23, 42, 0.20);
        }
        .magic-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            margin-bottom: 12px;
        }
        .magic-label {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            font-weight: 700;
            color: #f8fafc;
        }
        .pulse-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #34d399;
            box-shadow: 0 0 0 4px rgba(52, 211, 153, 0.22);
            flex-shrink: 0;
        }
        .magic-tag {
            font-size: 11px;
            font-weight: 700;
            color: #a7f3d0;
            background: rgba(16, 185, 129, 0.15);
            border: 1px solid rgba(52, 211, 153, 0.35);
            padding: 3px 9px;
            border-radius: 999px;
            white-space: nowrap;
        }
        .magic-path {
            background: rgba(2, 6, 23, 0.8);
            border: 1px dashed rgba(147, 197, 253, 0.36);
            border-radius: 9px;
            padding: 10px 12px;
            font-family: Consolas, "Courier New", monospace;
            font-size: 12px;
            line-height: 1.45;
            color: #bae6fd;
            word-break: break-all;
            margin-bottom: 14px;
        }
        .magic-cta {
            display: block;
            width: 100%;
            text-align: center;
            text-decoration: none;
            background: linear-gradient(90deg, #34d399 0%, #38bdf8 100%);
            color: #09111e;
            font-size: 14px;
            font-weight: 700;
            padding: 10.5px 14px;
            border-radius: 10px;
            transition: filter 0.15s ease, transform 0.12s ease;
        }
        .magic-cta:hover {
            filter: brightness(1.06);
            transform: translateY(-1px);
        }
        .fp-field {
            margin-bottom: 18px;
        }
        label {
            display: block;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 7px;
            color: #334155;
        }
        input[type="email"] {
            width: 100%;
            padding: 12px 14px;
            border: 1.5px solid #cbd5e1;
            border-radius: 12px;
            font-size: 14px;
            color: #0f172a;
            background: #f8fafc;
            transition: border-color 0.15s ease, background 0.15s ease, box-shadow 0.15s ease;
        }
        input[type="email"]:focus {
            outline: none;
            background: #ffffff;
            border-color: #0284c7;
            box-shadow: 0 0 0 4px rgba(2, 132, 199, 0.14);
        }
        .fp-submit {
            width: 100%;
            padding: 12.5px 16px;
            background: linear-gradient(135deg, #0f766e 0%, #0284c7 55%, #4f46e5 100%);
            color: #ffffff;
            border: none;
            border-radius: 12px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 12px 22px rgba(2, 132, 199, 0.24);
            transition: transform 0.12s ease, filter 0.15s ease;
        }
        .fp-submit:hover {
            filter: brightness(1.06);
            transform: translateY(-1px);
        }
        .fp-footer {
            display: block;
            text-align: center;
            margin-top: 20px;
            font-size: 13.5px;
            font-weight: 600;
            color: #475569;
            text-decoration: none;
            transition: color 0.15s ease;
        }
        .fp-footer:hover {
            color: #0284c7;
            text-decoration: underline;
        }
    </style>
</head>
<body>
<div class="fp-shell">
    <div class="fp-top">
        <span class="fp-icon-badge" aria-hidden="true">&#128273;</span>
        <span class="fp-step-tag">Recovery Step 1 of 2</span>
    </div>

    <h2>Forgot Password</h2>
    <div class="fp-subtitle">Enter your registered email address and we'll generate a secure password reset link.</div>

    <% if (infoMessage != null) { %>
        <div class="fp-info"><%= infoMessage %></div>
    <% } %>

    <% if (devResetLink != null) { %>
        <div class="magic-card">
            <div class="magic-top">
                <span class="magic-label">
                    <span class="pulse-dot"></span>
                    Magic Reset Pass
                </span>
                <span class="magic-tag">Single-Use &bull; 20m</span>
            </div>
            <div class="magic-path"><%= devResetLink %></div>
            <a class="magic-cta" href="<%= devResetLink %>">Continue to Password Reset &rarr;</a>
        </div>
    <% } %>

    <form method="post" action="<%= request.getContextPath() %>/forgot-password">
        <input type="hidden" name="_csrf" value="<%= csrfToken != null ? csrfToken : "" %>">
        <input type="hidden" name="portal" value="<%= portal %>">

        <div class="fp-field">
            <label for="email">Email Address</label>
            <input type="email"
                   id="email"
                   name="email"
                   value="<%= submittedEmail != null ? submittedEmail : "" %>"
                   placeholder="name@example.com"
                   required>
        </div>

        <button type="submit" class="fp-submit">Send Reset Link</button>
    </form>

    <a class="fp-footer" href="<%= loginHref %>">&larr; Back to Sign In</a>
</div>
</body>
</html>