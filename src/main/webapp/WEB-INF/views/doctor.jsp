<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="fragments/head.jspf" %>
<link rel="stylesheet" href="${ctx}/css/doctor-modern.css">
<c:set var="formAction" value="${ctx}/doctor"/>
<div class="layout doctor-modern" id="doctorPortalLayout">
<aside class="sidebar" id="doctorSidebar">

    <div class="sidebar-brand-row">
        <h2>
            <i class="fa-solid fa-heart-pulse"></i>
            <span class="sidebar-label"><c:out value="${applicationScope.siteName}"/></span>
        </h2>
        <button type="button" class="sidebar-collapse-mini" id="docSidebarInnerToggleBtn" title="Toggle sidebar width" aria-label="Toggle sidebar width">
            <i class="fa-solid fa-angles-left"></i>
        </button>
    </div>

    <a class="${section eq 'schedule' ? 'active' : ''}"
       href="${ctx}/doctor?section=schedule" title="Schedule Management">
        <i class="fa-solid fa-calendar-days"></i>
        <span class="sidebar-label">Schedule Management</span>
    </a>

    <a class="${section eq 'consultations' ? 'active' : ''}"
       href="${ctx}/doctor?section=consultations" title="Consultations">
        <i class="fa-solid fa-user-doctor"></i>
        <span class="sidebar-label">Consultations</span>
    </a>

    <a class="${section eq 'records' ? 'active' : ''}"
       href="${ctx}/doctor?section=records" title="Patient Records">
        <i class="fa-solid fa-file-medical"></i>
        <span class="sidebar-label">Patient Records</span>
    </a>

    <a class="${section eq 'messages' ? 'active' : ''}"
       href="${ctx}/doctor?section=messages" title="Communication">
        <i class="fa-solid fa-comments"></i>
        <span class="sidebar-label">Communication</span>
    </a>

    <a href="${ctx}/logout" id="doctorLogoutTrigger" class="sidebar-logout-link" title="Logout">
        <i class="fa-solid fa-right-from-bracket"></i>
        <span class="sidebar-label">Logout</span>
    </a>

</aside>
<main>
<header class="doctor-topbar" aria-label="Doctor workspace header">
  <div class="doctor-topbar-left">
    <button type="button" class="topbar-toggle-btn" id="docSidebarToggleBtn" aria-label="Expand or retract side panel" title="Expand or retract side panel">
      <i class="fa-solid fa-bars-staggered"></i>
      <span id="docSidebarToggleLabel">Retract</span>
    </button>
  </div>

  <div class="doctor-topbar-right">
    <!-- Notification Bell & Popover -->
    <div class="notif-wrapper" id="doctorNotifWrapper">
      <button type="button" class="notif-bell-btn" id="doctorNotifBtn" aria-expanded="false" aria-controls="doctorNotifPopover" aria-label="Notifications">
        <i class="fa-regular fa-bell"></i>
        <span class="notif-badge" id="doctorNotifBadge">0</span>
      </button>

      <div class="notif-popover" id="doctorNotifPopover" hidden role="region" aria-label="Recent notifications">
        <div class="notif-popover-head">
          <strong>Notifications</strong>
          <button type="button" class="notif-mark-read-btn" id="docNotifMarkAllReadBtn">Mark all read</button>
        </div>
        <div class="notif-list" id="doctorNotifList"></div>
      </div>
    </div>

    <!-- Doctor Profile Pill with Dropdown Menu -->
    <div class="profile-menu-wrapper" id="doctorProfileMenuWrapper">
      <button type="button" class="doctor-topbar-pill" id="doctorTopbarProfile" aria-expanded="false" aria-controls="doctorProfileDropdown" title="Doctor profile options">
        <span class="doctor-avatar-badge">
          <img id="docTopbarAvatarImg" class="doctor-avatar-img" alt="Doctor photo" hidden>
          <span id="docTopbarAvatarFallback"><i class="fa-solid fa-user-doctor"></i></span>
        </span>
        <span class="doctor-topbar-info">
          <span class="doctor-topbar-name"><c:out value="${sessionScope.user.name}"/></span>
          <span class="doctor-topbar-spec"><c:out value="${sessionScope.user.extra}"/></span>
        </span>
        <i class="fa-solid fa-chevron-down profile-chevron"></i>
      </button>

      <input type="file" id="docTopbarPhotoInput" accept="image/*" hidden>

      <div class="profile-dropdown" id="doctorProfileDropdown" hidden role="menu" aria-label="Doctor profile actions">
        <button type="button" class="profile-dropdown-item" id="docDropdownUploadPhotoBtn" role="menuitem">
          <i class="fa-solid fa-camera"></i>
          <span>Add / Change Profile Pic</span>
        </button>
        <button type="button" class="profile-dropdown-item" id="docDropdownRemovePhotoBtn" role="menuitem">
          <i class="fa-solid fa-trash-can"></i>
          <span>Remove Profile Pic</span>
        </button>
        <div class="profile-dropdown-divider"></div>
        <a class="profile-dropdown-item" href="${ctx}/doctor?section=schedule" role="menuitem">
          <i class="fa-solid fa-calendar-days"></i>
          <span>Schedule Management</span>
        </a>
        <a class="profile-dropdown-item" href="${ctx}/doctor?section=messages" role="menuitem">
          <i class="fa-solid fa-comments"></i>
          <span>Communication</span>
        </a>
      </div>
    </div>
  </div>
</header>

<%@ include file="fragments/flash.jspf" %>

<c:if test="${section eq 'schedule'}">
  <h1>Schedule Management</h1>

  <div class="doctor-stats">
    <div class="stat">
      <b id="docActiveDaysCount">0</b>
      <span>Active days</span>
    </div>
    <div class="stat">
      <b id="docShiftBlocksCount">0</b>
      <span>Shift blocks</span>
    </div>
    <div class="stat">
      <b id="docWeeklyHoursTotal">0h</b>
      <span>Weekly hours</span>
    </div>
    <div class="stat">
      <b id="docEstimatedSlots">0</b>
      <span>Est. 30m slots / wk</span>
    </div>
  </div>

  <div class="schedule-studio">
    <div class="card schedule-form-card">
      <div class="card-header-split">
        <div>
          <h3><i class="fa-solid fa-clock"></i> Add working period</h3>
          <p class="muted card-subcopy">Define recurring weekly windows when patients can book consultations.</p>
        </div>
        <span class="studio-badge"><i class="fa-solid fa-calendar-plus"></i> Shift Rules</span>
      </div>

      <div class="shift-presets-bar" aria-label="Quick shift presets">
        <span class="presets-label"><i class="fa-solid fa-wand-magic-sparkles"></i> Quick presets:</span>
        <button type="button" class="shift-preset-btn" data-start="09:00" data-end="13:00">Morning (09:00 - 13:00)</button>
        <button type="button" class="shift-preset-btn" data-start="14:00" data-end="18:00">Afternoon (14:00 - 18:00)</button>
        <button type="button" class="shift-preset-btn" data-start="09:00" data-end="17:00">Full Day (09:00 - 17:00)</button>
      </div>

      <form method="post" action="${ctx}/doctor" class="grid" id="addWorkingPeriodForm">
        <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="addSlot">
        <label>Day
          <select name="day" id="shiftDaySelect">
            <option value="MONDAY">Monday</option><option value="TUESDAY">Tuesday</option><option value="WEDNESDAY">Wednesday</option>
            <option value="THURSDAY">Thursday</option><option value="FRIDAY">Friday</option><option value="SATURDAY">Saturday</option><option value="SUNDAY">Sunday</option>
          </select>
        </label>
        <label>From<input type="time" name="start" id="shiftStartInput" required></label>
        <label>To<input type="time" name="end" id="shiftEndInput" required></label>
        <button class="btn"><i class="fa-solid fa-plus"></i> Add</button>
      </form>
    </div>

    <aside class="card schedule-telemetry-card">
      <div class="telemetry-eyebrow"><i class="fa-solid fa-wave-square"></i> Weekly Coverage Telemetry</div>
      <div class="doc-telemetry-identity">
        <img id="docTelemetryAvatarImg" class="doc-telemetry-avatar" alt="Doctor avatar" hidden>
        <span id="docTelemetryAvatarFallback" class="doc-telemetry-avatar-fallback"><i class="fa-solid fa-user-doctor"></i></span>
        <div>
          <h3><c:out value="${sessionScope.user.name}"/></h3>
          <p class="telemetry-sub"><c:out value="${sessionScope.user.extra}"/></p>
        </div>
      </div>

      <div class="doc-photo-quick-bar">
        <button type="button" class="doc-photo-btn" id="docChoosePhotoBtn">
          <i class="fa-solid fa-camera"></i> Photo
        </button>
        <button type="button" class="doc-photo-btn subtle" id="docRemovePhotoBtn">
          <i class="fa-solid fa-trash-can"></i> Clear
        </button>
        <input type="file" id="docPhotoFileInput" accept="image/*" hidden>
      </div>

      <div class="week-strip" id="doctorWeekStrip" aria-label="Weekly active days">
        <span class="week-day-chip" data-day="MONDAY">Mon</span>
        <span class="week-day-chip" data-day="TUESDAY">Tue</span>
        <span class="week-day-chip" data-day="WEDNESDAY">Wed</span>
        <span class="week-day-chip" data-day="THURSDAY">Thu</span>
        <span class="week-day-chip" data-day="FRIDAY">Fri</span>
        <span class="week-day-chip" data-day="SATURDAY">Sat</span>
        <span class="week-day-chip" data-day="SUNDAY">Sun</span>
      </div>

      <div class="telemetry-progress-block">
        <div class="telemetry-progress-meta">
          <span>Weekly Coverage Ratio</span>
          <span id="docCoveragePctText">0%</span>
        </div>
        <div class="telemetry-meter">
          <div class="telemetry-meter-fill" id="docCoverageMeter"></div>
        </div>
      </div>

      <p class="telemetry-footnote" id="docScheduleSummary">
        Add working periods on the left to publish bookable availability for patients.
      </p>
    </aside>
  </div>

  <div class="card timeline-visualizer-card">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-timeline"></i> Weekly Shift Matrix (06:00 - 22:00)</h3>
        <p class="muted card-subcopy">Visual map of your active shift windows across the week.</p>
      </div>
      <div class="matrix-scale-header" aria-hidden="true">
        <span>06:00</span>
        <span>10:00</span>
        <span>14:00</span>
        <span>18:00</span>
        <span>22:00</span>
      </div>
    </div>

    <div class="shift-matrix-list" id="doctorShiftMatrix">
      <div class="shift-matrix-row" data-matrix-day="MONDAY">
        <span class="shift-matrix-day">MON</span>
        <div class="shift-matrix-track" data-track-day="MONDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="MONDAY">0h</span>
      </div>
      <div class="shift-matrix-row" data-matrix-day="TUESDAY">
        <span class="shift-matrix-day">TUE</span>
        <div class="shift-matrix-track" data-track-day="TUESDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="TUESDAY">0h</span>
      </div>
      <div class="shift-matrix-row" data-matrix-day="WEDNESDAY">
        <span class="shift-matrix-day">WED</span>
        <div class="shift-matrix-track" data-track-day="WEDNESDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="WEDNESDAY">0h</span>
      </div>
      <div class="shift-matrix-row" data-matrix-day="THURSDAY">
        <span class="shift-matrix-day">THU</span>
        <div class="shift-matrix-track" data-track-day="THURSDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="THURSDAY">0h</span>
      </div>
      <div class="shift-matrix-row" data-matrix-day="FRIDAY">
        <span class="shift-matrix-day">FRI</span>
        <div class="shift-matrix-track" data-track-day="FRIDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="FRIDAY">0h</span>
      </div>
      <div class="shift-matrix-row" data-matrix-day="SATURDAY">
        <span class="shift-matrix-day">SAT</span>
        <div class="shift-matrix-track" data-track-day="SATURDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="SATURDAY">0h</span>
      </div>
      <div class="shift-matrix-row" data-matrix-day="SUNDAY">
        <span class="shift-matrix-day">SUN</span>
        <div class="shift-matrix-track" data-track-day="SUNDAY"></div>
        <span class="shift-matrix-hours" data-hours-day="SUNDAY">0h</span>
      </div>
    </div>
  </div>

  <div class="card availability-card">
    <div class="consultations-toolbar availability-toolbar">
      <div class="consultations-toolbar-left">
        <h3><i class="fa-solid fa-calendar-check"></i> My availability</h3>
        <span class="count-pill" id="slotsVisibleCount">Showing all shifts</span>
      </div>
      <div class="consultations-filters">
        <div class="search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="slotSearchInput" placeholder="Search day or time (08:00)..." aria-label="Search availability shifts">
        </div>
        <select id="slotDayFilter" aria-label="Filter shifts by day">
          <option value="ALL">All Days</option>
          <option value="MONDAY">MONDAY</option>
          <option value="TUESDAY">TUESDAY</option>
          <option value="WEDNESDAY">WEDNESDAY</option>
          <option value="THURSDAY">THURSDAY</option>
          <option value="FRIDAY">FRIDAY</option>
          <option value="SATURDAY">SATURDAY</option>
          <option value="SUNDAY">SUNDAY</option>
        </select>
        <button type="button" class="reset-filter-btn" id="slotFilterReset">
          <i class="fa-solid fa-rotate-left"></i> Reset
        </button>
      </div>
    </div>

    <table class="availability-table" id="doctorAvailabilityTable">
      <thead>
        <tr><th>Day</th><th>From</th><th>To</th><th>Duration</th><th>Shift Window (06:00 - 22:00)</th><th>Action</th></tr>
      </thead>
      <tbody>
        <c:forEach var="s" items="${slots}">
          <tr class="slot-row" data-day="${s.day}" data-start="${s.startTime}" data-end="${s.endTime}">
            <td><span class="day-pill">${s.day}</span></td>
            <td class="time-cell">${s.startTime}</td>
            <td class="time-cell">${s.endTime}</td>
            <td class="duration-cell">
              <div class="duration-stack">
                <span class="duration-pill">--</span>
                <span class="shift-kind-tag">Shift</span>
              </div>
            </td>
            <td class="window-cell">
              <div class="window-visual-box">
                <div class="mini-window-track">
                  <span class="mini-window-fill"></span>
                </div>
                <span class="window-range-caption">${s.startTime} &rarr; ${s.endTime}</span>
              </div>
            </td>
            <td>
              <form method="post" action="${ctx}/doctor">
                <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="deleteSlot"><input type="hidden" name="id" value="${s.id}">
                <button class="btn danger small"><i class="fa-solid fa-trash-can"></i> Remove</button>
              </form>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty slots}"><tr><td colspan="6" class="muted empty-table-cell">No working hours set - patients cannot book you until you add some.</td></tr></c:if>
        <tr id="slotsFilterEmptyRow" hidden>
          <td colspan="6" class="muted empty-table-cell">No matching shifts found for the current filter.</td>
        </tr>
      </tbody>
    </table>
  </div>

  <script>
    (function() {
      const presetBtns = Array.from(document.querySelectorAll('.shift-preset-btn'));
      const startInput = document.getElementById('shiftStartInput');
      const endInput = document.getElementById('shiftEndInput');

      presetBtns.forEach(btn => {
        btn.addEventListener('click', function() {
          const s = btn.getAttribute('data-start') || '';
          const e = btn.getAttribute('data-end') || '';
          if (startInput && s) startInput.value = s;
          if (endInput && e) endInput.value = e;
          presetBtns.forEach(b => b.classList.remove('is-selected'));
          btn.classList.add('is-selected');
        });
      });

      const rows = Array.from(document.querySelectorAll('#doctorAvailabilityTable tbody tr.slot-row'));
      const daysEl = document.getElementById('docActiveDaysCount');
      const blocksEl = document.getElementById('docShiftBlocksCount');
      const hoursEl = document.getElementById('docWeeklyHoursTotal');
      const slotsEstEl = document.getElementById('docEstimatedSlots');
      const coveragePctEl = document.getElementById('docCoveragePctText');
      const coverageMeterEl = document.getElementById('docCoverageMeter');
      const summaryEl = document.getElementById('docScheduleSummary');
      const weekChips = Array.from(document.querySelectorAll('#doctorWeekStrip .week-day-chip'));

      if (!rows.length) return;

      function parseMinutes(timeStr) {
        if (!timeStr) return null;
        const parts = timeStr.trim().split(':');
        if (parts.length < 2) return null;
        const h = parseInt(parts[0], 10);
        const m = parseInt(parts[1], 10);
        if (!Number.isFinite(h) || !Number.isFinite(m)) return null;
        return h * 60 + m;
      }

      const uniqueDays = new Set();
      const dayMinutesMap = {};
      let totalMinutes = 0;

      const axisStart = 6 * 60;
      const axisEnd = 22 * 60;
      const axisSpan = axisEnd - axisStart;

      rows.forEach(row => {
        const day = (row.getAttribute('data-day') || '').trim().toUpperCase();
        const startStr = (row.getAttribute('data-start') || '').trim();
        const endStr = (row.getAttribute('data-end') || '').trim();
        if (day) uniqueDays.add(day);

        const startMin = parseMinutes(startStr);
        const endMin = parseMinutes(endStr);
        const pill = row.querySelector('.duration-pill');
        const kindTag = row.querySelector('.shift-kind-tag');
        const miniFill = row.querySelector('.mini-window-fill');

        if (startMin !== null && endMin !== null && endMin > startMin) {
          const diff = endMin - startMin;
          totalMinutes += diff;
          if (day) {
            dayMinutesMap[day] = (dayMinutesMap[day] || 0) + diff;
          }
          if (pill) {
            const hrs = Math.floor(diff / 60);
            const mins = diff % 60;
            pill.textContent = mins === 0 ? hrs + 'h' : hrs + 'h ' + mins + 'm';
          }
          if (kindTag) {
            if (diff >= 480) {
              kindTag.textContent = 'Full Day';
              kindTag.className = 'shift-kind-tag kind-full';
            } else if (startMin < 720 && endMin <= 840) {
              kindTag.textContent = 'Morning';
              kindTag.className = 'shift-kind-tag kind-morning';
            } else if (startMin >= 720) {
              kindTag.textContent = 'Afternoon';
              kindTag.className = 'shift-kind-tag kind-afternoon';
            } else {
              kindTag.textContent = 'Split / Flex';
              kindTag.className = 'shift-kind-tag kind-flex';
            }
          }

          const clampedStart = Math.max(axisStart, Math.min(axisEnd, startMin));
          const clampedEnd = Math.max(axisStart, Math.min(axisEnd, endMin));
          if (clampedEnd > clampedStart) {
            const leftPct = ((clampedStart - axisStart) / axisSpan) * 100;
            const widthPct = Math.max(4, ((clampedEnd - clampedStart) / axisSpan) * 100);

            if (miniFill) {
              miniFill.style.left = leftPct + '%';
              miniFill.style.width = widthPct + '%';
            }

            if (day) {
              const track = document.querySelector('.shift-matrix-track[data-track-day="' + day + '"]');
              if (track) {
                const seg = document.createElement('span');
                seg.className = 'shift-block-bar';
                seg.style.left = leftPct + '%';
                seg.style.width = widthPct + '%';
                seg.title = day + ': ' + startStr + ' - ' + endStr;
                if (widthPct >= 22 && startStr && endStr) {
                  seg.textContent = startStr + ' - ' + endStr;
                }
                track.appendChild(seg);
              }
            }
          }
        } else if (pill) {
          pill.textContent = '--';
        }
      });

      Object.keys(dayMinutesMap).forEach(dayKey => {
        const hrsBadge = document.querySelector('.shift-matrix-hours[data-hours-day="' + dayKey + '"]');
        const matrixRow = document.querySelector('.shift-matrix-row[data-matrix-day="' + dayKey + '"]');
        const dHrs = dayMinutesMap[dayKey] / 60;
        if (hrsBadge) {
          hrsBadge.textContent = (Number.isInteger(dHrs) ? dHrs.toFixed(0) : dHrs.toFixed(1)) + 'h';
        }
        if (matrixRow && dayMinutesMap[dayKey] > 0) {
          matrixRow.classList.add('has-shifts');
        }
      });

      weekChips.forEach(chip => {
        const chipDay = (chip.getAttribute('data-day') || '').trim().toUpperCase();
        if (uniqueDays.has(chipDay)) {
          chip.classList.add('is-active');
        }
      });

      const hrsFloat = totalMinutes / 60;
      const formattedHours = Number.isInteger(hrsFloat) ? hrsFloat.toFixed(0) : hrsFloat.toFixed(1);
      const estSlots = Math.floor(totalMinutes / 30);
      const coveragePct = Math.min(100, Math.round((totalMinutes / (7 * 8 * 60)) * 100));

      if (daysEl) daysEl.textContent = String(uniqueDays.size);
      if (blocksEl) blocksEl.textContent = String(rows.length);
      if (hoursEl) hoursEl.textContent = formattedHours + 'h';
      if (slotsEstEl) slotsEstEl.textContent = String(estSlots);
      if (coveragePctEl) coveragePctEl.textContent = coveragePct + '%';
      if (coverageMeterEl) coverageMeterEl.style.width = coveragePct + '%';
      if (summaryEl) {
        summaryEl.textContent =
          'Active across ' + uniqueDays.size + (uniqueDays.size === 1 ? ' day' : ' days') +
          ' (' + formattedHours + ' total hours, ~' + estSlots + ' 30-min consultation slots per week).';
      }

      const searchInput = document.getElementById('slotSearchInput');
      const daySelect = document.getElementById('slotDayFilter');
      const resetBtn = document.getElementById('slotFilterReset');
      const countPill = document.getElementById('slotsVisibleCount');
      const emptyRow = document.getElementById('slotsFilterEmptyRow');

      function applySlotFilters() {
        const query = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
        const dayFilter = daySelect ? daySelect.value : 'ALL';
        let visible = 0;

        rows.forEach(row => {
          const rDay = (row.getAttribute('data-day') || '').trim().toUpperCase();
          const rStart = (row.getAttribute('data-start') || '').toLowerCase();
          const rEnd = (row.getAttribute('data-end') || '').toLowerCase();

          const matchesQuery = !query ||
            rDay.toLowerCase().includes(query) ||
            rStart.includes(query) ||
            rEnd.includes(query);
          const matchesDay = dayFilter === 'ALL' || rDay === dayFilter;

          const show = matchesQuery && matchesDay;
          row.hidden = !show;
          if (show) visible++;
        });

        if (emptyRow) emptyRow.hidden = visible > 0;
        if (countPill) {
          countPill.textContent = visible === rows.length
            ? 'Showing all ' + rows.length + (rows.length === 1 ? ' shift' : ' shifts')
            : 'Showing ' + visible + ' of ' + rows.length + ' shifts';
        }
      }

      if (searchInput) searchInput.addEventListener('input', applySlotFilters);
      if (daySelect) daySelect.addEventListener('change', applySlotFilters);
      if (resetBtn) {
        resetBtn.addEventListener('click', function() {
          if (searchInput) searchInput.value = '';
          if (daySelect) daySelect.value = 'ALL';
          applySlotFilters();
        });
      }

      applySlotFilters();
    })();
  </script>
</c:if>

<c:if test="${section eq 'consultations'}">
  <h1>Consultations</h1>

  <div class="consult-summary-strip" id="consultSummaryStrip">
    <div class="consult-mini-stat">
      <strong id="consultTotalStat">0</strong>
      <span>Total</span>
    </div>
    <div class="consult-mini-stat booked">
      <strong id="consultBookedStat">0</strong>
      <span>Booked</span>
    </div>
    <div class="consult-mini-stat completed">
      <strong id="consultCompletedStat">0</strong>
      <span>Completed</span>
    </div>
    <div class="consult-mini-stat cancelled">
      <strong id="consultCancelledStat">0</strong>
      <span>Cancelled</span>
    </div>
  </div>

  <div class="card consultations-toolbar-card">
    <div class="consultations-toolbar">
      <div class="consultations-toolbar-left">
        <h3><i class="fa-solid fa-clipboard-user"></i> Consultation Queue</h3>
        <span class="count-pill" id="consultVisibleCount">Showing all consultations</span>
      </div>
      <div class="consultations-filters">
        <div class="search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="consultSearchInput" placeholder="Search patient, reason, or date..." aria-label="Search consultations">
        </div>
        <select id="consultStatusFilter" aria-label="Filter consultations by status">
          <option value="ALL">All Statuses</option>
          <option value="BOOKED">BOOKED</option>
          <option value="COMPLETED">COMPLETED</option>
          <option value="CANCELLED">CANCELLED</option>
        </select>
        <button type="button" class="reset-filter-btn" id="consultFilterReset">
          <i class="fa-solid fa-rotate-left"></i> Reset
        </button>
      </div>
    </div>
  </div>

  <div id="consultationsList">
    <c:forEach var="a" items="${appointments}">
      <c:set var="cons" value="${consultationMap[a.id]}"/>
      <div class="card consultation-card status-accent-<c:out value='${a.statusName}'/>"
           data-patient="<c:out value='${a.patientName}'/>"
           data-reason="<c:out value='${a.reason}'/>"
           data-date="<c:out value='${a.date}'/>"
           data-time="<c:out value='${a.time}'/>"
           data-status="<c:out value='${a.statusName}'/>">
        <div class="row between consultation-header">
          <div class="consultation-patient">
            <span class="patient-avatar"><i class="fa-solid fa-user"></i></span>
            <b><c:out value="${a.patientName}"/></b>
          </div>
          <span class="consultation-meta">
            <span class="appt-when"><i class="fa-regular fa-clock"></i> ${a.date} &middot; ${a.time}</span>
            <span class="badge badge-${a.statusName}">${a.statusName}</span>
          </span>
        </div>
        <p class="muted consultation-reason"><strong>Reason:</strong> <c:out value="${a.reason}" default="-"/></p>
        <c:if test="${a.statusName ne 'CANCELLED'}">
          <details class="advice-drawer" ${a.statusName eq 'BOOKED' ? 'open' : ''}>
            <summary><i class="fa-solid fa-notes-medical"></i> ${empty cons ? 'Provide advice' : 'View / edit advice'}</summary>
            <form method="post" action="${ctx}/doctor" class="advice-form">
              <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="saveConsultation"><input type="hidden" name="appointmentId" value="${a.id}">
              <label>Medical advice<textarea name="advice" rows="3" required><c:out value="${cons.advice}"/></textarea></label>
              <label>Prescription (optional)<textarea name="prescription" rows="2"><c:out value="${cons.prescription}"/></textarea></label>
              <div class="row advice-actions"><button class="btn"><i class="fa-solid fa-check"></i> Save &amp; complete</button></div>
            </form>
          </details>
        </c:if>
      </div>
    </c:forEach>
    <div class="card muted empty-table-cell" id="consultFilterEmptyCard" hidden>No consultations match the current filter.</div>
  </div>
  <c:if test="${empty appointments}"><div class="card muted empty-table-cell">No consultations scheduled yet.</div></c:if>

  <script>
    (function() {
      const searchInput = document.getElementById('consultSearchInput');
      const statusSelect = document.getElementById('consultStatusFilter');
      const resetBtn = document.getElementById('consultFilterReset');
      const countPill = document.getElementById('consultVisibleCount');
      const emptyCard = document.getElementById('consultFilterEmptyCard');
      const cards = Array.from(document.querySelectorAll('#consultationsList .consultation-card'));

      const totalStat = document.getElementById('consultTotalStat');
      const bookedStat = document.getElementById('consultBookedStat');
      const completedStat = document.getElementById('consultCompletedStat');
      const cancelledStat = document.getElementById('consultCancelledStat');

      if (!cards.length) return;

      let bookedCount = 0;
      let completedCount = 0;
      let cancelledCount = 0;

      cards.forEach(card => {
        const st = (card.getAttribute('data-status') || '').trim().toUpperCase();
        if (st === 'BOOKED') bookedCount++;
        else if (st === 'COMPLETED') completedCount++;
        else if (st === 'CANCELLED') cancelledCount++;
      });

      if (totalStat) totalStat.textContent = String(cards.length);
      if (bookedStat) bookedStat.textContent = String(bookedCount);
      if (completedStat) completedStat.textContent = String(completedCount);
      if (cancelledStat) cancelledStat.textContent = String(cancelledCount);

      function applyConsultFilters() {
        const query = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
        const status = statusSelect ? statusSelect.value : 'ALL';
        let visible = 0;

        cards.forEach(card => {
          const patient = (card.getAttribute('data-patient') || '').toLowerCase();
          const reason = (card.getAttribute('data-reason') || '').toLowerCase();
          const date = (card.getAttribute('data-date') || '').toLowerCase();
          const time = (card.getAttribute('data-time') || '').toLowerCase();
          const rowStatus = (card.getAttribute('data-status') || '').trim();

          const matchesQuery = !query ||
            patient.includes(query) ||
            reason.includes(query) ||
            date.includes(query) ||
            time.includes(query);
          const matchesStatus = status === 'ALL' || rowStatus === status;

          const show = matchesQuery && matchesStatus;
          card.hidden = !show;
          if (show) visible++;
        });

        if (emptyCard) emptyCard.hidden = visible > 0;
        if (countPill) {
          countPill.textContent = visible === cards.length
            ? 'Showing all ' + cards.length + (cards.length === 1 ? ' consultation' : ' consultations')
            : 'Showing ' + visible + ' of ' + cards.length + ' consultations';
        }
      }

      if (searchInput) searchInput.addEventListener('input', applyConsultFilters);
      if (statusSelect) statusSelect.addEventListener('change', applyConsultFilters);
      if (resetBtn) {
        resetBtn.addEventListener('click', function() {
          if (searchInput) searchInput.value = '';
          if (statusSelect) statusSelect.value = 'ALL';
          applyConsultFilters();
        });
      }

      applyConsultFilters();
    })();
  </script>
</c:if>

<c:if test="${section eq 'records'}">
  <h1>Patient Records</h1>
  <div class="card records-picker-card">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-id-card-clip"></i> Select patient chart</h3>
        <p class="muted card-subcopy">Load a patient's profile, clinical health records, and past consultation notes.</p>
      </div>
      <span class="studio-badge"><i class="fa-solid fa-folder-tree"></i> Chart Explorer</span>
    </div>
    <form method="get" action="${ctx}/doctor" class="row records-picker-form">
      <input type="hidden" name="section" value="records">
      <select name="patientId" class="records-patient-select" id="doctorPatientPickerSelect" required>
        <option value="">-- select patient --</option>
        <c:forEach var="p" items="${patients}">
          <option value="${p.id}" data-pid="${p.id}" ${param.patientId eq p.id ? 'selected' : ''}><c:out value="${p.name}"/></option>
        </c:forEach>
      </select>
      <button class="btn"><i class="fa-solid fa-folder-open"></i> Open records</button>
    </form>
  </div>

  <script>
    (function() {
      function formatPatientCode(rawId) {
        const cleaned = String(rawId || '').replace(/\D/g, '');
        if (!cleaned) return 'HC-PAT-00000';
        return 'HC-PAT-' + cleaned.padStart(5, '0');
      }

      const picker = document.getElementById('doctorPatientPickerSelect');
      if (picker) {
        Array.from(picker.options).forEach(opt => {
          const pid = opt.getAttribute('data-pid');
          if (pid) {
            const baseName = (opt.textContent || '').trim();
            opt.textContent = baseName + ' \u2022 ' + formatPatientCode(pid);
          }
        });
      }

      const codeBadge = document.getElementById('selectedPatientCodePill');
      if (codeBadge) {
        const rawPid = codeBadge.getAttribute('data-pid');
        codeBadge.textContent = formatPatientCode(rawPid);
      }
    })();
  </script>

  <c:if test="${not empty patient}">
    <div class="card patient-summary-card">
      <div class="patient-summary-top">
        <div class="patient-identity-block">
          <span class="patient-avatar-lg"><i class="fa-solid fa-user-injured"></i></span>
          <div>
            <div class="patient-name-row">
              <h3><c:out value="${patient.name}"/></h3>
              <span class="patient-code-badge" id="selectedPatientCodePill" data-pid="${patient.id}">HC-PAT</span>
            </div>
            <div class="patient-meta-strip">
              <span><i class="fa-solid fa-envelope"></i> <c:out value="${patient.email}"/></span>
              <span><i class="fa-solid fa-phone"></i> <c:out value="${patient.phone}" default="-"/></span>
              <span><i class="fa-solid fa-cake-candles"></i> DOB: <c:out value="${patient.extra}" default="-"/></span>
            </div>
          </div>
        </div>
        <div class="patient-chart-pills">
          <span class="chart-stat-pill"><i class="fa-solid fa-file-medical"></i> ${records.size()} records</span>
          <span class="chart-stat-pill alt"><i class="fa-solid fa-notes-medical"></i> ${history.size()} visits</span>
        </div>
      </div>
    </div>

    <div class="card">
      <div class="consultations-toolbar">
        <div class="consultations-toolbar-left">
          <h3><i class="fa-solid fa-file-waveform"></i> Health records</h3>
          <span class="count-pill" id="recordsVisibleCount">Showing all ${records.size()} records</span>
        </div>
        <div class="consultations-filters">
          <div class="search-box">
            <i class="fa-solid fa-magnifying-glass"></i>
            <input type="search" id="recordSearchInput" placeholder="Search type, date, or details..." aria-label="Search health records">
          </div>
          <select id="recordTypeFilter" aria-label="Filter records by type">
            <option value="ALL">All Types</option>
          </select>
          <button type="button" class="reset-filter-btn" id="recordFilterReset">
            <i class="fa-solid fa-rotate-left"></i> Reset
          </button>
        </div>
      </div>

      <table class="records-table" id="patientHealthRecordsTable">
        <thead>
          <tr><th>Date</th><th>Type</th><th>Details</th></tr>
        </thead>
        <tbody>
          <c:forEach var="r" items="${records}">
            <tr class="health-record-row"
                data-date="${r.recordDate}"
                data-type="<c:out value='${r.recordType}'/>"
                data-desc="<c:out value='${r.description}'/>">
              <td class="time-cell">${r.recordDate}</td>
              <td><span class="record-type-pill"><c:out value="${r.recordType}"/></span></td>
              <td class="record-desc-cell"><c:out value="${r.description}"/></td>
            </tr>
          </c:forEach>
          <c:if test="${empty records}"><tr><td colspan="3" class="muted empty-table-cell">No records.</td></tr></c:if>
          <tr id="recordsFilterEmptyRow" hidden>
            <td colspan="3" class="muted empty-table-cell">No health records match the current filter.</td>
          </tr>
        </tbody>
      </table>
    </div>

    <div class="card">
      <h3><i class="fa-solid fa-clock-rotate-left"></i> Consultation history</h3>
      <div class="history-stack">
        <c:forEach var="c" items="${history}">
          <div class="msg recv history-entry">
            <div class="history-entry-top">
              <b><i class="fa-regular fa-calendar"></i> ${c.appointmentDate}</b>
              <span class="history-doc-badge"><i class="fa-solid fa-user-doctor"></i> <c:out value="${c.doctorName}"/></span>
            </div>
            <p class="history-advice-text"><c:out value="${c.advice}"/></p>
            <c:if test="${not empty c.prescription}"><div class="rx-callout"><i class="fa-solid fa-prescription"></i> <strong>Rx:</strong> <c:out value="${c.prescription}"/></div></c:if>
          </div>
        </c:forEach>
      </div>
      <c:if test="${empty history}"><p class="muted">No consultations yet.</p></c:if>
    </div>

    <script>
      (function() {
        const searchInput = document.getElementById('recordSearchInput');
        const typeSelect = document.getElementById('recordTypeFilter');
        const resetBtn = document.getElementById('recordFilterReset');
        const countPill = document.getElementById('recordsVisibleCount');
        const emptyRow = document.getElementById('recordsFilterEmptyRow');
        const rows = Array.from(document.querySelectorAll('#patientHealthRecordsTable tbody tr.health-record-row'));

        if (!rows.length) return;

        const seenTypes = new Set();
        rows.forEach(row => {
          const t = (row.getAttribute('data-type') || '').trim();
          if (t && !seenTypes.has(t)) {
            seenTypes.add(t);
            if (typeSelect) {
              const opt = document.createElement('option');
              opt.value = t;
              opt.textContent = t;
              typeSelect.appendChild(opt);
            }
          }
        });

        function applyRecordFilters() {
          const query = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
          const selectedType = typeSelect ? typeSelect.value : 'ALL';
          let visible = 0;

          rows.forEach(row => {
            const dateVal = (row.getAttribute('data-date') || '').toLowerCase();
            const typeVal = (row.getAttribute('data-type') || '').trim();
            const descVal = (row.getAttribute('data-desc') || '').toLowerCase();

            const matchesQuery = !query ||
              dateVal.includes(query) ||
              typeVal.toLowerCase().includes(query) ||
              descVal.includes(query);
            const matchesType = selectedType === 'ALL' || typeVal === selectedType;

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
</c:if>

<c:if test="${section eq 'messages'}">
  <div class="messages-studio-header">
    <div>
      <h1>Communication</h1>
      <p class="muted messages-subcopy">Direct clinical messaging between you and your patients.</p>
    </div>
    <span class="studio-badge"><i class="fa-solid fa-lock"></i> Direct Care Thread</span>
  </div>
  <div class="doctor-messages-shell">
    <%@ include file="fragments/messages.jspf" %>
  </div>
</c:if>
</main>

<!-- Centered Modern Logout Confirmation Modal -->
<div class="doctor-logout-backdrop" id="doctorLogoutBackdrop" hidden role="dialog" aria-modal="true" aria-labelledby="doctorLogoutTitle">
  <div class="doctor-logout-card">
    <div class="doctor-logout-badge">
      <i class="fa-solid fa-right-from-bracket"></i>
    </div>
    <span class="doctor-logout-tag">Session Security</span>
    <h3 id="doctorLogoutTitle">End doctor session?</h3>
    <p class="doctor-logout-copy">
      You are signed in as <strong><c:out value="${sessionScope.user.name}"/></strong>. Any unsaved consultation notes or form edits will not be saved.
    </p>
    <div class="doctor-logout-actions">
      <button type="button" class="doctor-btn-cancel" id="doctorLogoutCancelBtn">Stay signed in</button>
      <a href="${ctx}/logout" class="doctor-btn-confirm" id="doctorLogoutConfirmLink">
        <i class="fa-solid fa-arrow-right-from-bracket"></i> Log out
      </a>
    </div>
  </div>
</div>

<script>
  (function() {
    const DOC_PHOTO_KEY = 'hc_doctor_photo_v1';
    const DOC_SIDEBAR_KEY = 'hc_doctor_sidebar_collapsed_v1';
    const DOC_READ_NOTIFS_KEY = 'hc_doctor_read_notifs_v1';

    /* 1. 5-second auto-dismiss for status / flash messages */
    const mainEl = document.querySelector('.layout.doctor-modern main');
    if (mainEl) {
      const candidates = Array.from(mainEl.children).filter(el => {
        if (!el || el.tagName === 'H1' || el.tagName === 'SCRIPT' || el.tagName === 'HEADER') return false;
        if (el.classList.contains('card') || el.classList.contains('doctor-stats') ||
            el.classList.contains('schedule-studio') || el.classList.contains('consult-summary-strip') ||
            el.id === 'consultationsList' || el.classList.contains('messages-studio-header') ||
            el.classList.contains('doctor-messages-shell')) {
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
    const layoutEl = document.getElementById('doctorPortalLayout');
    const topToggleBtn = document.getElementById('docSidebarToggleBtn');
    const innerToggleBtn = document.getElementById('docSidebarInnerToggleBtn');
    const toggleLabel = document.getElementById('docSidebarToggleLabel');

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
        localStorage.setItem(DOC_SIDEBAR_KEY, collapsed ? '1' : '0');
      } catch (_) {}
    }

    let initialCollapsed = false;
    try {
      initialCollapsed = localStorage.getItem(DOC_SIDEBAR_KEY) === '1';
    } catch (_) {}
    setSidebarCollapsed(initialCollapsed);

    function toggleSidebar() {
      const next = !(layoutEl && layoutEl.classList.contains('is-sidebar-collapsed'));
      setSidebarCollapsed(next);
    }

    topToggleBtn?.addEventListener('click', toggleSidebar);
    innerToggleBtn?.addEventListener('click', toggleSidebar);

    /* 3. Profile dropdown + photo upload across topbar + schedule telemetry card */
    const docProfileBtn = document.getElementById('doctorTopbarProfile');
    const docProfileDropdown = document.getElementById('doctorProfileDropdown');
    const docDropdownUploadBtn = document.getElementById('docDropdownUploadPhotoBtn');
    const docDropdownRemoveBtn = document.getElementById('docDropdownRemovePhotoBtn');
    const docTopbarPhotoInput = document.getElementById('docTopbarPhotoInput');

    const choosePhotoBtn = document.getElementById('docChoosePhotoBtn');
    const removePhotoBtn = document.getElementById('docRemovePhotoBtn');
    const photoFileInput = document.getElementById('docPhotoFileInput');

    const avatarTargets = [
      { img: document.getElementById('docTopbarAvatarImg'), fallback: document.getElementById('docTopbarAvatarFallback') },
      { img: document.getElementById('docTelemetryAvatarImg'), fallback: document.getElementById('docTelemetryAvatarFallback') }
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
      const savedPhoto = localStorage.getItem(DOC_PHOTO_KEY);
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
          localStorage.setItem(DOC_PHOTO_KEY, result);
        } catch (_) {}
      };
      reader.readAsDataURL(file);
    }

    function closeDocProfileDropdown() {
      if (!docProfileDropdown) return;
      docProfileDropdown.hidden = true;
      docProfileBtn?.setAttribute('aria-expanded', 'false');
    }

    docProfileBtn?.addEventListener('click', function(e) {
      e.stopPropagation();
      if (!docProfileDropdown) return;
      const willOpen = docProfileDropdown.hidden;
      if (notifPopover && !notifPopover.hidden) {
        notifPopover.hidden = true;
        notifBtn?.setAttribute('aria-expanded', 'false');
      }
      docProfileDropdown.hidden = !willOpen;
      docProfileBtn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    });

    docDropdownUploadBtn?.addEventListener('click', function() {
      closeDocProfileDropdown();
      docTopbarPhotoInput?.click();
    });

    docTopbarPhotoInput?.addEventListener('change', function() {
      if (docTopbarPhotoInput.files && docTopbarPhotoInput.files[0]) {
        handlePhotoFile(docTopbarPhotoInput.files[0]);
      }
    });

    function clearDocPhoto() {
      applyPhotoDataUrl('');
      try {
        localStorage.removeItem(DOC_PHOTO_KEY);
      } catch (_) {}
    }

    docDropdownRemoveBtn?.addEventListener('click', function() {
      clearDocPhoto();
      closeDocProfileDropdown();
    });

    choosePhotoBtn?.addEventListener('click', () => photoFileInput?.click());
    photoFileInput?.addEventListener('change', () => {
      if (photoFileInput.files && photoFileInput.files[0]) {
        handlePhotoFile(photoFileInput.files[0]);
      }
    });

    removePhotoBtn?.addEventListener('click', clearDocPhoto);

    /* 4. Notification bell & deep link to Communication */
    const notifBtn = document.getElementById('doctorNotifBtn');
    const notifPopover = document.getElementById('doctorNotifPopover');
    const notifBadge = document.getElementById('doctorNotifBadge');
    const notifList = document.getElementById('doctorNotifList');
    const markAllReadBtn = document.getElementById('docNotifMarkAllReadBtn');

    function buildNotifications() {
      const items = [];
      const recvMsgs = Array.from(document.querySelectorAll('.msg.recv, .message.received, [class*="recv"]'));

      if (recvMsgs.length > 0) {
        recvMsgs.slice(-4).reverse().forEach((el, idx) => {
          const rawText = (el.textContent || '').trim().replace(/\s+/g, ' ');
          const preview = rawText.length > 88 ? rawText.slice(0, 88) + '...' : rawText;
          items.push({
            id: 'doc-msg-notif-' + idx + '-' + preview.slice(0, 18),
            title: 'Patient Message',
            body: preview || 'New patient message in communication thread.',
            meta: 'Communication',
            targetUrl: '${ctx}/doctor?section=messages'
          });
        });
      } else {
        items.push({
          id: 'doc-comm-thread-check',
          title: 'Patient Communication',
          body: 'Open Communication to view or reply to patient messages.',
          meta: 'Communication',
          targetUrl: '${ctx}/doctor?section=messages'
        });
      }
      return items;
    }

    let readIds = new Set();
    try {
      const parsed = JSON.parse(localStorage.getItem(DOC_READ_NOTIFS_KEY) || '[]');
      if (Array.isArray(parsed)) readIds = new Set(parsed);
    } catch (_) {}

    function saveReadIds() {
      try {
        localStorage.setItem(DOC_READ_NOTIFS_KEY, JSON.stringify(Array.from(readIds)));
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
      closeDocProfileDropdown();
      notifPopover.hidden = !willOpen;
      notifBtn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    });

    markAllReadBtn?.addEventListener('click', function() {
      buildNotifications().forEach(it => readIds.add(it.id));
      saveReadIds();
      renderNotifications();
    });

    document.addEventListener('click', function(e) {
      if (notifPopover && !notifPopover.hidden && !e.target.closest('#doctorNotifWrapper')) {
        notifPopover.hidden = true;
        notifBtn?.setAttribute('aria-expanded', 'false');
      }
      if (docProfileDropdown && !docProfileDropdown.hidden && !e.target.closest('#doctorProfileMenuWrapper')) {
        closeDocProfileDropdown();
      }
    });

    /* 5. Centered Logout Modal */
    const trigger = document.getElementById('doctorLogoutTrigger');
    const backdrop = document.getElementById('doctorLogoutBackdrop');
    const cancelBtn = document.getElementById('doctorLogoutCancelBtn');
    const confirmLink = document.getElementById('doctorLogoutConfirmLink');

    if (!trigger || !backdrop || !cancelBtn || !confirmLink) return;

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

    document.addEventListener('keydown', function(event) {
      if (event.key === 'Escape') {
        if (docProfileDropdown && !docProfileDropdown.hidden) closeDocProfileDropdown();
        if (notifPopover && !notifPopover.hidden) {
          notifPopover.hidden = true;
          notifBtn?.setAttribute('aria-expanded', 'false');
        }
        if (!backdrop.hidden) closeModal();
      }
    });

    (function() {
      const sharedKey = 'hc_platform_activity_log_v1';
      function logDoctorActivity(category, summary) {
        try {
          const cur = JSON.parse(localStorage.getItem(sharedKey) || '[]');
          const list = Array.isArray(cur) ? cur : [];
          const d = new Date();
          const stamp = d.toLocaleDateString([], { month: 'short', day: '2-digit' }) + ' ' +
            d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
          const latest = list[0];
          if (latest && latest.portal === 'Doctor' && latest.category === category && latest.summary === summary) return;
          list.unshift({
            id: String(Date.now()) + '-' + Math.random().toString(36).slice(2, 6),
            portal: 'Doctor',
            category: category,
            summary: summary,
            actor: '<c:out value="${sessionScope.user.name}"/>',
            time: stamp
          });
          localStorage.setItem(sharedKey, JSON.stringify(list.slice(0, 120)));
        } catch (_) {}
      }

      const sec = '${section}' || '${param.section}';
      if (sec) logDoctorActivity('Navigation', 'Viewed Doctor section: ' + sec);

      document.querySelectorAll('form[action$="/doctor"]').forEach(f => {
        f.addEventListener('submit', () => {
          const act = f.querySelector('input[name="action"]')?.value || 'action';
          const map = {
            addSlot: 'Added a working schedule period',
            deleteSlot: 'Removed a working schedule period',
            saveConsultation: 'Saved consultation advice / completed visit'
          };
          logDoctorActivity(
            act.includes('Slot') ? 'Appointments' : 'Consultations',
            map[act] || ('Doctor action: ' + act)
          );
        });
      });

      document.getElementById('docDropdownUploadPhotoBtn')?.addEventListener('click', () =>
        logDoctorActivity('Profile', 'Opened doctor profile photo uploader'));
      document.getElementById('docDropdownRemovePhotoBtn')?.addEventListener('click', () =>
        logDoctorActivity('Profile', 'Removed doctor profile photo'));
    })();
  })();
</script>
</div></body></html>