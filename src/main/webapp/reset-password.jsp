<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String token = (String) request.getAttribute("token");
    String errorMessage = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
    String csrfToken = (String) request.getAttribute("csrf");
    if ((csrfToken == null || csrfToken.isEmpty()) && session != null) {
        csrfToken = (String) session.getAttribute("csrf");
    }

    String loginHref = request.getContextPath() + "/";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password</title>
    <style>
        * {
            box-sizing: border-box;
        }
        body {
            font-family: "Segoe UI", Arial, sans-serif;
            background:
                radial-gradient(circle at 15% 15%, rgba(56, 189, 248, 0.14), transparent 45%),
                radial-gradient(circle at 85% 85%, rgba(16, 185, 129, 0.12), transparent 45%),
                #eef2f7;
            margin: 0;
            min-height: 100vh;
            padding: 40px 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #0f172a;
        }
        .shell {
            width: 100%;
            max-width: 440px;
            background: #ffffff;
            border: 1px solid #e2e8f0;
            border-radius: 16px;
            padding: 30px 28px;
            box-shadow: 0 18px 40px rgba(15, 23, 42, 0.08);
        }
        .top-row {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            margin-bottom: 14px;
        }
        .security-tag {
            font-size: 11px;
            font-weight: 700;
            color: #475569;
            background: #f1f5f9;
            padding: 5px 9px;
            border-radius: 999px;
        }
        h2 {
            margin: 0 0 6px;
            font-size: 24px;
            font-weight: 800;
            letter-spacing: -0.02em;
            color: #0f172a;
        }
        .subtitle {
            color: #64748b;
            font-size: 14px;
            line-height: 1.45;
            margin-bottom: 22px;
        }
        .field-group {
            margin-bottom: 16px;
        }
        label {
            display: block;
            font-size: 13px;
            font-weight: 700;
            margin-bottom: 7px;
            color: #334155;
        }
        .input-wrap {
            position: relative;
            display: flex;
            align-items: center;
        }
        input[type="password"],
        input[type="text"] {
            width: 100%;
            padding: 11px 44px 11px 13px;
            border: 1.5px solid #cbd5e1;
            border-radius: 10px;
            font-size: 14px;
            color: #0f172a;
            background: #f8fafc;
            transition: border-color 0.15s ease, background 0.15s ease, box-shadow 0.15s ease;
        }
        input[type="password"]:focus,
        input[type="text"]:focus {
            outline: none;
            background: #ffffff;
            border-color: #2563eb;
            box-shadow: 0 0 0 4px rgba(37, 99, 235, 0.12);
        }
        .toggle-btn {
            position: absolute;
            right: 8px;
            background: transparent;
            border: none;
            color: #64748b;
            font-size: 12px;
            font-weight: 700;
            padding: 5px 7px;
            border-radius: 6px;
            cursor: pointer;
        }
        .toggle-btn:hover {
            color: #0f172a;
            background: #e2e8f0;
        }
        .meter-box {
            margin-top: 8px;
        }
        .meter-track {
            height: 5px;
            width: 100%;
            background: #e2e8f0;
            border-radius: 999px;
            overflow: hidden;
        }
        .meter-fill {
            height: 100%;
            width: 0%;
            background: #ef4444;
            border-radius: 999px;
            transition: width 0.2s ease, background 0.2s ease;
        }
        .meter-hint {
            margin-top: 5px;
            font-size: 12px;
            color: #64748b;
        }
        .submit-btn {
            width: 100%;
            margin-top: 6px;
            padding: 12px 16px;
            background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%);
            color: #ffffff;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 8px 18px rgba(37, 99, 235, 0.25);
            transition: transform 0.12s ease, filter 0.15s ease;
        }
        .submit-btn:hover {
            filter: brightness(1.05);
            transform: translateY(-1px);
        }
        .error-banner {
            background: #fef2f2;
            border: 1px solid #fecaca;
            border-left: 4px solid #dc2626;
            color: #991b1b;
            padding: 12px 14px;
            border-radius: 10px;
            font-size: 14px;
            line-height: 1.45;
            margin-bottom: 18px;
        }
        .success-panel {
            background: linear-gradient(145deg, #f0fdf4 0%, #ecfdf5 100%);
            border: 1px solid #bbf7d0;
            border-radius: 14px;
            padding: 20px 18px;
            text-align: center;
            margin-bottom: 18px;
        }
        .success-badge {
            width: 44px;
            height: 44px;
            margin: 0 auto 12px;
            border-radius: 50%;
            background: linear-gradient(135deg, #10b981 0%, #059669 100%);
            color: #ffffff;
            font-size: 20px;
            font-weight: 800;
            display: flex;
            align-items: center;
            justify-content: center;
            box-shadow: 0 8px 18px rgba(16, 185, 129, 0.28);
        }
        .success-title {
            font-size: 17px;
            font-weight: 800;
            color: #065f46;
            margin-bottom: 6px;
        }
        .success-text {
            font-size: 14px;
            color: #047857;
            line-height: 1.45;
            margin-bottom: 16px;
        }
        .success-cta {
            display: block;
            width: 100%;
            padding: 11px 14px;
            background: linear-gradient(135deg, #059669 0%, #0d9488 100%);
            color: #ffffff;
            text-decoration: none;
            font-size: 14px;
            font-weight: 700;
            border-radius: 10px;
            box-shadow: 0 8px 18px rgba(5, 150, 105, 0.24);
        }
        .success-cta:hover {
            filter: brightness(1.05);
        }
        .footer-link {
            display: block;
            text-align: center;
            margin-top: 18px;
            font-size: 13.5px;
            font-weight: 600;
            color: #475569;
            text-decoration: none;
        }
        .footer-link:hover {
            color: #2563eb;
            text-decoration: underline;
        }
    </style>
</head>
<body>
<div class="shell">
    <div class="top-row">
        <span class="security-tag">SHA-256 Token</span>
    </div>

    <h2>Reset Password</h2>
    <div class="subtitle">Choose a strong new password of at least 8 characters to secure your account.</div>

    <% if (errorMessage != null) { %>
        <div class="error-banner"><%= errorMessage %></div>
    <% } %>

    <% if (successMessage != null) { %>
        <div class="success-panel">
            <div class="success-badge">&#10003;</div>
            <div class="success-title">Password Updated</div>
            <div class="success-text"><%= successMessage %></div>
            <a class="success-cta" href="<%= loginHref %>">Proceed to Sign In &rarr;</a>
        </div>
    <% } else if (token != null && !token.trim().isEmpty()) { %>
        <form method="post" action="<%= request.getContextPath() %>/reset-password">
            <input type="hidden" name="_csrf" value="<%= csrfToken != null ? csrfToken : "" %>">
            <input type="hidden" name="token" value="<%= token %>">

            <div class="field-group">
                <label for="newPassword">New Password</label>
                <div class="input-wrap">
                    <input type="password" id="newPassword" name="newPassword" minlength="8" required oninput="updateStrength()">
                    <button type="button" class="toggle-btn" onclick="toggleField('newPassword', this)">Show</button>
                </div>
                <div class="meter-box">
                    <div class="meter-track">
                        <div class="meter-fill" id="strengthFill"></div>
                    </div>
                    <div class="meter-hint" id="strengthHint">Minimum 8 characters</div>
                </div>
            </div>

            <div class="field-group">
                <label for="confirmPassword">Confirm New Password</label>
                <div class="input-wrap">
                    <input type="password" id="confirmPassword" name="confirmPassword" minlength="8" required oninput="updateStrength()">
                    <button type="button" class="toggle-btn" onclick="toggleField('confirmPassword', this)">Show</button>
                </div>
            </div>

            <button type="submit" class="submit-btn">Update Password</button>
        </form>

        <a class="footer-link" href="<%= loginHref %>">&larr; Back to Sign In</a>
    <% } else { %>
        <a class="footer-link" href="<%= loginHref %>">&larr; Back to Sign In</a>
    <% } %>
</div>

<script>
    function toggleField(id, btn) {
        const input = document.getElementById(id);
        if (!input || !btn) return;
        if (input.type === "password") {
            input.type = "text";
            btn.textContent = "Hide";
        } else {
            input.type = "password";
            btn.textContent = "Show";
        }
    }

    function updateStrength() {
        const pw = document.getElementById("newPassword");
        const cpw = document.getElementById("confirmPassword");
        const fill = document.getElementById("strengthFill");
        const hint = document.getElementById("strengthHint");
        if (!pw || !fill || !hint) return;

        const val = pw.value || "";
        let score = 0;
        if (val.length >= 8) score++;
        if (val.length >= 12) score++;
        if (/[A-Z]/.test(val) && /[a-z]/.test(val)) score++;
        if (/[0-9]/.test(val) && /[^A-Za-z0-9]/.test(val)) score++;

        const widths = ["0%", "28%", "55%", "80%", "100%"];
        const colors = ["#ef4444", "#f97316", "#eab308", "#10b981", "#059669"];
        const labels = [
            "Minimum 8 characters",
            "Weak — add length or variety",
            "Fair — getting stronger",
            "Good — solid password",
            "Strong — great protection"
        ];

        fill.style.width = val.length === 0 ? "0%" : widths[score];
        fill.style.background = colors[score];

        if (cpw && cpw.value.length > 0 && val !== cpw.value) {
            hint.textContent = "Passwords do not match yet";
            hint.style.color = "#dc2626";
        } else {
            hint.textContent = labels[val.length === 0 ? 0 : Math.max(1, score)];
            hint.style.color = "#64748b";
        }
    }
</script>
</body>
</html>