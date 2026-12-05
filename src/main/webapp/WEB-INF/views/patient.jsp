<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="fragments/head.jspf" %>
<link rel="stylesheet" href="${ctx}/css/patient-modern.css">
<c:set var="formAction" value="${ctx}/patient"/>
<div class="layout patient-modern" id="patientPortalLayout">
<aside class="sidebar" id="patientSidebar">

    <div class="sidebar-brand-row">
        <h2>
            <i class="fa-solid fa-heart-pulse"></i>
            <span class="sidebar-label"><c:out value="${applicationScope.siteName}"/></span>
        </h2>
        <button type="button" class="sidebar-collapse-mini" id="sidebarInnerToggleBtn" title="Toggle sidebar width" aria-label="Toggle sidebar width">
            <i class="fa-solid fa-angles-left"></i>
        </button>
    </div>

    <a class="${section eq 'book' ? 'active' : ''}"
       href="${ctx}/patient?section=book" title="Consultation Booking">
        <i class="fa-solid fa-calendar-plus"></i>
        <span class="sidebar-label">Consultation Booking</span>
    </a>

    <a class="${section eq 'advice' ? 'active' : ''}"
       href="${ctx}/patient?section=advice" title="Medical Advice">
        <i class="fa-solid fa-stethoscope"></i>
        <span class="sidebar-label">Medical Advice</span>
    </a>

    <a class="${section eq 'records' ? 'active' : ''}"
       href="${ctx}/patient?section=records" title="Health Records">
        <i class="fa-solid fa-file-medical"></i>
        <span class="sidebar-label">Health Records</span>
    </a>

    <a class="${section eq 'messages' ? 'active' : ''}"
       href="${ctx}/patient?section=messages" title="Messages">
        <i class="fa-solid fa-comments"></i>
        <span class="sidebar-label">Messages</span>
    </a>

    <a class="${section eq 'profile' ? 'active' : ''}"
       href="${ctx}/patient?section=profile" title="Profile">
        <i class="fa-solid fa-user-gear"></i>
        <span class="sidebar-label">Profile</span>
    </a>

    <a href="${ctx}/logout" id="patientLogoutTrigger" class="sidebar-logout-link" title="Logout">
        <i class="fa-solid fa-right-from-bracket"></i>
        <span class="sidebar-label">Logout</span>
    </a>

</aside>
<main>
<header class="patient-topbar" aria-label="Workspace header">
  <div class="patient-topbar-left">
    <button type="button" class="topbar-toggle-btn" id="sidebarToggleBtn" aria-label="Expand or retract side panel" title="Expand or retract side panel">
      <i class="fa-solid fa-bars-staggered"></i>
      <span id="sidebarToggleLabel">Retract</span>
    </button>
  </div>

  <div class="patient-topbar-right">
    <!-- Notification Bell & Popover -->
    <div class="notif-wrapper" id="patientNotifWrapper">
      <button type="button" class="notif-bell-btn" id="patientNotifBtn" aria-expanded="false" aria-controls="patientNotifPopover" aria-label="Notifications">
        <i class="fa-regular fa-bell"></i>
        <span class="notif-badge" id="patientNotifBadge">0</span>
      </button>

      <div class="notif-popover" id="patientNotifPopover" hidden role="region" aria-label="Recent notifications">
        <div class="notif-popover-head">
          <strong>Notifications</strong>
          <button type="button" class="notif-mark-read-btn" id="notifMarkAllReadBtn">Mark all read</button>
        </div>
        <div class="notif-list" id="patientNotifList"></div>
      </div>
    </div>

    <!-- Patient Profile Link (Photo + Name -> Profile Page) -->
    <a class="patient-topbar-pill" id="patientTopbarProfile" href="${ctx}/patient?section=profile" title="Open profile management">
      <span class="patient-avatar-badge">
        <img id="topbarAvatarImg" class="patient-avatar-img" alt="Patient photo" hidden>
        <span id="topbarAvatarFallback"><i class="fa-solid fa-user"></i></span>
      </span>
      <span class="patient-topbar-name"><c:out value="${sessionScope.user.name}"/></span>
    </a>
  </div>
</header>

<%@ include file="fragments/flash.jspf" %>

<c:if test="${section eq 'book'}">
  <h1>Consultation Booking</h1>

  <div class="patient-stats" id="patientApptStats">
    <div class="stat">
      <b id="patTotalAppts">0</b>
      <span>Total appointments</span>
    </div>
    <div class="stat booked">
      <b id="patBookedAppts">0</b>
      <span>Booked</span>
    </div>
    <div class="stat completed">
      <b id="patCompletedAppts">0</b>
      <span>Completed</span>
    </div>
    <div class="stat cancelled">
      <b id="patCancelledAppts">0</b>
      <span>Cancelled</span>
    </div>
  </div>

  <div class="upcoming-spotlight" id="upcomingVisitSpotlight" hidden>
    <div class="spotlight-left">
      <span class="spotlight-badge"><i class="fa-solid fa-calendar-day"></i> Next Scheduled Visit</span>
      <strong id="spotlightVisitTitle">Upcoming Consultation</strong>
    </div>
    <span class="spotlight-meta" id="spotlightVisitMeta">--</span>
  </div>

  <div class="card">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-calendar-day"></i> 1. Choose a doctor and date</h3>
        <p class="muted card-subcopy">Select a specialist and preferred date to inspect open consultation slots.</p>
      </div>
      <span class="studio-badge"><i class="fa-solid fa-clock"></i> Step 1 of 2</span>
    </div>

    <div class="quick-date-strip" id="quickDateStrip" aria-label="Quick date shortcuts">
      <span class="quick-date-label"><i class="fa-solid fa-bolt"></i> Quick date:</span>
      <button type="button" class="quick-date-btn" data-offset="0">Today</button>
      <button type="button" class="quick-date-btn" data-offset="1">Tomorrow</button>
      <button type="button" class="quick-date-btn" data-offset="3">+3 Days</button>
      <button type="button" class="quick-date-btn" data-offset="7">+7 Days</button>
    </div>

    <form method="get" action="${ctx}/patient" class="grid" id="patientCheckSlotForm">
      <input type="hidden" name="section" value="book">
      <label>Doctor
        <select name="doctorId" required>
          <option value="">-- select --</option>
          <c:forEach var="d" items="${doctors}">
            <option value="${d.id}" ${selectedDoctorId eq d.id ? 'selected' : ''}><c:out value="${d.name}"/> - <c:out value="${d.extra}"/></option>
          </c:forEach>
        </select>
      </label>
      <label>Date<input type="date" name="date" id="patientBookingDateInput" min="${today}" value="${selectedDate}" required></label>
      <button class="btn"><i class="fa-solid fa-magnifying-glass"></i> Check availability</button>
    </form>
  </div>

  <c:if test="${not empty selectedDoctor}">
    <div class="card slot-picker-card">
      <div class="card-header-split">
        <div>
          <h3><i class="fa-solid fa-user-doctor"></i> <c:out value="${selectedDoctor.name}"/> - weekly hours</h3>
          <p class="muted card-subcopy">
            <c:forEach var="s" items="${doctorSchedule}">${s.day} ${s.startTime}-${s.endTime} &nbsp;|&nbsp; </c:forEach>
            <c:if test="${empty doctorSchedule}">This doctor has not published working hours yet.</c:if>
          </p>
        </div>
        <span class="studio-badge"><i class="fa-solid fa-calendar-check"></i> Step 2</span>
      </div>
      <c:if test="${not empty selectedDate}">
        <h3 class="slot-subhead">2. Pick a free time on ${selectedDate}</h3>
        <c:choose>
          <c:when test="${empty slots}"><p class="muted">No free slots on this date. Try another day.</p></c:when>
          <c:otherwise>
            <div class="slot-pills-bar" id="slotQuickPills" aria-label="Quick select free time slot">
              <c:forEach var="t" items="${slots}" varStatus="st">
                <button type="button" class="slot-pill-btn ${st.first ? 'is-selected' : ''}" data-slot-time="${t}">${t}</button>
              </c:forEach>
            </div>

            <form method="post" action="${ctx}/patient" id="patientBookingForm" data-specialty="<c:out value='${selectedDoctor.extra}'/>">
              <input type="hidden" name="_csrf" value="${csrf}">
              <input type="hidden" name="action" value="bookAppointment">
              <input type="hidden" name="doctorId" value="${selectedDoctorId}">
              <input type="hidden" name="date" value="${selectedDate}">
              <input type="hidden" name="paymentRef" id="patientPaymentRefInput" value="">

              <div class="grid booking-details-grid">
                <label>Time
                  <select name="time" id="patientSlotSelect">
                    <c:forEach var="t" items="${slots}"><option value="${t}">${t}</option></c:forEach>
                  </select>
                </label>
                <label>Reason for visit<input name="reason" id="patientVisitReasonInput" maxlength="255" placeholder="Symptoms or check-up note..."></label>
              </div>

              <!-- Embedded Payment Portal -->
              <div class="payment-portal-box" id="patientPaymentPortal">
                <div class="payment-portal-head">
                  <div>
                    <h4><i class="fa-solid fa-credit-card"></i> Consultation Payment Gateway</h4>
                    <p class="muted payment-subcopy">Enter valid payment credentials to confirm your slot with <c:out value="${selectedDoctor.name}"/>.</p>
                  </div>
                  <span class="payment-secure-pill"><i class="fa-solid fa-shield-halved"></i> 256-Bit Encrypted</span>
                </div>

                <div class="payment-grid">
                  <div class="payment-methods-col">
                    <span class="payment-field-label">Select payment method</span>
                    <div class="payment-method-tabs" role="tablist" aria-label="Payment method">
                      <button type="button" class="pay-method-btn is-active" data-method="UPI">
                        <i class="fa-solid fa-mobile-screen-button"></i> UPI
                      </button>
                      <button type="button" class="pay-method-btn" data-method="CARD">
                        <i class="fa-regular fa-credit-card"></i> Card
                      </button>
                      <button type="button" class="pay-method-btn" data-method="NETBANKING">
                        <i class="fa-solid fa-building-columns"></i> Net Banking
                      </button>
                    </div>

                    <div class="pay-input-panel" id="payPanelUPI">
                      <label>UPI ID (e.g. name@okaxis, user@ybl)
                        <input type="text" id="payUpiId" placeholder="patient@okaxis" autocomplete="off">
                      </label>
                      <span class="pay-hint-text">Format: 2+ letters/digits/._- followed by @ and 2+ letters (no spaces or consecutive dots).</span>
                    </div>

                    <div class="pay-input-panel" id="payPanelCARD" hidden>
                      <div class="card-fields-row">
                        <label>Card number
                          <input type="text" id="payCardNumber" inputmode="numeric" maxlength="19" placeholder="4111 2222 3333 4444" autocomplete="off">
                        </label>
                        <label>Expiry (MM/YY)
                          <input type="text" id="payCardExpiry" maxlength="5" placeholder="08/29" autocomplete="off">
                        </label>
                        <label>CVV
                          <input type="password" id="payCardCvv" inputmode="numeric" maxlength="4" placeholder="123" autocomplete="off">
                        </label>
                      </div>
                      <span class="pay-hint-text">Requires a valid 13-19 digit card number, MM/YY expiry, and 3-4 digit CVV.</span>
                    </div>

                    <div class="pay-input-panel" id="payPanelNETBANKING" hidden>
                      <div class="netbanking-fields-row">
                        <label>Select bank
                          <select id="payBankSelect">
                            <option value="">-- choose bank --</option>
                            <option value="HDFC Bank">HDFC Bank NetBanking</option>
                            <option value="ICICI Bank">ICICI Bank NetBanking</option>
                            <option value="State Bank of India">State Bank of India (SBI)</option>
                            <option value="Axis Bank">Axis Bank NetBanking</option>
                          </select>
                        </label>
                        <label>User / Customer ID
                          <input type="text" id="payNetUserId" maxlength="24" placeholder="CUST10492" autocomplete="off">
                        </label>
                      </div>
                      <span class="pay-hint-text">Requires selecting a bank and entering a 5-24 character alphanumeric User ID.</span>
                    </div>

                    <p class="pay-error-msg" id="payValidationError" hidden role="alert"></p>
                  </div>

                  <aside class="payment-summary-col">
                    <div class="pay-summary-title">Fee Summary</div>
                    <div class="pay-summary-line">
                      <span>Consultation Fee</span>
                      <strong id="payConsultFee">&#8377;500</strong>
                    </div>
                    <div class="pay-summary-line">
                      <span>Booking &amp; Care Fee</span>
                      <strong id="payBookingFee">&#8377;25</strong>
                    </div>
                    <div class="pay-summary-divider"></div>
                    <div class="pay-summary-total">
                      <span>Total Payable</span>
                      <strong id="payTotalAmount">&#8377;525</strong>
                    </div>
                    <div class="pay-token-preview">
                      <span>Txn Ref</span>
                      <code id="payTxnCodePreview">HC-PAY-READY</code>
                    </div>
                  </aside>
                </div>

                <div class="row booking-submit-row">
                  <button type="submit" class="btn" id="payAndBookBtn">
                    <i class="fa-solid fa-lock"></i> Pay <span id="payBtnAmountLabel">&#8377;525</span> &amp; Confirm Booking
                  </button>
                </div>
              </div>
            </form>
          </c:otherwise>
        </c:choose>
      </c:if>
    </div>
  </c:if>

  <div class="card">
    <div class="role-segmented-bar" id="patientQuickStatusPills" aria-label="Quick appointment status filter">
      <button type="button" class="role-seg-btn is-active" data-status-pill="ALL">
        <i class="fa-solid fa-layer-group"></i>
        <span>All Visits</span>
        <em class="role-seg-count" id="patPillCountALL">0</em>
      </button>
      <button type="button" class="role-seg-btn" data-status-pill="BOOKED">
        <i class="fa-solid fa-calendar-check"></i>
        <span>Booked</span>
        <em class="role-seg-count" id="patPillCountBOOKED">0</em>
      </button>
      <button type="button" class="role-seg-btn" data-status-pill="COMPLETED">
        <i class="fa-solid fa-circle-check"></i>
        <span>Completed</span>
        <em class="role-seg-count" id="patPillCountCOMPLETED">0</em>
      </button>
      <button type="button" class="role-seg-btn" data-status-pill="CANCELLED">
        <i class="fa-solid fa-ban"></i>
        <span>Cancelled</span>
        <em class="role-seg-count" id="patPillCountCANCELLED">0</em>
      </button>
    </div>

    <div class="section-toolbar">
      <div class="section-toolbar-left">
        <h3><i class="fa-solid fa-list-check"></i> My appointments</h3>
        <span class="count-pill" id="patientApptsCount">Showing all ${appointments.size()} appointments</span>
        <span class="completion-rate-pill" id="patientCompletionRate">0% completed</span>
      </div>
      <div class="section-toolbar-filters">
        <div class="search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="patientApptSearch" placeholder="Search doctor or date..." aria-label="Search my appointments">
        </div>
        <select id="patientApptStatusFilter" aria-label="Filter appointments by status">
          <option value="ALL">All Statuses</option>
          <option value="BOOKED">BOOKED</option>
          <option value="COMPLETED">COMPLETED</option>
          <option value="CANCELLED">CANCELLED</option>
        </select>
        <button type="button" class="reset-filter-btn" id="patientApptReset">
          <i class="fa-solid fa-rotate-left"></i> Reset
        </button>
      </div>
    </div>

    <table class="appointments-table" id="patientAppointmentsTable">
      <thead>
        <tr><th>Date</th><th>Time</th><th>Doctor</th><th>Status</th><th>Action</th></tr>
      </thead>
      <tbody>
        <c:forEach var="a" items="${appointments}">
          <tr class="patient-appt-row"
              data-date="${a.date}"
              data-time="${a.time}"
              data-doctor="<c:out value='${a.doctorName}'/>"
              data-status="<c:out value='${a.statusName}'/>">
            <td class="time-cell">${a.date}</td>
            <td class="time-cell">${a.time}</td>
            <td class="doc-name"><i class="fa-solid fa-user-doctor"></i> <c:out value="${a.doctorName}"/></td>
            <td><span class="badge badge-${a.statusName}">${a.statusName}</span></td>
            <td>
              <c:if test="${a.statusName eq 'BOOKED'}">
                <form method="post" action="${ctx}/patient"
                      data-confirm-title="Cancel this appointment?"
                      data-confirm-copy="This will release your scheduled slot with <c:out value='${a.doctorName}'/> on ${a.date} at ${a.time}."
                      data-confirm-cta="Yes, cancel visit">
                  <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="cancelAppointment"><input type="hidden" name="id" value="${a.id}">
                  <button type="submit" class="btn danger small">Cancel</button>
                </form>
              </c:if>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty appointments}"><tr><td colspan="5" class="muted empty-table-cell">No appointments yet.</td></tr></c:if>
        <tr id="patientApptsEmptyRow" hidden>
          <td colspan="5" class="muted empty-table-cell">No matching appointments for the current filter.</td>
        </tr>
      </tbody>
    </table>
  </div>

  <script>
    (function() {
      const dateInput = document.getElementById('patientBookingDateInput');
      const quickDateBtns = Array.from(document.querySelectorAll('#quickDateStrip .quick-date-btn'));

      function formatOffsetIso(daysOffset) {
        const base = new Date();
        base.setDate(base.getDate() + daysOffset);
        const y = base.getFullYear();
        const m = String(base.getMonth() + 1).padStart(2, '0');
        const d = String(base.getDate()).padStart(2, '0');
        return y + '-' + m + '-' + d;
      }

      quickDateBtns.forEach(btn => {
        btn.addEventListener('click', function() {
          const offset = parseInt(btn.getAttribute('data-offset') || '0', 10);
          const candidate = formatOffsetIso(Number.isFinite(offset) ? offset : 0);
          if (dateInput) {
            const minAttr = (dateInput.getAttribute('min') || '').trim();
            dateInput.value = minAttr && candidate < minAttr ? minAttr : candidate;
          }
          quickDateBtns.forEach(b => b.classList.remove('is-selected'));
          btn.classList.add('is-selected');
        });
      });

      const slotPills = Array.from(document.querySelectorAll('#slotQuickPills .slot-pill-btn'));
      const slotSelect = document.getElementById('patientSlotSelect');
      slotPills.forEach(pill => {
        pill.addEventListener('click', function() {
          const val = pill.getAttribute('data-slot-time') || '';
          if (slotSelect && val) slotSelect.value = val;
          slotPills.forEach(p => p.classList.remove('is-selected'));
          pill.classList.add('is-selected');
        });
      });

      const bookingForm = document.getElementById('patientBookingForm');
      if (bookingForm) {
        const spec = (bookingForm.getAttribute('data-specialty') || '').toLowerCase();
        let consultFee = 500;
        if (spec.includes('cardio') || spec.includes('neuro') || spec.includes('ortho') || spec.includes('surg')) {
          consultFee = 800;
        } else if (spec.includes('derma') || spec.includes('pedia') || spec.includes('ent') || spec.includes('gyne')) {
          consultFee = 600;
        }
        const bookingFee = 25;
        const totalPayable = consultFee + bookingFee;

        const consultFeeEl = document.getElementById('payConsultFee');
        const bookingFeeEl = document.getElementById('payBookingFee');
        const totalEl = document.getElementById('payTotalAmount');
        const btnAmtEl = document.getElementById('payBtnAmountLabel');
        const txnPreviewEl = document.getElementById('payTxnCodePreview');
        const paymentRefInput = document.getElementById('patientPaymentRefInput');

        if (consultFeeEl) consultFeeEl.textContent = '\u20B9' + consultFee;
        if (bookingFeeEl) bookingFeeEl.textContent = '\u20B9' + bookingFee;
        if (totalEl) totalEl.textContent = '\u20B9' + totalPayable;
        if (btnAmtEl) btnAmtEl.textContent = '\u20B9' + totalPayable;

        let activeMethod = 'UPI';
        const methodBtns = Array.from(bookingForm.querySelectorAll('.pay-method-btn'));
        const panels = {
          UPI: document.getElementById('payPanelUPI'),
          CARD: document.getElementById('payPanelCARD'),
          NETBANKING: document.getElementById('payPanelNETBANKING')
        };
        const errEl = document.getElementById('payValidationError');
        const upiInput = document.getElementById('payUpiId');
        const cardNumInput = document.getElementById('payCardNumber');
        const cardExpInput = document.getElementById('payCardExpiry');
        const cardCvvInput = document.getElementById('payCardCvv');
        const bankSelect = document.getElementById('payBankSelect');
        const netUserInput = document.getElementById('payNetUserId');

        const upiRegex = /^[a-zA-Z0-9][a-zA-Z0-9._-]{1,254}@[a-zA-Z]{2,64}$/;

        function isValidUpiId(val) {
          const v = (val || '').trim();
          if (!upiRegex.test(v)) return false;
          const parts = v.split('@');
          if (parts.length !== 2) return false;
          const handle = parts[0];
          const psp = parts[1];
          if (handle.includes('..') || handle.endsWith('.')) return false;
          if (!/[a-zA-Z0-9]/.test(handle)) return false;
          return /^[a-zA-Z]{2,64}$/.test(psp);
        }

        function passesLuhn(digits) {
          let sum = 0;
          let shouldDouble = false;
          for (let i = digits.length - 1; i >= 0; i--) {
            let d = parseInt(digits.charAt(i), 10);
            if (!Number.isFinite(d)) return false;
            if (shouldDouble) {
              d *= 2;
              if (d > 9) d -= 9;
            }
            sum += d;
            shouldDouble = !shouldDouble;
          }
          return digits.length >= 13 && digits.length <= 19 && (sum % 10 === 0);
        }

        function isValidExpiry(mmYY) {
          const m = /^(\d{2})\/(\d{2})$/.exec((mmYY || '').trim());
          if (!m) return false;
          const month = parseInt(m[1], 10);
          const year = 2000 + parseInt(m[2], 10);
          if (month < 1 || month > 12) return false;
          const now = new Date();
          const curYear = now.getFullYear();
          const curMonth = now.getMonth() + 1;
          if (year < curYear || year > curYear + 15) return false;
          if (year === curYear && month < curMonth) return false;
          return true;
        }

        if (cardNumInput) {
          cardNumInput.addEventListener('input', function() {
            const digits = cardNumInput.value.replace(/\D/g, '').slice(0, 19);
            const grouped = digits.match(/.{1,4}/g);
            cardNumInput.value = grouped ? grouped.join(' ') : '';
          });
        }

        if (cardExpInput) {
          cardExpInput.addEventListener('input', function() {
            const digits = cardExpInput.value.replace(/\D/g, '').slice(0, 4);
            cardExpInput.value = digits.length > 2 ? digits.slice(0, 2) + '/' + digits.slice(2) : digits;
          });
        }

        function setErr(msg) {
          if (!errEl) return;
          if (msg) {
            errEl.textContent = msg;
            errEl.hidden = false;
          } else {
            errEl.textContent = '';
            errEl.hidden = true;
          }
        }

        function refreshTxnCode() {
          const rand = Math.floor(100000 + Math.random() * 900000);
          const code = 'HC-' + activeMethod + '-' + rand;
          if (txnPreviewEl) txnPreviewEl.textContent = code;
          if (paymentRefInput) paymentRefInput.value = code + ' (' + totalPayable + ')';
        }
        refreshTxnCode();

        methodBtns.forEach(btn => {
          btn.addEventListener('click', function() {
            activeMethod = btn.getAttribute('data-method') || 'UPI';
            methodBtns.forEach(b => b.classList.remove('is-active'));
            btn.classList.add('is-active');
            Object.keys(panels).forEach(k => {
              if (panels[k]) panels[k].hidden = (k !== activeMethod);
            });
            setErr('');
            refreshTxnCode();
          });
        });

        bookingForm.addEventListener('submit', function(e) {
          setErr('');
          if (activeMethod === 'UPI') {
            const upiVal = (upiInput?.value || '').trim();
            if (!isValidUpiId(upiVal)) {
              e.preventDefault();
              setErr('Invalid UPI ID syntax. Use format like name@okaxis or user@ybl (at least 2 chars before @ and letters after @).');
              upiInput?.focus();
              return;
            }
          } else if (activeMethod === 'CARD') {
            const digits = (cardNumInput?.value || '').replace(/\D/g, '');
            const exp = (cardExpInput?.value || '').trim();
            const cvv = (cardCvvInput?.value || '').replace(/\D/g, '');
            if (!passesLuhn(digits)) {
              e.preventDefault();
              setErr('Invalid card number. Enter a valid 13-19 digit card number.');
              cardNumInput?.focus();
              return;
            }
            if (!isValidExpiry(exp)) {
              e.preventDefault();
              setErr('Invalid or expired card date. Use a valid future MM/YY expiry.');
              cardExpInput?.focus();
              return;
            }
            if (!/^\d{3,4}$/.test(cvv)) {
              e.preventDefault();
              setErr('Invalid CVV. Enter 3 or 4 digits.');
              cardCvvInput?.focus();
              return;
            }
          } else if (activeMethod === 'NETBANKING') {
            const bankVal = (bankSelect?.value || '').trim();
            const userVal = (netUserInput?.value || '').trim();
            if (!bankVal) {
              e.preventDefault();
              setErr('Please select your bank for Net Banking.');
              bankSelect?.focus();
              return;
            }
            if (!/^[a-zA-Z0-9_.-]{5,24}$/.test(userVal)) {
              e.preventDefault();
              setErr('Invalid Net Banking User ID. Enter 5-24 letters, numbers, dots, or underscores.');
              netUserInput?.focus();
              return;
            }
          }
          refreshTxnCode();
        });
      }

      const rows = Array.from(document.querySelectorAll('#patientAppointmentsTable tbody tr.patient-appt-row'));
      let booked = 0, completed = 0, cancelled = 0;
      let nextBookedRow = null;

      rows.forEach(r => {
        const s = (r.getAttribute('data-status') || '').trim().toUpperCase();
        if (s === 'BOOKED') {
          booked++;
          if (!nextBookedRow) {
            nextBookedRow = r;
          } else {
            const curKey = (r.getAttribute('data-date') || '') + ' ' + (r.getAttribute('data-time') || '');
            const bestKey = (nextBookedRow.getAttribute('data-date') || '') + ' ' + (nextBookedRow.getAttribute('data-time') || '');
            if (curKey < bestKey) nextBookedRow = r;
          }
        } else if (s === 'COMPLETED') completed++;
        else if (s === 'CANCELLED') cancelled++;
      });

      const pillMap = {
        ALL: document.getElementById('patPillCountALL'),
        BOOKED: document.getElementById('patPillCountBOOKED'),
        COMPLETED: document.getElementById('patPillCountCOMPLETED'),
        CANCELLED: document.getElementById('patPillCountCANCELLED')
      };
      if (pillMap.ALL) pillMap.ALL.textContent = String(rows.length);
      if (pillMap.BOOKED) pillMap.BOOKED.textContent = String(booked);
      if (pillMap.COMPLETED) pillMap.COMPLETED.textContent = String(completed);
      if (pillMap.CANCELLED) pillMap.CANCELLED.textContent = String(cancelled);

      const totalEl = document.getElementById('patTotalAppts');
      const bookedEl = document.getElementById('patBookedAppts');
      const completedEl = document.getElementById('patCompletedAppts');
      const cancelledEl = document.getElementById('patCancelledAppts');
      const rateEl = document.getElementById('patientCompletionRate');

      if (totalEl) totalEl.textContent = String(rows.length);
      if (bookedEl) bookedEl.textContent = String(booked);
      if (completedEl) completedEl.textContent = String(completed);
      if (cancelledEl) cancelledEl.textContent = String(cancelled);
      if (rateEl) {
        const pct = rows.length > 0 ? Math.round((completed * 100) / rows.length) : 0;
        rateEl.textContent = pct + '% completed';
      }

      const spotlightEl = document.getElementById('upcomingVisitSpotlight');
      const spotlightTitleEl = document.getElementById('spotlightVisitTitle');
      const spotlightMetaEl = document.getElementById('spotlightVisitMeta');
      if (nextBookedRow && spotlightEl && spotlightTitleEl && spotlightMetaEl) {
        const docName = (nextBookedRow.getAttribute('data-doctor') || 'Doctor').trim();
        const visitDate = (nextBookedRow.getAttribute('data-date') || '').trim();
        const visitTime = (nextBookedRow.getAttribute('data-time') || '').trim();
        spotlightTitleEl.textContent = docName;
        spotlightMetaEl.textContent = visitDate + (visitTime ? ' at ' + visitTime : '');
        spotlightEl.hidden = false;
      }

      const searchInput = document.getElementById('patientApptSearch');
      const statusSelect = document.getElementById('patientApptStatusFilter');
      const resetBtn = document.getElementById('patientApptReset');
      const countPill = document.getElementById('patientApptsCount');
      const emptyRow = document.getElementById('patientApptsEmptyRow');
      const statusPills = Array.from(document.querySelectorAll('#patientQuickStatusPills .role-seg-btn'));

      if (!rows.length) return;

      function syncStatusPills(selectedStatus) {
        statusPills.forEach(p => {
          p.classList.toggle('is-active', (p.getAttribute('data-status-pill') || 'ALL') === selectedStatus);
        });
      }

      statusPills.forEach(pill => {
        pill.addEventListener('click', function() {
          const st = pill.getAttribute('data-status-pill') || 'ALL';
          if (statusSelect) statusSelect.value = st;
          syncStatusPills(st);
          applyApptFilters();
        });
      });

      function applyApptFilters() {
        const q = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
        const st = statusSelect ? statusSelect.value : 'ALL';
        syncStatusPills(st);
        let visible = 0;

        rows.forEach(row => {
          const d = (row.getAttribute('data-date') || '').toLowerCase();
          const t = (row.getAttribute('data-time') || '').toLowerCase();
          const doc = (row.getAttribute('data-doctor') || '').toLowerCase();
          const rowSt = (row.getAttribute('data-status') || '').trim();

          const matchesQuery = !q || d.includes(q) || t.includes(q) || doc.includes(q);
          const matchesStatus = st === 'ALL' || rowSt === st;
          const show = matchesQuery && matchesStatus;
          row.hidden = !show;
          if (show) visible++;
        });

        if (emptyRow) emptyRow.hidden = visible > 0;
        if (countPill) {
          countPill.textContent = visible === rows.length
            ? 'Showing all ' + rows.length + (rows.length === 1 ? ' appointment' : ' appointments')
            : 'Showing ' + visible + ' of ' + rows.length + ' appointments';
        }
      }

      if (searchInput) searchInput.addEventListener('input', applyApptFilters);
      if (statusSelect) statusSelect.addEventListener('change', applyApptFilters);
      if (resetBtn) {
        resetBtn.addEventListener('click', function() {
          if (searchInput) searchInput.value = '';
          if (statusSelect) statusSelect.value = 'ALL';
          applyApptFilters();
        });
      }
    })();
  </script>
</c:if>

<c:if test="${section eq 'advice'}">
  <div class="advice-top-bar">
    <div>
      <h1>Medical Advice</h1>
      <p class="muted card-subcopy">Clinical recommendations and prescriptions shared after your consultations.</p>
    </div>
    <span class="studio-badge"><i class="fa-solid fa-notes-medical"></i> ${consultations.size()} Notes</span>
  </div>
  <div class="advice-feed">
    <c:forEach var="c" items="${consultations}">
      <div class="card advice-entry-card">
        <div class="row between advice-entry-header">
          <div class="doc-title-group">
            <span class="doc-avatar-pill"><i class="fa-solid fa-user-doctor"></i></span>
            <b><c:out value="${c.doctorName}"/></b>
          </div>
          <div class="advice-header-right">
            <span class="visit-date-badge"><i class="fa-regular fa-calendar"></i> ${c.appointmentDate}</span>
            <button type="button" class="copy-advice-btn" title="Copy medical advice">
              <i class="fa-regular fa-copy"></i> Copy
            </button>
          </div>
        </div>
        <div class="advice-block">
          <h4><i class="fa-solid fa-notes-medical"></i> Advice</h4>
          <p class="advice-copy-source"><c:out value="${c.advice}"/></p>
        </div>
        <c:if test="${not empty c.prescription}">
          <div class="rx-box">
            <h4><i class="fa-solid fa-prescription"></i> Prescription</h4>
            <p class="rx-copy-source"><c:out value="${c.prescription}"/></p>
          </div>
        </c:if>
      </div>
    </c:forEach>
  </div>
  <c:if test="${empty consultations}"><div class="card muted empty-table-cell">You have not received any medical advice yet.</div></c:if>

  <script>
    (function() {
      document.querySelectorAll('.advice-entry-card .copy-advice-btn').forEach(btn => {
        btn.addEventListener('click', function() {
          const card = btn.closest('.advice-entry-card');
          if (!card) return;
          const docName = (card.querySelector('.doc-title-group b')?.textContent || '').trim();
          const dateText = (card.querySelector('.visit-date-badge')?.textContent || '').trim();
          const adviceText = (card.querySelector('.advice-copy-source')?.textContent || '').trim();
          const rxText = (card.querySelector('.rx-copy-source')?.textContent || '').trim();

          let payload = docName + (dateText ? ' (' + dateText + ')' : '') + '\nAdvice: ' + adviceText;
          if (rxText) payload += '\nPrescription: ' + rxText;

          if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(payload).catch(() => {});
          }
          const orig = btn.innerHTML;
          btn.innerHTML = '<i class="fa-solid fa-check"></i> Copied';
          btn.classList.add('is-copied');
          setTimeout(() => {
            btn.innerHTML = orig;
            btn.classList.remove('is-copied');
          }, 1500);
        });
      });
    })();
  </script>
</c:if>

<c:if test="${section eq 'records'}">
  <h1>Health Records</h1>
  <div class="card">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-file-circle-plus"></i> Add record</h3>
        <p class="muted card-subcopy">Log diagnoses, allergies, medications, or lab results to keep your chart up to date.</p>
      </div>
      <span class="studio-badge"><i class="fa-solid fa-shield-heart"></i> Personal Chart</span>
    </div>
    <form method="post" action="${ctx}/patient" class="grid">
      <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="addRecord">
      <label>Type
        <select name="recordType">
          <option>Diagnosis</option><option>Allergy</option><option>Medication</option><option>Lab result</option><option>Vaccination</option><option>Surgery</option><option>Other</option>
        </select>
      </label>
      <label>Date<input type="date" name="recordDate" required></label>
      <label>Description<textarea name="description" rows="2" required></textarea></label>
      <button class="btn"><i class="fa-solid fa-plus"></i> Add</button>
    </form>
  </div>

  <div class="card records-breakdown-card" id="recordsCategorySummary">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-chart-simple"></i> Chart Snapshot by Category</h3>
        <p class="muted card-subcopy">Distribution of entries across your recorded health categories.</p>
      </div>
      <span class="studio-badge">${records.size()} Total Entries</span>
    </div>
    <div class="category-chips-grid" id="recordCategoryChips"></div>
  </div>

  <div class="card">
    <div class="section-toolbar">
      <div class="section-toolbar-left">
        <h3><i class="fa-solid fa-folder-open"></i> Saved records</h3>
        <span class="count-pill" id="patientRecordsCount">Showing all ${records.size()} records</span>
      </div>
      <div class="section-toolbar-filters">
        <div class="search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="patientRecordSearch" placeholder="Search type, date, or details..." aria-label="Search health records">
        </div>
        <select id="patientRecordTypeFilter" aria-label="Filter records by type">
          <option value="ALL">All Types</option>
        </select>
        <button type="button" class="reset-filter-btn" id="patientRecordReset">
          <i class="fa-solid fa-rotate-left"></i> Reset
        </button>
      </div>
    </div>

    <table class="records-table" id="patientRecordsTable">
      <thead>
        <tr><th>Date</th><th>Type</th><th>Description</th><th>Actions</th></tr>
      </thead>
      <tbody>
        <c:forEach var="r" items="${records}">
          <tr class="patient-record-row"
              data-date="${r.recordDate}"
              data-type="<c:out value='${r.recordType}'/>"
              data-desc="<c:out value='${r.description}'/>">
            <td class="time-cell">${r.recordDate}</td>
            <td><span class="record-type-pill"><c:out value="${r.recordType}"/></span></td>
            <td class="record-desc-cell"><c:out value="${r.description}"/></td>
            <td class="actions-cell">
              <details>
                <summary>Edit</summary>
                <form method="post" action="${ctx}/patient" class="inline-edit-form">
                  <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="updateRecord"><input type="hidden" name="id" value="${r.id}">
                  <label>Type<input name="recordType" value="<c:out value='${r.recordType}'/>" required></label>
                  <label>Date<input type="date" name="recordDate" value="${r.recordDate}" required></label>
                  <label>Description<textarea name="description" rows="2" required><c:out value="${r.description}"/></textarea></label>
                  <div class="row"><button class="btn small">Save</button></div>
                </form>
              </details>
              <form method="post" action="${ctx}/patient"
                    data-confirm-title="Delete this health record?"
                    data-confirm-copy="This will permanently remove your <c:out value='${r.recordType}'/> entry dated ${r.recordDate}."
                    data-confirm-cta="Yes, delete record">
                <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="deleteRecord"><input type="hidden" name="id" value="${r.id}">
                <button type="submit" class="btn danger small">Delete</button>
              </form>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty records}"><tr><td colspan="4" class="muted empty-table-cell">No records yet.</td></tr></c:if>
        <tr id="patientRecordsEmptyRow" hidden>
          <td colspan="4" class="muted empty-table-cell">No matching health records for the current filter.</td>
        </tr>
      </tbody>
    </table>
  </div>

  <script>
    (function() {
      const searchInput = document.getElementById('patientRecordSearch');
      const typeSelect = document.getElementById('patientRecordTypeFilter');
      const resetBtn = document.getElementById('patientRecordReset');
      const countPill = document.getElementById('patientRecordsCount');
      const emptyRow = document.getElementById('patientRecordsEmptyRow');
      const chipsWrap = document.getElementById('recordCategoryChips');
      const rows = Array.from(document.querySelectorAll('#patientRecordsTable tbody tr.patient-record-row'));

      if (!rows.length) {
        if (chipsWrap) chipsWrap.innerHTML = '<span class="muted">No health records logged yet.</span>';
        return;
      }

      const typeCounts = {};
      rows.forEach(row => {
        const t = (row.getAttribute('data-type') || '').trim();
        if (t) typeCounts[t] = (typeCounts[t] || 0) + 1;
      });

      const types = Object.keys(typeCounts);
      types.forEach(t => {
        if (typeSelect) {
          const opt = document.createElement('option');
          opt.value = t;
          opt.textContent = t;
          typeSelect.appendChild(opt);
        }
        if (chipsWrap) {
          const item = document.createElement('div');
          item.className = 'category-chip-card';
          item.innerHTML = '<span>' + t + '</span><strong>' + typeCounts[t] + '</strong>';
          item.addEventListener('click', function() {
            if (typeSelect) {
              typeSelect.value = typeSelect.value === t ? 'ALL' : t;
              applyRecordFilters();
            }
          });
          chipsWrap.appendChild(item);
        }
      });

      function applyRecordFilters() {
        const q = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
        const t = typeSelect ? typeSelect.value : 'ALL';
        let visible = 0;

        rows.forEach(row => {
          const d = (row.getAttribute('data-date') || '').toLowerCase();
          const rt = (row.getAttribute('data-type') || '').trim();
          const desc = (row.getAttribute('data-desc') || '').toLowerCase();

          const matchesQuery = !q || d.includes(q) || rt.toLowerCase().includes(q) || desc.includes(q);
          const matchesType = t === 'ALL' || rt === t;
          const show = matchesQuery && matchesType;
          row.hidden = !show;
          if (show) visible++;
        });

        if (emptyRow) emptyRow.hidden = visible > 0;
        if (countPill) {
          countPill.textContent = visible === rows.length
            ? 'Showing all ' + rows.length + (rows.length === 1 ? ' record' : ' records')
            : 'Showing ' + visible + ' of ' + rows.length + ' records';
        }
      }

      if (searchInput) searchInput.addEventListener('input', applyRecordFilters);
      if (typeSelect) typeSelect.addEventListener('change', applyRecordFilters);
      if (resetBtn) {
        resetBtn.addEventListener('click', function() {
          if (searchInput) searchInput.value = '';
          if (typeSelect) typeSelect.value = 'ALL';
          applyRecordFilters();
        });
      }
    })();
  </script>
</c:if>

<c:if test="${section eq 'profile'}">
  <div class="profile-top-bar">
    <div>
      <h1>Profile Management</h1>
      <p class="muted card-subcopy">Personalize your profile photo, contact details, birth date, and account password.</p>
    </div>
    <span class="studio-badge"><i class="fa-solid fa-sparkles"></i> Care Identity</span>
  </div>

  <div class="profile-studio">
    <div class="card profile-form-card">
      <div class="card-header-split">
        <div>
          <h3><i class="fa-solid fa-id-badge"></i> Personal details &amp; photo</h3>
          <p class="muted card-subcopy">Upload a profile photo or update your contact and security credentials.</p>
        </div>
        <span class="studio-badge"><i class="fa-solid fa-user-check"></i> Patient Account</span>
      </div>

      <div class="profile-photo-upload-box">
        <div class="profile-photo-preview-wrap">
          <img id="profilePhotoPreviewImg" class="profile-photo-preview" alt="Profile photo preview" hidden>
          <span id="profilePhotoPreviewFallback" class="profile-photo-fallback"><i class="fa-solid fa-user"></i></span>
        </div>
        <div class="profile-photo-actions">
          <strong>Profile Photo</strong>
          <span class="muted">PNG, JPG, or WebP up to 2 MB.</span>
          <div class="photo-btn-row">
            <button type="button" class="btn small" id="profileChoosePhotoBtn">
              <i class="fa-solid fa-upload"></i> Upload photo
            </button>
            <button type="button" class="reset-filter-btn" id="profileRemovePhotoBtn">
              <i class="fa-solid fa-trash-can"></i> Remove
            </button>
          </div>
          <input type="file" id="profilePhotoFileInput" accept="image/*" hidden>
        </div>
      </div>

      <form method="post" action="${ctx}/patient" class="profile-form" id="patientProfileForm">
        <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="updateProfile">
        <label>Name<input name="name" id="profileNameInput" value="<c:out value='${profile.name}'/>" required></label>
        <label>Email (cannot be changed)<input value="<c:out value='${profile.email}'/>" disabled></label>
        <div class="profile-two-col">
          <label>Phone<input name="phone" id="profilePhoneInput" value="<c:out value='${profile.phone}'/>"></label>
          <label>Date of birth<input type="date" name="dob" id="profileDobInput" value="${profile.extra}"></label>
        </div>
        <label>New password (leave blank to keep current)<input type="password" name="newPassword" minlength="8" placeholder="Minimum 8 characters"></label>
        <div class="row"><button class="btn"><i class="fa-solid fa-floppy-disk"></i> Update profile</button></div>
      </form>
    </div>

    <aside class="card profile-summary-card">
      <div class="telemetry-eyebrow"><i class="fa-solid fa-heart-pulse"></i> Patient Care Card</div>
      <div class="care-card-header">
        <img id="careCardAvatarImg" class="care-card-avatar" alt="Patient avatar" hidden>
        <span id="careCardAvatarFallback" class="care-card-avatar-fallback"><i class="fa-solid fa-user"></i></span>
        <div>
          <h3 id="careCardName"><c:out value="${profile.name}"/></h3>
          <p class="profile-email-line"><c:out value="${profile.email}"/></p>
        </div>
      </div>
      <div class="profile-meta-list">
        <div><span>Phone</span><strong id="careCardPhone"><c:out value="${profile.phone}" default="Not set"/></strong></div>
        <div><span>Date of Birth</span><strong id="careCardDob"><c:out value="${profile.extra}" default="Not set"/></strong></div>
        <div><span>Patient Code</span><strong id="careCardPid" data-pid="${profile.id}">HC-PAT</strong></div>
      </div>
    </aside>
  </div>

  <script>
    (function() {
      const pidEl = document.getElementById('careCardPid');
      if (pidEl) {
        const digits = String(pidEl.getAttribute('data-pid') || '').replace(/\D/g, '');
        pidEl.textContent = 'HC-PAT-' + (digits ? digits.padStart(5, '0') : '00001');
      }

      const nameInput = document.getElementById('profileNameInput');
      const phoneInput = document.getElementById('profilePhoneInput');
      const dobInput = document.getElementById('profileDobInput');
      const cardName = document.getElementById('careCardName');
      const cardPhone = document.getElementById('careCardPhone');
      const cardDob = document.getElementById('careCardDob');

      nameInput?.addEventListener('input', () => {
        if (cardName) cardName.textContent = (nameInput.value || '').trim() || 'Patient';
      });
      phoneInput?.addEventListener('input', () => {
        if (cardPhone) cardPhone.textContent = (phoneInput.value || '').trim() || 'Not set';
      });
      dobInput?.addEventListener('input', () => {
        if (cardDob) cardDob.textContent = (dobInput.value || '').trim() || 'Not set';
      });
    })();
  </script>
</c:if>

<c:if test="${section eq 'messages'}">
  <div class="card-header-split messages-header">
    <div>
      <h1>Messages</h1>
      <p class="muted card-subcopy">Send messages and view conversation history with your care team.</p>
    </div>
    <span class="studio-badge"><i class="fa-solid fa-comments"></i> Direct Care</span>
  </div>
  <div class="patient-messages-shell" id="patientMessagesThread">
    <%@ include file="fragments/messages.jspf" %>
  </div>
</c:if>
</main>

<!-- Centered Warning / Action Confirmation Modal -->
<div class="patient-logout-backdrop" id="patientActionBackdrop" hidden role="dialog" aria-modal="true" aria-labelledby="patientActionTitle">
  <div class="patient-logout-card">
    <div class="patient-logout-badge">
      <i class="fa-solid fa-triangle-exclamation"></i>
    </div>
    <span class="patient-logout-tag">Please Confirm</span>
    <h3 id="patientActionTitle">Confirm action?</h3>
    <p class="patient-logout-copy" id="patientActionCopy">
      Are you sure you want to proceed with this change?
    </p>
    <div class="patient-logout-actions">
      <button type="button" class="patient-btn-cancel" id="patientActionCancelBtn">Keep</button>
      <button type="button" class="patient-btn-confirm" id="patientActionConfirmBtn">
        <i class="fa-solid fa-check"></i> <span id="patientActionCtaLabel">Confirm</span>
      </button>
    </div>
  </div>
</div>

<!-- Centered Modern Logout Confirmation Modal -->
<div class="patient-logout-backdrop" id="patientLogoutBackdrop" hidden role="dialog" aria-modal="true" aria-labelledby="patientLogoutTitle">
  <div class="patient-logout-card">
    <div class="patient-logout-badge">
      <i class="fa-solid fa-right-from-bracket"></i>
    </div>
    <span class="patient-logout-tag">Session Security</span>
    <h3 id="patientLogoutTitle">End patient session?</h3>
    <p class="patient-logout-copy">
      You are signed in as <strong><c:out value="${sessionScope.user.name}"/></strong>. Any unsaved form edits on this screen will not be saved.
    </p>
    <div class="patient-logout-actions">
      <button type="button" class="patient-btn-cancel" id="patientLogoutCancelBtn">Stay signed in</button>
      <a href="${ctx}/logout" class="patient-btn-confirm" id="patientLogoutConfirmLink">
        <i class="fa-solid fa-arrow-right-from-bracket"></i> Log out
      </a>
    </div>
  </div>
</div>

<script>
  (function() {
    const PHOTO_STORAGE_KEY = 'hc_patient_photo_v1';
    const SIDEBAR_STORAGE_KEY = 'hc_patient_sidebar_collapsed_v1';
    const READ_NOTIFS_KEY = 'hc_patient_read_notifs_v1';

    /* 1. 5-second auto-dismiss for status / flash messages */
    const mainEl = document.querySelector('.layout.patient-modern main');
    if (mainEl) {
      const candidates = Array.from(mainEl.children).filter(el => {
        if (!el || el.tagName === 'H1' || el.tagName === 'SCRIPT' || el.tagName === 'HEADER') return false;
        if (el.classList.contains('card') || el.classList.contains('patient-stats') ||
            el.classList.contains('upcoming-spotlight') || el.classList.contains('advice-feed') ||
            el.classList.contains('profile-studio') || el.classList.contains('patient-messages-shell') ||
            el.classList.contains('advice-top-bar') || el.classList.contains('messages-header') ||
            el.classList.contains('profile-top-bar')) {
          return false;
        }
        const cls = (el.className || '').toLowerCase();
        const role = (el.getAttribute('role') || '').toLowerCase();
        const isBannerClass = cls.includes('flash') || cls.includes('alert') || cls.includes('toast') || cls.includes('notice') || cls.includes('banner') || cls.includes('msg');
        const isCompactStatus = role === 'alert' || role === 'status' || (!cls && (el.textContent || '').trim().length > 0 && (el.textContent || '').trim().length <= 240);
        return isBannerClass || isCompactStatus;
      });

      candidates.forEach(banner => {
        setTimeout(() => {
          banner.style.transition = 'opacity 0.3s ease, transform 0.3s ease';
          banner.style.opacity = '0';
          banner.style.transform = 'translateY(-6px)';
          setTimeout(() => {
            banner.style.display = 'none';
          }, 320);
        }, 5000);
      });
    }

    /* 2. Expand / Retract left side panel */
    const layoutEl = document.getElementById('patientPortalLayout');
    const topToggleBtn = document.getElementById('sidebarToggleBtn');
    const innerToggleBtn = document.getElementById('sidebarInnerToggleBtn');
    const toggleLabel = document.getElementById('sidebarToggleLabel');

    function setSidebarCollapsed(collapsed) {
      if (!layoutEl) return;
      layoutEl.classList.toggle('is-sidebar-collapsed', Boolean(collapsed));
      if (toggleLabel) {
        toggleLabel.textContent = collapsed ? 'Expand' : 'Retract';
      }
      const innerIcon = innerToggleBtn?.querySelector('i');
      if (innerIcon) {
        innerIcon.className = collapsed ? 'fa-solid fa-angles-right' : 'fa-solid fa-angles-left';
      }
      try {
        localStorage.setItem(SIDEBAR_STORAGE_KEY, collapsed ? '1' : '0');
      } catch (_) {}
    }

    let initialCollapsed = false;
    try {
      initialCollapsed = localStorage.getItem(SIDEBAR_STORAGE_KEY) === '1';
    } catch (_) {}
    setSidebarCollapsed(initialCollapsed);

    function toggleSidebar() {
      const next = !(layoutEl && layoutEl.classList.contains('is-sidebar-collapsed'));
      setSidebarCollapsed(next);
    }

    topToggleBtn?.addEventListener('click', toggleSidebar);
    innerToggleBtn?.addEventListener('click', toggleSidebar);

    /* 3. Profile photo sync across topbar + profile studio */
    const profileChooseBtn = document.getElementById('profileChoosePhotoBtn');
    const profileRemoveBtn = document.getElementById('profileRemovePhotoBtn');
    const profilePhotoInput = document.getElementById('profilePhotoFileInput');

    const avatarTargets = [
      { img: document.getElementById('topbarAvatarImg'), fallback: document.getElementById('topbarAvatarFallback') },
      { img: document.getElementById('profilePhotoPreviewImg'), fallback: document.getElementById('profilePhotoPreviewFallback') },
      { img: document.getElementById('careCardAvatarImg'), fallback: document.getElementById('careCardAvatarFallback') }
    ];

    function applyPhotoDataUrl(dataUrl) {
      avatarTargets.forEach(t => {
        if (!t.img || !t.fallback) return;
        if (dataUrl) {
          t.img.src = dataUrl;
          t.img.hidden = false;
          t.img.removeAttribute('hidden');
          t.fallback.hidden = true;
          t.fallback.setAttribute('hidden', '');
        } else {
          t.img.removeAttribute('src');
          t.img.hidden = true;
          t.img.setAttribute('hidden', '');
          t.fallback.hidden = false;
          t.fallback.removeAttribute('hidden');
        }
      });
    }

    try {
      const savedPhoto = localStorage.getItem(PHOTO_STORAGE_KEY);
      if (savedPhoto) applyPhotoDataUrl(savedPhoto);
    } catch (_) {}

    function handlePhotoFile(file) {
      if (!file || !file.type || !file.type.startsWith('image/')) return;
      if (file.size > 2 * 1024 * 1024) return;
      const reader = new FileReader();
      reader.onload = function(evt) {
        const result = typeof evt.target?.result === 'string' ? evt.target.result : '';
        if (!result) return;
        applyPhotoDataUrl(result);
        try {
          localStorage.setItem(PHOTO_STORAGE_KEY, result);
        } catch (_) {}
      };
      reader.readAsDataURL(file);
    }

    profileChooseBtn?.addEventListener('click', () => profilePhotoInput?.click());
    profilePhotoInput?.addEventListener('change', () => {
      if (profilePhotoInput.files && profilePhotoInput.files[0]) {
        handlePhotoFile(profilePhotoInput.files[0]);
      }
    });

    profileRemoveBtn?.addEventListener('click', () => {
      applyPhotoDataUrl('');
      try {
        localStorage.removeItem(PHOTO_STORAGE_KEY);
      } catch (_) {}
    });

    /* 4. Notification bell & deep link to Messages */
    const notifBtn = document.getElementById('patientNotifBtn');
    const notifPopover = document.getElementById('patientNotifPopover');
    const notifBadge = document.getElementById('patientNotifBadge');
    const notifList = document.getElementById('patientNotifList');
    const markAllReadBtn = document.getElementById('notifMarkAllReadBtn');

    function buildNotifications() {
      const items = [];
      const recvMsgs = Array.from(document.querySelectorAll('.msg.recv, .message.received, [class*="recv"]'));

      if (recvMsgs.length > 0) {
        recvMsgs.slice(-4).reverse().forEach((el, idx) => {
          const rawText = (el.textContent || '').trim().replace(/\s+/g, ' ');
          const preview = rawText.length > 88 ? rawText.slice(0, 88) + '...' : rawText;
          items.push({
            id: 'msg-notif-' + idx + '-' + preview.slice(0, 18),
            title: 'New Doctor Message',
            body: preview || 'You have a message in your care thread.',
            meta: 'Messages',
            targetUrl: '${ctx}/patient?section=messages'
          });
        });
      } else {
        items.push({
          id: 'care-thread-check',
          title: 'Care Team Messages',
          body: 'Open your direct messages thread to view or reply to doctor notes.',
          meta: 'Messages',
          targetUrl: '${ctx}/patient?section=messages'
        });
      }
      return items;
    }

    let readIds = new Set();
    try {
      const parsed = JSON.parse(localStorage.getItem(READ_NOTIFS_KEY) || '[]');
      if (Array.isArray(parsed)) readIds = new Set(parsed);
    } catch (_) {}

    function saveReadIds() {
      try {
        localStorage.setItem(READ_NOTIFS_KEY, JSON.stringify(Array.from(readIds)));
      } catch (_) {}
    }

    function renderNotifications() {
      if (!notifList || !notifBadge) return;
      const items = buildNotifications();
      const unreadCount = items.filter(it => !readIds.has(it.id)).length;

      notifBadge.textContent = String(unreadCount);
      notifBadge.hidden = unreadCount === 0;

      notifList.innerHTML = '';
      items.forEach(it => {
        const isUnread = !readIds.has(it.id);
        const row = document.createElement('button');
        row.type = 'button';
        row.className = 'notif-item' + (isUnread ? ' is-unread' : '');
        row.innerHTML =
          '<div class="notif-item-top"><strong>' + it.title + '</strong><span>' + it.meta + '</span></div>' +
          '<p class="notif-item-body">' + it.body + '</p>';

        row.addEventListener('click', function() {
          readIds.add(it.id);
          saveReadIds();
          window.location.href = it.targetUrl;
        });
        notifList.appendChild(row);
      });
    }

    renderNotifications();

    notifBtn?.addEventListener('click', function(e) {
      e.stopPropagation();
      if (!notifPopover) return;
      const willOpen = notifPopover.hidden;
      notifPopover.hidden = !willOpen;
      notifBtn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    });

    markAllReadBtn?.addEventListener('click', function() {
      buildNotifications().forEach(it => readIds.add(it.id));
      saveReadIds();
      renderNotifications();
    });

    document.addEventListener('click', function(e) {
      if (notifPopover && !notifPopover.hidden && !e.target.closest('#patientNotifWrapper')) {
        notifPopover.hidden = true;
        notifBtn?.setAttribute('aria-expanded', 'false');
      }
    });

    /* 5. Centered Warning & Logout Modals */
    const actionBackdrop = document.getElementById('patientActionBackdrop');
    const actionTitleEl = document.getElementById('patientActionTitle');
    const actionCopyEl = document.getElementById('patientActionCopy');
    const actionCancelBtn = document.getElementById('patientActionCancelBtn');
    const actionConfirmBtn = document.getElementById('patientActionConfirmBtn');
    const actionCtaLabel = document.getElementById('patientActionCtaLabel');

    let pendingForm = null;
    let lastFocus = null;

    function openActionModal(form, opener) {
      pendingForm = form;
      lastFocus = opener || document.activeElement;
      if (actionTitleEl) {
        actionTitleEl.textContent = form.getAttribute('data-confirm-title') || 'Confirm action?';
      }
      if (actionCopyEl) {
        actionCopyEl.textContent = form.getAttribute('data-confirm-copy') || 'Are you sure you want to proceed?';
      }
      if (actionCtaLabel) {
        actionCtaLabel.textContent = form.getAttribute('data-confirm-cta') || 'Confirm';
      }
      if (!actionBackdrop) return;
      actionBackdrop.hidden = false;
      requestAnimationFrame(() => actionBackdrop.classList.add('is-open'));
      actionCancelBtn?.focus();
    }

    function closeActionModal() {
      if (!actionBackdrop) return;
      actionBackdrop.classList.remove('is-open');
      setTimeout(() => {
        if (!actionBackdrop.classList.contains('is-open')) {
          actionBackdrop.hidden = true;
        }
      }, 180);
      pendingForm = null;
      lastFocus?.focus();
      lastFocus = null;
    }

    document.querySelectorAll('form[data-confirm-title]').forEach(form => {
      form.addEventListener('submit', function(e) {
        if (form.getAttribute('data-confirmed') === 'true') {
          form.removeAttribute('data-confirmed');
          return;
        }
        e.preventDefault();
        openActionModal(form, document.activeElement);
      });
    });

    actionCancelBtn?.addEventListener('click', closeActionModal);
    actionConfirmBtn?.addEventListener('click', function() {
      if (!pendingForm) return;
      const target = pendingForm;
      target.setAttribute('data-confirmed', 'true');
      closeActionModal();
      if (typeof target.requestSubmit === 'function') {
        target.requestSubmit();
      } else {
        target.submit();
      }
    });
    actionBackdrop?.addEventListener('click', function(e) {
      if (e.target === actionBackdrop) closeActionModal();
    });

    const trigger = document.getElementById('patientLogoutTrigger');
    const backdrop = document.getElementById('patientLogoutBackdrop');
    const cancelBtn = document.getElementById('patientLogoutCancelBtn');
    const confirmLink = document.getElementById('patientLogoutConfirmLink');

    if (trigger && backdrop && cancelBtn && confirmLink) {
      function openModal(event) {
        if (event) event.preventDefault();
        backdrop.hidden = false;
        requestAnimationFrame(() => backdrop.classList.add('is-open'));
        cancelBtn.focus();
      }

      function closeModal() {
        backdrop.classList.remove('is-open');
        setTimeout(() => {
          if (!backdrop.classList.contains('is-open')) {
            backdrop.hidden = true;
          }
        }, 180);
        trigger.focus();
      }

      trigger.addEventListener('click', openModal);
      cancelBtn.addEventListener('click', closeModal);

      backdrop.addEventListener('click', function(event) {
        if (event.target === backdrop) closeModal();
      });
    }

    document.addEventListener('keydown', function(event) {
      if (event.key === 'Escape') {
        if (notifPopover && !notifPopover.hidden) {
          notifPopover.hidden = true;
          notifBtn?.setAttribute('aria-expanded', 'false');
        }
        if (actionBackdrop && !actionBackdrop.hidden) closeActionModal();
        if (backdrop && !backdrop.hidden) {
          backdrop.classList.remove('is-open');
          setTimeout(() => {
            if (!backdrop.classList.contains('is-open')) backdrop.hidden = true;
          }, 180);
          trigger?.focus();
        }
      }
    });
    (function() {
      const sharedKey = 'hc_platform_activity_log_v1';
      function logPatientActivity(category, summary) {
        try {
          const cur = JSON.parse(localStorage.getItem(sharedKey) || '[]');
          const list = Array.isArray(cur) ? cur : [];
          const d = new Date();
          const stamp = d.toLocaleDateString([], { month: 'short', day: '2-digit' }) + ' ' +
            d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
          const latest = list[0];
          if (latest && latest.portal === 'Patient' && latest.category === category && latest.summary === summary) return;
          list.unshift({
            id: String(Date.now()) + '-' + Math.random().toString(36).slice(2, 6),
            portal: 'Patient',
            category: category,
            summary: summary,
            actor: '<c:out value="${sessionScope.user.name}"/>',
            time: stamp
          });
          localStorage.setItem(sharedKey, JSON.stringify(list.slice(0, 120)));
        } catch (_) {}
      }

      const sec = '${section}' || '${param.section}';
      if (sec) logPatientActivity('Navigation', 'Viewed Patient section: ' + sec);

      document.querySelectorAll('form[action$="/patient"]').forEach(f => {
        f.addEventListener('submit', () => {
          const act = f.querySelector('input[name="action"]')?.value || 'action';
          const map = {
            bookAppointment: 'Booked a doctor consultation',
            cancelAppointment: 'Cancelled a booked appointment',
            addRecord: 'Added a personal health record',
            updateRecord: 'Updated a personal health record',
            deleteRecord: 'Deleted a personal health record',
            updateProfile: 'Updated patient profile details'
          };
          const cat = act.includes('Appointment') ? 'Appointments' : act.includes('Record') ? 'Records' : 'Profile';
          logPatientActivity(cat, map[act] || ('Patient action: ' + act));
        });
      });

      document.getElementById('dropdownUploadPhotoBtn')?.addEventListener('click', () =>
        logPatientActivity('Profile', 'Opened patient profile photo uploader'));
      document.getElementById('dropdownRemovePhotoBtn')?.addEventListener('click', () =>
        logPatientActivity('Profile', 'Removed patient profile photo'));
    })();
  })();
</script>
</div></body></html>