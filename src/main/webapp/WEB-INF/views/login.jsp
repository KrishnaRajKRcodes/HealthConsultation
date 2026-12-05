<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="fragments/head.jspf" %>
<style>
  .hc-login-stage {
    min-height: 100vh;
    width: 100%;
    padding: 32px 18px;
    display: flex;
    align-items: center;
    justify-content: center;
    background:
      radial-gradient(circle at 12% 18%, rgba(13, 148, 136, 0.16), transparent 42%),
      radial-gradient(circle at 88% 82%, rgba(37, 99, 235, 0.14), transparent 45%),
      linear-gradient(160deg, #f8fafc 0%, #eef2f7 100%);
    box-sizing: border-box;
  }
  .hc-login-grid {
    width: 100%;
    max-width: 860px;
    display: grid;
    grid-template-columns: 1.05fr 1fr;
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 22px;
    overflow: hidden;
    box-shadow: 0 24px 60px rgba(15, 23, 42, 0.10);
  }
  .hc-brand-pane {
    background: linear-gradient(155deg, #0f172a 0%, #0f766e 62%, #1d4ed8 125%);
    color: #f8fafc;
    padding: 36px 32px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
    position: relative;
  }
  .hc-pill {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    align-self: flex-start;
    padding: 6px 12px;
    border-radius: 999px;
    font-size: 12px;
    font-weight: 700;
    letter-spacing: 0.4px;
    background: rgba(255, 255, 255, 0.14);
    border: 1px solid rgba(255, 255, 255, 0.22);
    color: #ecfeff;
  }
  .hc-brand-title {
    margin: 22px 0 10px;
    font-size: 28px;
    font-weight: 800;
    letter-spacing: -0.02em;
    line-height: 1.18;
    color: #ffffff;
  }
  .hc-brand-copy {
    margin: 0 0 24px;
    font-size: 14px;
    line-height: 1.6;
    color: rgba(241, 245, 249, 0.86);
  }
  .hc-perks {
    display: grid;
    gap: 12px;
    margin-top: auto;
  }
  .hc-perk {
    display: flex;
    align-items: center;
    gap: 10px;
    font-size: 13px;
    color: #e2e8f0;
    background: rgba(15, 23, 42, 0.28);
    border: 1px solid rgba(255, 255, 255, 0.12);
    padding: 10px 12px;
    border-radius: 12px;
  }
  .hc-perk i {
    color: #5eead4;
    font-size: 14px;
  }
  .hc-form-pane {
    padding: 36px 34px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    background: #ffffff;
  }
  .hc-form-header {
    margin-bottom: 20px;
  }
  .hc-form-header h3 {
    margin: 0 0 6px;
    font-size: 22px;
    font-weight: 800;
    color: #0f172a;
    letter-spacing: -0.015em;
  }
  .hc-form-header p {
    margin: 0;
    font-size: 13.5px;
    color: #64748b;
  }
  .hc-field {
    margin-bottom: 16px;
  }
  .hc-field label {
    display: block;
    font-size: 13px;
    font-weight: 700;
    color: #334155;
    margin-bottom: 7px;
  }
  .hc-input-box {
    position: relative;
    display: flex;
    align-items: center;
  }
  .hc-input-box input {
    width: 100%;
    box-sizing: border-box;
    padding: 11px 42px 11px 13px;
    border: 1.5px solid #cbd5e1;
    border-radius: 11px;
    font-size: 14px;
    color: #0f172a;
    background: #f8fafc;
    transition: border-color 0.15s ease, background 0.15s ease, box-shadow 0.15s ease;
  }
  .hc-input-box input:focus {
    outline: none;
    background: #ffffff;
    border-color: #0f766e;
    box-shadow: 0 0 0 4px rgba(15, 118, 110, 0.14);
  }
  .hc-eye-btn {
    position: absolute;
    right: 8px;
    border: none;
    background: transparent;
    color: #64748b;
    font-size: 12px;
    font-weight: 700;
    padding: 5px 7px;
    border-radius: 7px;
    cursor: pointer;
  }
  .hc-eye-btn:hover {
    color: #0f172a;
    background: #e2e8f0;
  }
  .hc-meta-row {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    margin: -6px 0 18px;
  }
  .hc-forgot {
    font-size: 13px;
    font-weight: 700;
    color: #0f766e;
    text-decoration: none;
  }
  .hc-forgot:hover {
    color: #115e59;
    text-decoration: underline;
  }
  .hc-submit {
    width: 100%;
    padding: 12px 16px;
    border: none;
    border-radius: 11px;
    background: linear-gradient(135deg, #0f766e 0%, #0d9488 100%);
    color: #ffffff;
    font-size: 14.5px;
    font-weight: 700;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    box-shadow: 0 10px 20px rgba(15, 118, 110, 0.24);
    transition: transform 0.12s ease, filter 0.15s ease;
  }
  .hc-submit:hover {
    filter: brightness(1.05);
    transform: translateY(-1px);
  }
  .hc-footer-note {
    margin-top: 20px;
    padding-top: 16px;
    border-top: 1px solid #f1f5f9;
    font-size: 13px;
    color: #64748b;
    text-align: center;
  }
  .hc-footer-note a {
    color: #2563eb;
    font-weight: 700;
    text-decoration: none;
  }
  .hc-footer-note a:hover {
    text-decoration: underline;
  }
  @media (max-width: 760px) {
    .hc-login-grid {
      grid-template-columns: 1fr;
      max-width: 440px;
    }
    .hc-brand-pane {
      padding: 26px 24px;
    }
    .hc-form-pane {
      padding: 28px 24px;
    }
  }
</style>

<div class="hc-login-stage">
  <div class="hc-login-grid">
    <div class="hc-brand-pane">
      <div>
        <span class="hc-pill"><i class="fa-solid fa-heart-pulse"></i> Clinical Care Portal</span>
        <h2 class="hc-brand-title"><c:out value="${applicationScope.siteName}"/></h2>
        <p class="hc-brand-copy">Online Health Consultation Platform &mdash; unified sign in for care coordination, appointments, and records.</p>
      </div>
      <div class="hc-perks">
        <div class="hc-perk"><i class="fa-solid fa-shield-halved"></i> Session &amp; CSRF protected access</div>
        <div class="hc-perk"><i class="fa-solid fa-key"></i> Instant self-service password recovery</div>
      </div>
    </div>

    <div class="hc-form-pane">
      <div class="hc-form-header">
        <h3>Welcome back</h3>
        <p>Sign in with your registered email and password</p>
      </div>

      <%@ include file="fragments/flash.jspf" %>

      <form method="post" action="${ctx}/login">
        <input type="hidden" name="_csrf" value="${csrf}">

        <div class="hc-field">
          <label for="loginEmail">Email</label>
          <div class="hc-input-box">
            <input id="loginEmail" type="email" name="email" placeholder="you@example.com" required autofocus>
          </div>
        </div>

        <div class="hc-field">
          <label for="loginPassword">Password</label>
          <div class="hc-input-box">
            <input id="loginPassword" type="password" name="password" placeholder="Enter your password" required>
            <button type="button" class="hc-eye-btn" id="toggleLoginPw" onclick="toggleLoginPassword()">Show</button>
          </div>
        </div>

        <div class="hc-meta-row">
          <a class="hc-forgot" href="${ctx}/forgot-password">Forgot Password?</a>
        </div>

        <button class="hc-submit" type="submit">
          <i class="fa-solid fa-right-to-bracket"></i> Sign in
        </button>
      </form>

      <div class="hc-footer-note">
        New patient? <a href="${ctx}/register">Create an account</a>
      </div>
    </div>
  </div>
</div>

<script>
  function toggleLoginPassword() {
    var input = document.getElementById("loginPassword");
    var btn = document.getElementById("toggleLoginPw");
    if (!input || !btn) return;
    if (input.type === "password") {
      input.type = "text";
      btn.textContent = "Hide";
    } else {
      input.type = "password";
      btn.textContent = "Show";
    }
  }
</script>
</body>
</html>