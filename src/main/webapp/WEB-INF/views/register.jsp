<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="fragments/head.jspf" %>
<style>
  .hc-reg-stage {
    min-height: 100vh;
    width: 100%;
    padding: 32px 18px;
    display: flex;
    align-items: center;
    justify-content: center;
    background:
      radial-gradient(circle at 12% 16%, rgba(13, 148, 136, 0.16), transparent 44%),
      radial-gradient(circle at 88% 84%, rgba(37, 99, 235, 0.14), transparent 46%),
      linear-gradient(160deg, #f8fafc 0%, #eef2f7 100%);
    box-sizing: border-box;
  }
  .hc-reg-grid {
    width: 100%;
    max-width: 920px;
    display: grid;
    grid-template-columns: 0.92fr 1.18fr;
    background: #ffffff;
    border: 1px solid #e2e8f0;
    border-radius: 22px;
    overflow: hidden;
    box-shadow: 0 24px 60px rgba(15, 23, 42, 0.10);
  }
  .hc-reg-side {
    background: linear-gradient(155deg, #0f172a 0%, #0f766e 62%, #1d4ed8 128%);
    color: #f8fafc;
    padding: 36px 30px;
    display: flex;
    flex-direction: column;
    justify-content: space-between;
  }
  .hc-reg-pill {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    align-self: flex-start;
    padding: 6px 12px;
    border-radius: 999px;
    font-size: 12px;
    font-weight: 700;
    letter-spacing: 0.35px;
    background: rgba(255, 255, 255, 0.14);
    border: 1px solid rgba(255, 255, 255, 0.22);
    color: #ecfeff;
  }
  .hc-reg-title {
    margin: 22px 0 10px;
    font-size: 27px;
    font-weight: 800;
    letter-spacing: -0.02em;
    line-height: 1.18;
    color: #ffffff;
  }
  .hc-reg-copy {
    margin: 0 0 24px;
    font-size: 14px;
    line-height: 1.6;
    color: rgba(241, 245, 249, 0.88);
  }
  .hc-reg-highlights {
    display: grid;
    gap: 11px;
    margin-top: auto;
  }
  .hc-reg-item {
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
  .hc-reg-item i {
    color: #5eead4;
    font-size: 14px;
  }
  .hc-reg-form-pane {
    padding: 34px 34px 30px;
    background: #ffffff;
    display: flex;
    flex-direction: column;
    justify-content: center;
  }
  .hc-reg-head {
    margin-bottom: 18px;
  }
  .hc-reg-head h3 {
    margin: 0 0 5px;
    font-size: 23px;
    font-weight: 800;
    letter-spacing: -0.02em;
    color: #0f172a;
  }
  .hc-reg-head p {
    margin: 0;
    font-size: 13.5px;
    color: #64748b;
  }
  .hc-row-2 {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 14px;
  }
  .hc-field {
    margin-bottom: 14px;
  }
  .hc-field label {
    display: block;
    font-size: 13px;
    font-weight: 700;
    color: #334155;
    margin-bottom: 6px;
  }
  .hc-opt {
    font-weight: 600;
    color: #94a3b8;
    font-size: 12px;
  }
  .hc-input-wrap {
    position: relative;
    display: flex;
    align-items: center;
  }
  .hc-input-wrap input {
    width: 100%;
    box-sizing: border-box;
    padding: 10.5px 13px;
    border: 1.5px solid #cbd5e1;
    border-radius: 11px;
    font-size: 14px;
    color: #0f172a;
    background: #f8fafc;
    transition: border-color 0.15s ease, background 0.15s ease, box-shadow 0.15s ease;
  }
  .hc-input-wrap input.has-toggle {
    padding-right: 44px;
  }
  .hc-input-wrap input:focus {
    outline: none;
    background: #ffffff;
    border-color: #0f766e;
    box-shadow: 0 0 0 4px rgba(15, 118, 110, 0.14);
  }
  .hc-toggle-pw {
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
  .hc-toggle-pw:hover {
    color: #0f172a;
    background: #e2e8f0;
  }
  .hc-meter {
    margin-top: 7px;
  }
  .hc-meter-bar {
    height: 4px;
    width: 100%;
    background: #e2e8f0;
    border-radius: 999px;
    overflow: hidden;
  }
  .hc-meter-fill {
    height: 100%;
    width: 0%;
    background: #ef4444;
    border-radius: 999px;
    transition: width 0.2s ease, background 0.2s ease;
  }
  .hc-meter-text {
    margin-top: 4px;
    font-size: 11.5px;
    color: #64748b;
  }
  .hc-submit-btn {
    width: 100%;
    margin-top: 6px;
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
  .hc-submit-btn:hover {
    filter: brightness(1.05);
    transform: translateY(-1px);
  }
  .hc-reg-footer {
    margin-top: 18px;
    padding-top: 14px;
    border-top: 1px solid #f1f5f9;
    font-size: 13px;
    color: #64748b;
    text-align: center;
  }
  .hc-reg-footer a {
    color: #0f766e;
    font-weight: 700;
    text-decoration: none;
  }
  .hc-reg-footer a:hover {
    text-decoration: underline;
  }
  @media (max-width: 820px) {
    .hc-reg-grid {
      grid-template-columns: 1fr;
      max-width: 480px;
    }
    .hc-reg-side {
      padding: 26px 24px;
    }
    .hc-reg-form-pane {
      padding: 28px 24px;
    }
    .hc-row-2 {
      grid-template-columns: 1fr;
      gap: 0;
    }
  }
</style>

<div class="hc-reg-stage">
  <div class="hc-reg-grid">
    <div class="hc-reg-side">
      <div>
        <span class="hc-reg-pill"><i class="fa-solid fa-user-plus"></i> New Account</span>
        <h2 class="hc-reg-title">Start your care journey</h2>
        <p class="hc-reg-copy">Create a patient profile to book consultations, view care updates, and manage your health records in one place.</p>
      </div>
      <div class="hc-reg-highlights">
        <div class="hc-reg-item"><i class="fa-solid fa-calendar-check"></i> Fast appointment scheduling</div>
        <div class="hc-reg-item"><i class="fa-solid fa-lock"></i> Protected profile &amp; credentials</div>
      </div>
    </div>

    <div class="hc-reg-form-pane">
      <div class="hc-reg-head">
        <h3>Patient registration</h3>
        <p>Fill in your details below to create your account</p>
      </div>

      <%@ include file="fragments/flash.jspf" %>

      <form method="post" action="${ctx}/register">
        <input type="hidden" name="_csrf" value="${csrf}">

        <div class="hc-row-2">
          <div class="hc-field">
            <label for="regFullName">Full name</label>
            <div class="hc-input-wrap">
              <input id="regFullName" type="text" name="name" value="<c:out value='${param.name}'/>" placeholder="Full name" required autofocus>
            </div>
          </div>

          <div class="hc-field">
            <label for="regEmail">Email</label>
            <div class="hc-input-wrap">
              <input id="regEmail" type="email" name="email" value="<c:out value='${param.email}'/>" placeholder="you@example.com" required>
            </div>
          </div>
        </div>

        <div class="hc-row-2">
          <div class="hc-field">
            <label for="regPhone">Phone <span class="hc-opt">(optional)</span></label>
            <div class="hc-input-wrap">
              <input id="regPhone" type="tel" name="phone" value="<c:out value='${param.phone}'/>" placeholder="+91 98765 43210">
            </div>
          </div>

          <div class="hc-field">
            <label for="regDob">Date of birth <span class="hc-opt">(optional)</span></label>
            <div class="hc-input-wrap">
              <input id="regDob" type="date" name="dob" value="<c:out value='${param.dob}'/>">
            </div>
          </div>
        </div>

        <div class="hc-row-2">
          <div class="hc-field">
            <label for="regPassword">Password</label>
            <div class="hc-input-wrap">
              <input id="regPassword" class="has-toggle" type="password" name="password" minlength="8" placeholder="At least 8 chars" required oninput="updateRegStrength()">
              <button type="button" class="hc-toggle-pw" id="toggleRegPw" onclick="toggleRegField('regPassword', 'toggleRegPw')">Show</button>
            </div>
            <div class="hc-meter">
              <div class="hc-meter-bar">
                <div class="hc-meter-fill" id="regStrengthFill"></div>
              </div>
              <div class="hc-meter-text" id="regStrengthText">Minimum 8 characters</div>
            </div>
          </div>

          <div class="hc-field">
            <label for="regConfirmPassword">Confirm password</label>
            <div class="hc-input-wrap">
              <input id="regConfirmPassword" class="has-toggle" type="password" name="confirm" minlength="8" placeholder="Repeat password" required oninput="updateRegStrength()">
              <button type="button" class="hc-toggle-pw" id="toggleRegConfirmPw" onclick="toggleRegField('regConfirmPassword', 'toggleRegConfirmPw')">Show</button>
            </div>
          </div>
        </div>

        <button class="hc-submit-btn" type="submit">
          <i class="fa-solid fa-check"></i> Register
        </button>
      </form>

      <div class="hc-reg-footer">
        Already registered? <a href="${ctx}/login">&larr; Back to sign in</a>
      </div>
    </div>
  </div>
</div>

<script>
  function toggleRegField(inputId, btnId) {
    var input = document.getElementById(inputId);
    var btn = document.getElementById(btnId);
    if (!input || !btn) return;
    if (input.type === "password") {
      input.type = "text";
      btn.textContent = "Hide";
    } else {
      input.type = "password";
      btn.textContent = "Show";
    }
  }

  function updateRegStrength() {
    var pw = document.getElementById("regPassword");
    var cpw = document.getElementById("regConfirmPassword");
    var fill = document.getElementById("regStrengthFill");
    var text = document.getElementById("regStrengthText");
    if (!pw || !fill || !text) return;

    var val = pw.value || "";
    var score = 0;
    if (val.length >= 8) score++;
    if (val.length >= 12) score++;
    if (/[A-Z]/.test(val) && /[a-z]/.test(val)) score++;
    if (/[0-9]/.test(val) && /[^A-Za-z0-9]/.test(val)) score++;

    var widths = ["0%", "28%", "55%", "80%", "100%"];
    var colors = ["#ef4444", "#f97316", "#eab308", "#10b981", "#059669"];
    var labels = [
      "Minimum 8 characters",
      "Weak password",
      "Fair strength",
      "Good strength",
      "Strong password"
    ];

    fill.style.width = val.length === 0 ? "0%" : widths[score];
    fill.style.background = colors[score];

    if (cpw && cpw.value.length > 0 && val !== cpw.value) {
      text.textContent = "Passwords do not match yet";
      text.style.color = "#dc2626";
    } else {
      text.textContent = labels[val.length === 0 ? 0 : Math.max(1, score)];
      text.style.color = "#64748b";
    }
  }
</script>
</body>
</html>