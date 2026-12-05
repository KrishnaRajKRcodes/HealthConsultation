<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ include file="fragments/head.jspf" %>
<link rel="stylesheet" href="${ctx}/css/admin-modern.css">
<c:set var="formAction" value="${ctx}/admin"/>
<c:set var="isActivityTab" value="${section eq 'activity' or param.section eq 'activity'}"/>
<div class="layout admin-modern" id="adminPortalLayout">
<aside class="sidebar" id="adminSidebar">

    <div class="sidebar-brand-row">
        <h2><i class="fa-solid fa-heart-pulse"></i>
            <span class="sidebar-label"><c:out value="${applicationScope.siteName}"/></span>
        </h2>
        <button type="button" class="sidebar-collapse-mini" id="adminSidebarInnerToggleBtn" title="Toggle sidebar width" aria-label="Toggle sidebar width">
            <i class="fa-solid fa-angles-left"></i>
        </button>
    </div>

    <a class="${(section eq 'analytics' and not isActivityTab) ? 'active' : ''}"
       href="${ctx}/admin?section=analytics" title="System Analytics">
        <i class="fa-solid fa-chart-line"></i>
        <span class="sidebar-label">System Analytics</span>
    </a>

    <a class="${section eq 'users' ? 'active' : ''}"
       href="${ctx}/admin?section=users" title="User Management">
        <i class="fa-solid fa-users"></i>
        <span class="sidebar-label">User Management</span>
    </a>

    <a class="${section eq 'appointments' ? 'active' : ''}"
       href="${ctx}/admin?section=appointments" title="Appointment Management">
        <i class="fa-solid fa-calendar-check"></i>
        <span class="sidebar-label">Appointment Management</span>
    </a>

    <a class="${isActivityTab ? 'active' : ''}"
       href="${ctx}/admin?section=activity" id="adminActivityNavLink" title="Activity Log">
        <i class="fa-solid fa-clock-rotate-left"></i>
        <span class="sidebar-label">Activity Log</span>
        <span class="sidebar-badge-count" id="sidebarActivityBadge">0</span>
    </a>

    <a class="${section eq 'settings' ? 'active' : ''}"
       href="${ctx}/admin?section=settings" title="System Settings">
        <i class="fa-solid fa-gear"></i>
        <span class="sidebar-label">System Settings</span>
    </a>

    <a href="${ctx}/logout" id="logoutTrigger" class="sidebar-logout-link" title="Logout">
        <i class="fa-solid fa-right-from-bracket"></i>
        <span class="sidebar-label">Logout</span>
    </a>

</aside>
<main>
<header class="admin-topbar" aria-label="Admin workspace header">
  <div class="admin-topbar-left">
    <button type="button" class="topbar-toggle-btn" id="adminSidebarToggleBtn" aria-label="Expand or retract side panel" title="Expand or retract side panel">
      <i class="fa-solid fa-bars-staggered"></i>
      <span id="adminSidebarToggleLabel">Retract</span>
    </button>
  </div>

  <div class="admin-topbar-right">
    <!-- Notification Bell & Popover -->
    <div class="notif-wrapper" id="adminNotifWrapper">
      <button type="button" class="notif-bell-btn" id="adminNotifBtn" aria-expanded="false" aria-controls="adminNotifPopover" aria-label="Notifications">
        <i class="fa-regular fa-bell"></i>
        <span class="notif-badge" id="adminNotifBadge">0</span>
      </button>

      <div class="notif-popover" id="adminNotifPopover" hidden role="region" aria-label="System notifications">
        <div class="notif-popover-head">
          <strong>Notifications</strong>
          <button type="button" class="notif-mark-read-btn" id="adminNotifMarkAllReadBtn">Mark all read</button>
        </div>
        <div class="notif-list" id="adminNotifList"></div>
      </div>
    </div>

    <!-- Admin Profile Pill with Dropdown Menu -->
    <div class="profile-menu-wrapper" id="adminProfileMenuWrapper">
      <button type="button" class="admin-topbar-pill" id="adminTopbarProfile" aria-expanded="false" aria-controls="adminProfileDropdown" title="Admin profile options">
        <span class="admin-avatar-badge">
          <img id="adminTopbarAvatarImg" class="admin-avatar-img" alt="Admin photo" hidden>
          <span id="adminTopbarAvatarFallback"><i class="fa-solid fa-user-shield"></i></span>
        </span>
        <span class="admin-topbar-info">
          <span class="admin-topbar-name"><c:out value="${sessionScope.user.name}"/></span>
          <span class="admin-topbar-role">Admin</span>
        </span>
        <i class="fa-solid fa-chevron-down profile-chevron"></i>
      </button>

      <input type="file" id="adminTopbarPhotoInput" accept="image/*" hidden>

      <div class="profile-dropdown" id="adminProfileDropdown" hidden role="menu" aria-label="Admin profile actions">
        <button type="button" class="profile-dropdown-item" id="adminDropdownUploadPhotoBtn" role="menuitem">
          <i class="fa-solid fa-camera"></i>
          <span>Add / Change Profile Pic</span>
        </button>
        <button type="button" class="profile-dropdown-item" id="adminDropdownRemovePhotoBtn" role="menuitem">
          <i class="fa-solid fa-trash-can"></i>
          <span>Remove Profile Pic</span>
        </button>
        <div class="profile-dropdown-divider"></div>
        <a class="profile-dropdown-item" href="${ctx}/admin?section=activity" role="menuitem">
          <i class="fa-solid fa-clock-rotate-left"></i>
          <span>Activity Log</span>
        </a>
        <a class="profile-dropdown-item" href="${ctx}/admin?section=users" role="menuitem">
          <i class="fa-solid fa-users"></i>
          <span>User Management</span>
        </a>
        <a class="profile-dropdown-item" href="${ctx}/admin?section=appointments" role="menuitem">
          <i class="fa-solid fa-calendar-check"></i>
          <span>Appointment Management</span>
        </a>
        <a class="profile-dropdown-item" href="${ctx}/admin?section=settings" role="menuitem">
          <i class="fa-solid fa-gear"></i>
          <span>System Settings</span>
        </a>
      </div>
    </div>
  </div>
</header>

<%@ include file="fragments/flash.jspf" %>

<c:if test="${section eq 'analytics' and not isActivityTab}">
  <div class="admin-section-header">
    <div>
      <h1>System Analytics</h1>
      <p class="muted section-subcopy">Real-time platform volume across users, consultation statuses, and doctor schedules.</p>
    </div>
    <span class="admin-studio-badge"><i class="fa-solid fa-pulse"></i> Live Telemetry</span>
  </div>

  <div class="stats" id="adminAnalyticsStats">
    <div class="stat"><b>${totalUsers}</b><span>Total users</span></div>
    <div class="stat"><b>${totalAppointments}</b><span>Total appointments</span></div>
    <div class="stat completed-kpi"><b id="analyticsCompletionRate">0%</b><span>Completion rate</span></div>
    <div class="stat avg-kpi"><b id="analyticsAvgPerDoctor">0</b><span>Avg visits / doctor</span></div>
    <c:forEach var="e" items="${usersByRole}">
      <div class="stat">
        <b>${e.value}</b>
        <span>
          <c:choose>
            <c:when test="${e.key eq 'ADMIN'}">Admins</c:when>
            <c:when test="${e.key eq 'DOCTOR'}">Doctors</c:when>
            <c:when test="${e.key eq 'PATIENT'}">Patients</c:when>
            <c:otherwise><c:out value="${e.key}"/></c:otherwise>
          </c:choose>
        </span>
      </div>
    </c:forEach>
  </div>

  <div class="spotlight-banner" id="topDoctorSpotlight" hidden>
    <div class="spotlight-left">
      <span class="spotlight-pill"><i class="fa-solid fa-award"></i> Top Doctor by Volume</span>
      <strong id="spotlightDoctorName">--</strong>
    </div>
    <span class="spotlight-stat" id="spotlightDoctorCount">--</span>
  </div>

  <div class="card">
    <h3><i class="fa-solid fa-chart-gantt"></i> Appointments by status</h3>
    <c:forEach var="e" items="${apptByStatus}">
      <div class="bar" data-status="<c:out value='${e.key}'/>" data-value="${e.value}">
        <span><c:out value="${e.key}"/></span>
        <div class="fill status-<c:out value='${e.key}'/>" data-pct="${totalAppointments == 0 ? 0 : e.value * 100 / totalAppointments}"></div>
        <div class="bar-metric">
          <i>${e.value}</i>
          <span class="pct-tag">0%</span>
        </div>
      </div>
    </c:forEach>
    <c:if test="${empty apptByStatus}"><p class="muted empty-table-cell">No appointment status data yet.</p></c:if>
  </div>

  <div class="card">
    <div class="users-toolbar">
      <div class="users-toolbar-heading">
        <h3><i class="fa-solid fa-user-doctor"></i> Appointments per doctor</h3>
        <span class="users-count-pill" id="docWorkloadVisibleCount">Showing all doctors</span>
      </div>
      <div class="users-filters">
        <div class="users-search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="docWorkloadSearch" placeholder="Search doctor..." aria-label="Search doctor workload">
        </div>
        <select id="docWorkloadSort" aria-label="Sort doctor workload">
          <option value="COUNT_DESC">Most Appointments</option>
          <option value="COUNT_ASC">Fewest Appointments</option>
          <option value="NAME_ASC">Doctor Name (A-Z)</option>
        </select>
      </div>
    </div>

    <table class="doctor-table" id="doctorWorkloadTable">
      <thead>
        <tr>
          <th>Doctor</th>
          <th>Workload Share</th>
          <th class="num-col">Appointments</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="e" items="${apptPerDoctor}">
          <tr class="doc-workload-row" data-doctor="<c:out value='${e.key}'/>" data-count="${e.value}">
            <td class="doc-name"><i class="fa-solid fa-user-doctor"></i> <c:out value="${e.key}"/></td>
            <td class="doc-share-cell">
              <div class="doc-share-wrap">
                <div class="doc-share-track">
                  <div class="doc-share-fill"></div>
                </div>
                <span class="pct-tag doc-share-pct">0%</span>
              </div>
            </td>
            <td class="num-col"><span class="appt-count">${e.value}</span></td>
          </tr>
        </c:forEach>
        <c:if test="${empty apptPerDoctor}"><tr><td colspan="3" class="muted empty-table-cell">No data yet.</td></tr></c:if>
        <tr id="docWorkloadEmptyRow" hidden>
          <td colspan="3" class="muted empty-table-cell">No matching doctor found.</td>
        </tr>
      </tbody>
    </table>
  </div>

  <div class="analytics-charts">
    <div class="card">
      <h3><i class="fa-solid fa-chart-pie"></i> Users by Role</h3>
      <canvas id="usersChart"></canvas>
    </div>

    <div class="card">
      <h3><i class="fa-solid fa-chart-column"></i> Appointments by Status</h3>
      <canvas id="appointmentsChart"></canvas>
    </div>
  </div>

  <div id="usersChartData" hidden>
    <c:forEach var="e" items="${usersByRole}">
      <span data-label="<c:out value='${e.key}'/>" data-value="${e.value}"></span>
    </c:forEach>
  </div>

  <div id="appointmentsChartData" hidden>
    <c:forEach var="e" items="${apptByStatus}">
      <span data-label="<c:out value='${e.key}'/>" data-value="${e.value}"></span>
    </c:forEach>
  </div>

  <script>
    (function() {
      let totalApptsFromBars = 0;
      let completedApptsFromBars = 0;

      document.querySelectorAll('.bar').forEach(bar => {
        const st = (bar.getAttribute('data-status') || '').trim().toUpperCase();
        const val = Number(bar.getAttribute('data-value')) || 0;
        totalApptsFromBars += val;
        if (st === 'COMPLETED') completedApptsFromBars += val;

        const fill = bar.querySelector('.fill[data-pct]');
        const pctTag = bar.querySelector('.pct-tag');
        if (!fill) return;
        const rawPct = parseFloat(fill.dataset.pct);
        const pct = Number.isFinite(rawPct) ? Math.max(0, Math.min(100, rawPct)) : 0;
        fill.style.width = pct + '%';
        if (pctTag) {
          const formatted = pct === 0 || Number.isInteger(pct) ? pct.toFixed(0) : pct.toFixed(1);
          pctTag.textContent = formatted + '%';
        }
      });

      const rateEl = document.getElementById('analyticsCompletionRate');
      if (rateEl) {
        const rate = totalApptsFromBars > 0 ? Math.round((completedApptsFromBars * 100) / totalApptsFromBars) : 0;
        rateEl.textContent = rate + '%';
      }

      const tbody = document.querySelector('#doctorWorkloadTable tbody');
      const docRows = Array.from(document.querySelectorAll('#doctorWorkloadTable tbody tr.doc-workload-row'));
      const avgEl = document.getElementById('analyticsAvgPerDoctor');

      if (docRows.length > 0) {
        let topDoctor = '';
        let topCount = -1;

        const counts = docRows.map(row => {
          const n = Number(row.getAttribute('data-count'));
          const safeN = Number.isFinite(n) && n > 0 ? n : 0;
          const docName = (row.getAttribute('data-doctor') || '').trim();
          if (safeN > topCount && docName) {
            topCount = safeN;
            topDoctor = docName;
          }
          return safeN;
        });
        const totalDocAppts = counts.reduce((acc, val) => acc + val, 0);

        if (avgEl) {
          const avg = totalDocAppts / docRows.length;
          avgEl.textContent = Number.isInteger(avg) ? String(avg) : avg.toFixed(1);
        }

        docRows.forEach((row, idx) => {
          const count = counts[idx];
          const sharePct = totalDocAppts > 0 ? (count * 100) / totalDocAppts : 0;
          const clampedPct = Math.max(0, Math.min(100, sharePct));
          const formattedPct = clampedPct === 0 || Number.isInteger(clampedPct)
            ? clampedPct.toFixed(0)
            : clampedPct.toFixed(1);

          const fillEl = row.querySelector('.doc-share-fill');
          const pctEl = row.querySelector('.doc-share-pct');

          if (fillEl) fillEl.style.width = clampedPct + '%';
          if (pctEl) pctEl.textContent = formattedPct + '%';
        });

        const spotlightEl = document.getElementById('topDoctorSpotlight');
        const spotlightNameEl = document.getElementById('spotlightDoctorName');
        const spotlightCountEl = document.getElementById('spotlightDoctorCount');
        if (spotlightEl && spotlightNameEl && spotlightCountEl && topDoctor && topCount > 0) {
          spotlightNameEl.textContent = topDoctor;
          spotlightCountEl.textContent = topCount + (topCount === 1 ? ' appointment' : ' appointments');
          spotlightEl.hidden = false;
        }

        const searchInput = document.getElementById('docWorkloadSearch');
        const sortSelect = document.getElementById('docWorkloadSort');
        const countPill = document.getElementById('docWorkloadVisibleCount');
        const emptyRow = document.getElementById('docWorkloadEmptyRow');

        function applyWorkloadView() {
          const q = (searchInput?.value || '').trim().toLowerCase();
          const mode = sortSelect?.value || 'COUNT_DESC';

          const sorted = [...docRows].sort((a, b) => {
            const nameA = (a.getAttribute('data-doctor') || '').trim();
            const nameB = (b.getAttribute('data-doctor') || '').trim();
            const cntA = Number(a.getAttribute('data-count')) || 0;
            const cntB = Number(b.getAttribute('data-count')) || 0;

            if (mode === 'COUNT_ASC') return cntA - cntB || nameA.localeCompare(nameB);
            if (mode === 'NAME_ASC') return nameA.localeCompare(nameB);
            return cntB - cntA || nameA.localeCompare(nameB);
          });

          let visible = 0;
          sorted.forEach(row => {
            const docName = (row.getAttribute('data-doctor') || '').toLowerCase();
            const show = !q || docName.includes(q);
            row.hidden = !show;
            if (show) visible++;
            tbody?.appendChild(row);
          });

          if (emptyRow) {
            emptyRow.hidden = visible > 0;
            tbody?.appendChild(emptyRow);
          }

          if (countPill) {
            countPill.textContent = visible === docRows.length
              ? 'Showing all ' + docRows.length + (docRows.length === 1 ? ' doctor' : ' doctors')
              : 'Showing ' + visible + ' of ' + docRows.length + ' doctors';
          }
        }

        searchInput?.addEventListener('input', applyWorkloadView);
        sortSelect?.addEventListener('change', applyWorkloadView);
        applyWorkloadView();
      } else if (avgEl) {
        avgEl.textContent = '0';
      }
    })();

    function readChartData(containerId) {
      const spans = document.querySelectorAll('#' + containerId + ' span[data-label]');
      const labels = [];
      const values = [];
      spans.forEach(s => {
        labels.push(s.getAttribute('data-label'));
        values.push(Number(s.getAttribute('data-value')) || 0);
      });
      return { labels, values };
    }

    if (typeof Chart !== 'undefined') {
      const usersCanvas = document.getElementById('usersChart');
      if (usersCanvas) {
        const uData = readChartData('usersChartData');
        new Chart(usersCanvas, {
          type: 'doughnut',
          data: {
            labels: uData.labels,
            datasets: [{
              data: uData.values,
              backgroundColor: ['#0f766e', '#0284c7', '#6366f1', '#d97706']
            }]
          },
          options: {
            responsive: true,
            plugins: {
              legend: { position: 'bottom' },
              tooltip: {
                callbacks: {
                  label: function(context) {
                    const label = context.label || '';
                    const value = Number(context.parsed) || 0;
                    const datasetValues = context.dataset.data || [];
                    const total = datasetValues.reduce((sum, v) => sum + (Number(v) || 0), 0);
                    const pct = total > 0 ? ((value * 100) / total) : 0;
                    const formattedPct = pct === 0 || Number.isInteger(pct) ? pct.toFixed(0) : pct.toFixed(1);
                    return ' ' + label + ': ' + value + ' (' + formattedPct + '%)';
                  }
                }
              }
            }
          }
        });
      }

      const apptCanvas = document.getElementById('appointmentsChart');
      if (apptCanvas) {
        const aData = readChartData('appointmentsChartData');
        const statusColorMap = {
          BOOKED: '#f59e0b',
          COMPLETED: '#14b8a6',
          CANCELLED: '#f43f5e'
        };
        const barColors = aData.labels.map(label => statusColorMap[label] || '#0d9488');

        new Chart(apptCanvas, {
          type: 'bar',
          data: {
            labels: aData.labels,
            datasets: [{
              label: 'Appointments',
              data: aData.values,
              backgroundColor: barColors,
              borderRadius: 6
            }]
          },
          options: {
            responsive: true,
            plugins: { legend: { display: false } },
            scales: {
              x: {
                ticks: { color: '#475569' },
                grid: { color: 'rgba(148, 163, 184, 0.16)' }
              },
              y: {
                beginAtZero: true,
                ticks: { precision: 0, color: '#475569' },
                grid: { color: 'rgba(148, 163, 184, 0.18)' }
              }
            }
          }
        });
      }
    }
  </script>
</c:if>

<c:if test="${section eq 'users' and not isActivityTab}">
  <h1>User Management</h1>
  <div class="card">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-user-plus"></i> Add user</h3>
        <p class="muted section-subcopy">Create an admin, doctor, or patient account with initial credentials.</p>
      </div>
      <span class="admin-studio-badge"><i class="fa-solid fa-key"></i> Provisioning</span>
    </div>
    <form method="post" action="${ctx}/admin" class="grid">
      <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="createUser">
      <label>Name<input name="name" required></label>
      <label>Email<input type="email" name="email" required></label>
      <label>Temporary password<input type="password" name="password" required minlength="8"></label>
      <label>Role<select name="role"><option value="PATIENT">Patient</option><option value="DOCTOR">Doctor</option><option value="ADMIN">Admin</option></select></label>
      <label>Phone<input name="phone"></label>
      <label>Specialization (doctor) / DOB yyyy-mm-dd (patient)<input name="extra"></label>
      <button class="btn"><i class="fa-solid fa-user-plus"></i> Create user</button>
    </form>
  </div>

  <div class="card users-directory-card">
    <div class="role-segmented-bar" id="userQuickRolePills" aria-label="Quick role filter">
      <button type="button" class="role-seg-btn is-active" data-role-pill="ALL">
        <i class="fa-solid fa-layer-group"></i>
        <span>All Roles</span>
        <em class="role-seg-count" id="roleCountALL">0</em>
      </button>
      <button type="button" class="role-seg-btn" data-role-pill="ADMIN">
        <i class="fa-solid fa-user-shield"></i>
        <span>Admins</span>
        <em class="role-seg-count" id="roleCountADMIN">0</em>
      </button>
      <button type="button" class="role-seg-btn" data-role-pill="DOCTOR">
        <i class="fa-solid fa-user-doctor"></i>
        <span>Doctors</span>
        <em class="role-seg-count" id="roleCountDOCTOR">0</em>
      </button>
      <button type="button" class="role-seg-btn" data-role-pill="PATIENT">
        <i class="fa-solid fa-hospital-user"></i>
        <span>Patients</span>
        <em class="role-seg-count" id="roleCountPATIENT">0</em>
      </button>
    </div>

    <div class="users-toolbar">
      <div class="users-toolbar-heading">
        <h3><i class="fa-solid fa-address-book"></i> Directory</h3>
        <span class="users-count-pill" id="usersVisibleCount">Showing all users</span>
      </div>

      <div class="users-filters">
        <div class="users-search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="userSearchInput" placeholder="Search name, email, or ID..." aria-label="Search users">
        </div>

        <select id="userRoleFilter" aria-label="Filter by role">
          <option value="ALL">All Roles</option>
          <option value="ADMIN">Admin</option>
          <option value="DOCTOR">Doctor</option>
          <option value="PATIENT">Patient</option>
        </select>

        <select id="userStatusFilter" aria-label="Filter by status">
          <option value="ALL">All Statuses</option>
          <option value="ACTIVE">Active</option>
          <option value="DISABLED">Disabled</option>
        </select>

        <button type="button" class="users-reset-btn" id="userFilterReset">
          <i class="fa-solid fa-rotate-left"></i> Reset
        </button>
      </div>
    </div>

    <table class="users-table" id="usersDirectoryTable">
      <thead>
        <tr><th>ID</th><th>Name</th><th>Email</th><th>Role</th><th>Status</th><th>Actions</th></tr>
      </thead>
      <tbody>
        <c:forEach var="u" items="${users}">
          <tr class="user-row"
              data-id="${u.id}"
              data-name="<c:out value='${u.name}'/>"
              data-email="<c:out value='${u.email}'/>"
              data-role="<c:out value='${u.roleName}'/>"
              data-status="${u.active ? 'ACTIVE' : 'DISABLED'}">
            <td class="user-id-cell">#${u.id}</td>
            <td class="user-name-cell"><c:out value="${u.name}"/></td>
            <td class="user-email-cell"><c:out value="${u.email}"/></td>
            <td><span class="role-pill role-${u.roleName}"><c:out value="${u.roleLabel}"/></span></td>
            <td><span class="badge ${u.active ? 'badge-COMPLETED' : 'badge-CANCELLED'}">${u.active ? 'Active' : 'Disabled'}</span></td>
            <td>
              <details>
                <summary>Edit</summary>
                <form method="post" action="${ctx}/admin" class="grid">
                  <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="updateUser"><input type="hidden" name="id" value="${u.id}">
                  <label>Name<input name="name" value="<c:out value='${u.name}'/>" required></label>
                  <label>Email<input type="email" name="email" value="<c:out value='${u.email}'/>" required></label>
                  <label>Role<select name="role">
                    <option value="PATIENT" ${u.roleName eq 'PATIENT' ? 'selected' : ''}>Patient</option>
                    <option value="DOCTOR" ${u.roleName eq 'DOCTOR' ? 'selected' : ''}>Doctor</option>
                    <option value="ADMIN" ${u.roleName eq 'ADMIN' ? 'selected' : ''}>Admin</option></select></label>
                  <label>Phone<input name="phone" value="<c:out value='${u.phone}'/>"></label>
                  <label>Specialization / DOB<input name="extra" value="<c:out value='${u.extra}'/>"></label>
                  <label class="check"><input type="checkbox" name="active" ${u.active ? 'checked' : ''}> Active</label>
                  <button class="btn">Save</button>
                </form>
              </details>
              <form method="post" action="${ctx}/admin"
                    data-admin-confirm-title="Delete this user?"
                    data-admin-confirm-copy="Deleting <c:out value='${u.name}'/> (#${u.id}) will remove this account and associated records."
                    data-admin-confirm-cta="Yes, delete user">
                <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="deleteUser"><input type="hidden" name="id" value="${u.id}">
                <button type="submit" class="btn danger small">Delete</button>
              </form>
            </td>
          </tr>
        </c:forEach>
        <tr id="usersFilterEmptyRow" hidden>
          <td colspan="6" class="muted empty-table-cell">No matching users found for the current filter.</td>
        </tr>
      </tbody>
    </table>
  </div>

  <script>
    (function() {
      const searchInput = document.getElementById('userSearchInput');
      const roleSelect = document.getElementById('userRoleFilter');
      const statusSelect = document.getElementById('userStatusFilter');
      const resetBtn = document.getElementById('userFilterReset');
      const countPill = document.getElementById('usersVisibleCount');
      const emptyRow = document.getElementById('usersFilterEmptyRow');
      const rolePills = Array.from(document.querySelectorAll('#userQuickRolePills .role-seg-btn'));
      const rows = Array.from(document.querySelectorAll('#usersDirectoryTable tbody tr.user-row'));

      if (!rows.length) return;

      const roleTotals = { ALL: rows.length, ADMIN: 0, DOCTOR: 0, PATIENT: 0 };
      rows.forEach(r => {
        const rr = (r.getAttribute('data-role') || '').trim().toUpperCase();
        if (Object.prototype.hasOwnProperty.call(roleTotals, rr)) {
          roleTotals[rr]++;
        }
      });

      Object.keys(roleTotals).forEach(k => {
        const badge = document.getElementById('roleCount' + k);
        if (badge) badge.textContent = String(roleTotals[k]);
      });

      function syncRolePills(selectedRole) {
        rolePills.forEach(p => {
          p.classList.toggle('is-active', (p.getAttribute('data-role-pill') || 'ALL') === selectedRole);
        });
      }

      rolePills.forEach(pill => {
        pill.addEventListener('click', function() {
          const r = pill.getAttribute('data-role-pill') || 'ALL';
          if (roleSelect) roleSelect.value = r;
          syncRolePills(r);
          applyUserFilters();
        });
      });

      function applyUserFilters() {
        const query = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
        const role = roleSelect ? roleSelect.value : 'ALL';
        const status = statusSelect ? statusSelect.value : 'ALL';
        syncRolePills(role);

        let visibleCount = 0;

        rows.forEach(row => {
          const idText = (row.getAttribute('data-id') || '').toLowerCase();
          const nameText = (row.getAttribute('data-name') || '').toLowerCase();
          const emailText = (row.getAttribute('data-email') || '').toLowerCase();
          const rowRole = row.getAttribute('data-role') || '';
          const rowStatus = row.getAttribute('data-status') || '';

          const matchesQuery = !query ||
            idText.includes(query) ||
            nameText.includes(query) ||
            emailText.includes(query);
          const matchesRole = role === 'ALL' || rowRole === role;
          const matchesStatus = status === 'ALL' || rowStatus === status;

          const show = matchesQuery && matchesRole && matchesStatus;
          row.hidden = !show;
          if (show) visibleCount++;
        });

        if (emptyRow) {
          emptyRow.hidden = visibleCount > 0;
        }

        if (countPill) {
          countPill.textContent = visibleCount === rows.length
            ? 'Showing all ' + rows.length + ' users'
            : 'Showing ' + visibleCount + ' of ' + rows.length + ' users';
        }
      }

      if (searchInput) searchInput.addEventListener('input', applyUserFilters);
      if (roleSelect) roleSelect.addEventListener('change', applyUserFilters);
      if (statusSelect) statusSelect.addEventListener('change', applyUserFilters);

      if (resetBtn) {
        resetBtn.addEventListener('click', function() {
          if (searchInput) searchInput.value = '';
          if (roleSelect) roleSelect.value = 'ALL';
          if (statusSelect) statusSelect.value = 'ALL';
          applyUserFilters();
        });
      }

      applyUserFilters();
    })();
  </script>
</c:if>

<c:if test="${section eq 'appointments' and not isActivityTab}">
  <h1>Appointment Management</h1>
  <div class="card">
    <div class="card-header-split">
      <div>
        <h3><i class="fa-solid fa-calendar-plus"></i> Schedule an appointment</h3>
        <p class="muted section-subcopy">Book a consultation slot on behalf of a patient.</p>
      </div>
      <span class="admin-studio-badge"><i class="fa-solid fa-clock"></i> Dispatch</span>
    </div>
    <form method="post" action="${ctx}/admin" class="grid">
      <input type="hidden" name="_csrf" value="${csrf}"><input type="hidden" name="action" value="bookAppointment">
      <label>Patient<select name="patientId" required><c:forEach var="p" items="${patients}"><option value="${p.id}"><c:out value="${p.name}"/></option></c:forEach></select></label>
      <label>Doctor<select name="doctorId" required><c:forEach var="d" items="${doctors}"><option value="${d.id}"><c:out value="${d.name}"/> - <c:out value="${d.extra}"/></option></c:forEach></select></label>
      <label>Date<input type="date" name="date" required></label>
      <label>Time<input type="time" name="time" required></label>
      <label>Reason<input name="reason" maxlength="255"></label>
      <button class="btn"><i class="fa-solid fa-calendar-plus"></i> Schedule</button>
    </form>
    <p class="muted appt-help-note"><i class="fa-solid fa-circle-info"></i> The time must fall inside the doctor's working hours and must be free.</p>
  </div>

  <div class="card appointments-list-card">
    <div class="quick-pill-bar" id="apptQuickStatusPills" aria-label="Quick status filter">
      <button type="button" class="quick-filter-pill is-active" data-status-pill="ALL">All</button>
      <button type="button" class="quick-filter-pill" data-status-pill="BOOKED">BOOKED</button>
      <button type="button" class="quick-filter-pill" data-status-pill="COMPLETED">COMPLETED</button>
      <button type="button" class="quick-filter-pill" data-status-pill="CANCELLED">CANCELLED</button>
    </div>

    <div class="users-toolbar">
      <div class="users-toolbar-heading">
        <h3><i class="fa-solid fa-calendar-days"></i> Scheduled Appointments</h3>
        <span class="users-count-pill" id="apptsVisibleCount">Showing all appointments</span>
      </div>

      <div class="users-filters">
        <div class="users-search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="apptSearchInput" placeholder="Search patient, doctor, date, #..." aria-label="Search appointments">
        </div>

        <select id="apptStatusFilter" aria-label="Filter by status">
          <option value="ALL">All Statuses</option>
          <option value="BOOKED">BOOKED</option>
          <option value="COMPLETED">COMPLETED</option>
          <option value="CANCELLED">CANCELLED</option>
        </select>

        <select id="apptTimelineFilter" aria-label="Filter by date timeline">
          <option value="ALL">All Dates</option>
          <option value="UPCOMING">Upcoming / Today</option>
          <option value="PAST">Past</option>
        </select>

        <button type="button" class="users-reset-btn" id="apptFilterReset">
          <i class="fa-solid fa-rotate-left"></i> Reset
        </button>
      </div>
    </div>

    <table class="appointments-table" id="appointmentsDirectoryTable">
      <thead>
        <tr>
          <th>#</th>
          <th>Date</th>
          <th>Time</th>
          <th>Patient</th>
          <th>Doctor</th>
          <th>Status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <c:forEach var="a" items="${appointments}">
          <tr class="appt-row"
              data-id="${a.id}"
              data-date="<c:out value='${a.date}'/>"
              data-time="<c:out value='${a.time}'/>"
              data-patient="<c:out value='${a.patientName}'/>"
              data-doctor="<c:out value='${a.doctorName}'/>"
              data-status="<c:out value='${a.statusName}'/>">
            <td class="appt-id">#${a.id}</td>
            <td class="appt-date"><c:out value="${a.date}"/></td>
            <td class="appt-time"><c:out value="${a.time}"/></td>
            <td><c:out value="${a.patientName}"/></td>
            <td class="doc-name"><i class="fa-solid fa-user-doctor"></i> <c:out value="${a.doctorName}"/></td>
            <td>
              <span class="appt-status-badge status-<c:out value='${a.statusName}'/>">
                <c:out value="${a.statusName}"/>
              </span>
            </td>
            <td class="row">
              <form method="post" action="${ctx}/admin">
                <input type="hidden" name="_csrf" value="${csrf}">
                <input type="hidden" name="action" value="setStatus">
                <input type="hidden" name="id" value="${a.id}">
                <select name="status" class="status-select status-<c:out value='${a.statusName}'/>" onchange="this.form.submit()">
                  <option value="BOOKED" ${a.statusName eq 'BOOKED' ? 'selected' : ''}>BOOKED</option>
                  <option value="COMPLETED" ${a.statusName eq 'COMPLETED' ? 'selected' : ''}>COMPLETED</option>
                  <option value="CANCELLED" ${a.statusName eq 'CANCELLED' ? 'selected' : ''}>CANCELLED</option>
                </select>
              </form>
              <form method="post" action="${ctx}/admin"
                    data-admin-confirm-title="Delete appointment #${a.id}?"
                    data-admin-confirm-copy="Remove the visit for <c:out value='${a.patientName}'/> with <c:out value='${a.doctorName}'/> on ${a.date}."
                    data-admin-confirm-cta="Yes, delete">
                <input type="hidden" name="_csrf" value="${csrf}">
                <input type="hidden" name="action" value="deleteAppointment">
                <input type="hidden" name="id" value="${a.id}">
                <button type="submit" class="btn danger small">Delete</button>
              </form>
            </td>
          </tr>
        </c:forEach>
        <c:if test="${empty appointments}">
          <tr>
            <td colspan="7" class="muted empty-table-cell">No appointments yet.</td>
          </tr>
        </c:if>
        <tr id="apptsFilterEmptyRow" hidden>
          <td colspan="7" class="muted empty-table-cell">No matching appointments found for the current filter.</td>
        </tr>
      </tbody>
    </table>
  </div>

  <script>
    (function() {
      const searchInput = document.getElementById('apptSearchInput');
      const statusSelect = document.getElementById('apptStatusFilter');
      const timelineSelect = document.getElementById('apptTimelineFilter');
      const resetBtn = document.getElementById('apptFilterReset');
      const countPill = document.getElementById('apptsVisibleCount');
      const emptyRow = document.getElementById('apptsFilterEmptyRow');
      const statusPills = Array.from(document.querySelectorAll('#apptQuickStatusPills .quick-filter-pill'));
      const rows = Array.from(document.querySelectorAll('#appointmentsDirectoryTable tbody tr.appt-row'));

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

      function getTodayIsoLocal() {
        const now = new Date();
        const year = now.getFullYear();
        const month = String(now.getMonth() + 1).padStart(2, '0');
        const day = String(now.getDate()).padStart(2, '0');
        return year + '-' + month + '-' + day;
      }

      function applyApptFilters() {
        const query = (searchInput && searchInput.value ? searchInput.value : '').trim().toLowerCase();
        const status = statusSelect ? statusSelect.value : 'ALL';
        const timeline = timelineSelect ? timelineSelect.value : 'ALL';
        syncStatusPills(status);
        const todayIso = getTodayIsoLocal();

        let visibleCount = 0;

        rows.forEach(row => {
          const idText = ('#' + (row.getAttribute('data-id') || '')).toLowerCase();
          const dateText = (row.getAttribute('data-date') || '').trim();
          const timeText = (row.getAttribute('data-time') || '').toLowerCase();
          const patientText = (row.getAttribute('data-patient') || '').toLowerCase();
          const doctorText = (row.getAttribute('data-doctor') || '').toLowerCase();
          const rowStatus = (row.getAttribute('data-status') || '').trim();

          const matchesQuery = !query ||
            idText.includes(query) ||
            dateText.toLowerCase().includes(query) ||
            timeText.includes(query) ||
            patientText.includes(query) ||
            doctorText.includes(query);

          const matchesStatus = status === 'ALL' || rowStatus === status;

          let matchesTimeline = true;
          if (timeline === 'UPCOMING') {
            matchesTimeline = Boolean(dateText) && dateText >= todayIso;
          } else if (timeline === 'PAST') {
            matchesTimeline = Boolean(dateText) && dateText < todayIso;
          }

          const show = matchesQuery && matchesStatus && matchesTimeline;
          row.hidden = !show;
          if (show) visibleCount++;
        });

        if (emptyRow) {
          emptyRow.hidden = visibleCount > 0;
        }

        if (countPill) {
          countPill.textContent = visibleCount === rows.length
            ? 'Showing all ' + rows.length + (rows.length === 1 ? ' appointment' : ' appointments')
            : 'Showing ' + visibleCount + ' of ' + rows.length + ' appointments';
        }
      }

      if (searchInput) searchInput.addEventListener('input', applyApptFilters);
      if (statusSelect) statusSelect.addEventListener('change', applyApptFilters);
      if (timelineSelect) timelineSelect.addEventListener('change', applyApptFilters);

      if (resetBtn) {
        resetBtn.addEventListener('click', function() {
          if (searchInput) searchInput.value = '';
          if (statusSelect) statusSelect.value = 'ALL';
          if (timelineSelect) timelineSelect.value = 'ALL';
          applyApptFilters();
        });
      }

      applyApptFilters();
    })();
  </script>
</c:if>

<c:if test="${isActivityTab}">
  <div class="admin-section-header">
    <div>
      <h1>Activity Log</h1>
      <p class="muted section-subcopy">Unified audit trail across Admin, Doctor, and Patient portals in this browser.</p>
    </div>
    <span class="admin-studio-badge"><i class="fa-solid fa-tower-broadcast"></i> Cross-Portal Audit</span>
  </div>

  <div class="stats" id="activityPortalStats">
    <div class="stat"><b id="actTotalCount">0</b><span>Total logged events</span></div>
    <div class="stat"><b id="actAdminCount">0</b><span>Admin actions</span></div>
    <div class="stat"><b id="actDoctorCount">0</b><span>Doctor actions</span></div>
    <div class="stat"><b id="actPatientCount">0</b><span>Patient actions</span></div>
  </div>

  <div class="card activity-log-card" id="adminActivityLogCard">
    <div class="role-segmented-bar" id="activityPortalPills" aria-label="Filter by portal">
      <button type="button" class="role-seg-btn is-active" data-portal-pill="ALL">
        <i class="fa-solid fa-globe"></i><span>All Portals</span>
      </button>
      <button type="button" class="role-seg-btn" data-portal-pill="Admin">
        <i class="fa-solid fa-user-shield"></i><span>Admin</span>
      </button>
      <button type="button" class="role-seg-btn" data-portal-pill="Doctor">
        <i class="fa-solid fa-user-doctor"></i><span>Doctor</span>
      </button>
      <button type="button" class="role-seg-btn" data-portal-pill="Patient">
        <i class="fa-solid fa-user"></i><span>Patient</span>
      </button>
    </div>

    <div class="users-toolbar">
      <div class="users-toolbar-heading">
        <h3><i class="fa-solid fa-clock-rotate-left"></i> Event Stream</h3>
        <span class="users-count-pill" id="activityLogCount">0 events</span>
      </div>
      <div class="users-filters">
        <div class="users-search-box">
          <i class="fa-solid fa-magnifying-glass"></i>
          <input type="search" id="activityLogSearch" placeholder="Search action, portal, or user..." aria-label="Search activity log">
        </div>
        <select id="activityLogCategoryFilter" aria-label="Filter activity by category">
          <option value="ALL">All Categories</option>
          <option value="Session">Session</option>
          <option value="Navigation">Navigation</option>
          <option value="Directory">Directory</option>
          <option value="Appointments">Appointments</option>
          <option value="Consultations">Consultations</option>
          <option value="Records">Records</option>
          <option value="Messages">Messages</option>
          <option value="Settings">Settings</option>
          <option value="Profile">Profile</option>
        </select>
        <button type="button" class="users-reset-btn export-btn" id="activityLogExportCsvBtn" title="Download visible activity log as CSV">
          <i class="fa-solid fa-file-csv"></i> Export CSV
        </button>
        <button type="button" class="users-reset-btn export-btn" id="activityLogExportJsonBtn" title="Download visible activity log as JSON">
          <i class="fa-solid fa-file-code"></i> Export JSON
        </button>
        <button type="button" class="users-reset-btn" id="activityLogClearBtn">
          <i class="fa-solid fa-trash-can"></i> Clear Log
        </button>
      </div>
    </div>

    <div class="activity-log-list" id="activityLogList">
      <p class="muted empty-table-cell" id="activityLogEmptyMsg">No recorded activity yet.</p>
    </div>
  </div>
</c:if>

<c:if test="${section eq 'settings' and not isActivityTab}">
  <h1>System Settings</h1>
  <div class="settings-studio">
    <div class="card settings-card">
      <div class="settings-card-header">
        <div>
          <h3><i class="fa-solid fa-sliders"></i> Platform configuration</h3>
          <p class="muted settings-subtitle">Adjust clinic identity, consultation slot intervals, and advance booking horizon.</p>
        </div>
        <span class="settings-chip"><i class="fa-solid fa-shield-halved"></i> Live Config</span>
      </div>

      <form method="post" action="${ctx}/admin" class="settings-form" id="systemSettingsForm">
        <input type="hidden" name="_csrf" value="${csrf}">
        <input type="hidden" name="action" value="saveSettings">

        <div class="setting-row">
          <label for="cfgSiteName">
            <span class="setting-label-title">Site name</span>
            <span class="setting-hint">Shown across the navigation header, sidebar brand, and patient portal.</span>
          </label>
          <input id="cfgSiteName" name="site_name" value="<c:out value='${settings.site_name}'/>" required>
        </div>

        <div class="setting-row">
          <label for="cfgSlotMinutes">
            <span class="setting-label-title">Appointment slot length (minutes, 10-120)</span>
            <span class="setting-hint">Standard duration per consultation block (10 to 120 minutes).</span>
          </label>
          <div class="setting-control-group">
            <input id="cfgSlotMinutes" type="number" name="slot_minutes" value="${settings.slot_minutes}" min="10" max="120" required>
            <span class="unit-badge">min / slot</span>
          </div>
        </div>

        <div class="setting-row">
          <label for="cfgMaxAdvanceDays">
            <span class="setting-label-title">Booking window (days ahead, 1-365)</span>
            <span class="setting-hint">How far into the future patients and staff can schedule visits (1 to 365 days).</span>
          </label>
          <div class="setting-control-group">
            <input id="cfgMaxAdvanceDays" type="number" name="max_advance_days" value="${settings.max_advance_days}" min="1" max="365" required>
            <span class="unit-badge">days ahead</span>
          </div>
        </div>

        <div class="settings-actions">
          <button class="btn"><i class="fa-solid fa-floppy-disk"></i> Save settings</button>
          <span class="muted settings-save-note">Changes apply immediately across scheduling workflows.</span>
        </div>
      </form>
    </div>

    <aside class="card settings-telemetry">
      <div class="telemetry-eyebrow"><i class="fa-solid fa-wave-square"></i> Scheduling Telemetry Preview</div>
      <div class="admin-telemetry-identity">
        <img id="adminTelemetryAvatarImg" class="admin-telemetry-avatar" alt="Admin avatar" hidden>
        <span id="adminTelemetryAvatarFallback" class="admin-telemetry-avatar-fallback"><i class="fa-solid fa-user-shield"></i></span>
        <div>
          <h3 id="previewSiteName"><c:out value="${settings.site_name}"/></h3>
          <p class="admin-telemetry-sub"><c:out value="${sessionScope.user.name}"/> &middot; System Admin</p>
        </div>
      </div>

      <div class="telemetry-grid">
        <div class="telemetry-metric">
          <span class="telemetry-label">Slots / Hour</span>
          <strong id="previewSlotsPerHour">2</strong>
        </div>
        <div class="telemetry-metric">
          <span class="telemetry-label">Booking Horizon</span>
          <strong id="previewHorizonText">60d</strong>
        </div>
      </div>

      <div class="telemetry-rule">
        <div class="telemetry-rule-row">
          <span>Slot Cadence</span>
          <span id="previewSlotCadence">${settings.slot_minutes} min</span>
        </div>
        <div class="telemetry-meter">
          <div class="telemetry-meter-fill" id="previewSlotMeter"></div>
        </div>
      </div>

      <div class="telemetry-rule">
        <div class="telemetry-rule-row">
          <span>Advance Window</span>
          <span id="previewWindowCadence">${settings.max_advance_days} days</span>
        </div>
        <div class="telemetry-meter">
          <div class="telemetry-meter-fill horizon" id="previewWindowMeter"></div>
        </div>
      </div>

      <p class="telemetry-footnote" id="previewSummaryLine">
        Patients can book slots up to ${settings.max_advance_days} days ahead in ${settings.slot_minutes}-minute intervals.
      </p>
    </aside>
  </div>

  <script>
    (function() {
      const siteInput = document.getElementById('cfgSiteName');
      const slotInput = document.getElementById('cfgSlotMinutes');
      const daysInput = document.getElementById('cfgMaxAdvanceDays');

      const previewSiteName = document.getElementById('previewSiteName');
      const previewSlotsPerHour = document.getElementById('previewSlotsPerHour');
      const previewHorizonText = document.getElementById('previewHorizonText');
      const previewSlotCadence = document.getElementById('previewSlotCadence');
      const previewWindowCadence = document.getElementById('previewWindowCadence');
      const previewSlotMeter = document.getElementById('previewSlotMeter');
      const previewWindowMeter = document.getElementById('previewWindowMeter');
      const previewSummaryLine = document.getElementById('previewSummaryLine');

      if (!siteInput || !slotInput || !daysInput) return;

      function updateSettingsPreview() {
        const cleanName = (siteInput.value || '').trim() || 'HealthConnect';
        const rawSlot = parseInt(slotInput.value, 10);
        const rawDays = parseInt(daysInput.value, 10);

        const slot = Number.isFinite(rawSlot) ? Math.max(10, Math.min(120, rawSlot)) : 30;
        const days = Number.isFinite(rawDays) ? Math.max(1, Math.min(365, rawDays)) : 60;

        const slotsPerHour = (60 / slot).toFixed(1).replace(/\.0$/, '');
        const slotPct = Math.max(8, Math.min(100, (slot / 120) * 100));
        const dayPct = Math.max(6, Math.min(100, (days / 365) * 100));

        if (previewSiteName) previewSiteName.textContent = cleanName;
        if (previewSlotsPerHour) previewSlotsPerHour.textContent = slotsPerHour;
        if (previewHorizonText) previewHorizonText.textContent = days + 'd';
        if (previewSlotCadence) previewSlotCadence.textContent = slot + ' min';
        if (previewWindowCadence) previewWindowCadence.textContent = days + (days === 1 ? ' day' : ' days');
        if (previewSlotMeter) previewSlotMeter.style.width = slotPct + '%';
        if (previewWindowMeter) previewWindowMeter.style.width = dayPct + '%';
        if (previewSummaryLine) {
          previewSummaryLine.textContent =
            cleanName + ' schedules consultations in ' + slot + '-minute blocks up to ' +
            days + (days === 1 ? ' day' : ' days') + ' in advance.';
        }
      }

      siteInput.addEventListener('input', updateSettingsPreview);
      slotInput.addEventListener('input', updateSettingsPreview);
      daysInput.addEventListener('input', updateSettingsPreview);
      updateSettingsPreview();
    })();
  </script>
</c:if>
</main>

<!-- Centered Warning / Action Confirmation Modal -->
<div class="logout-modal-backdrop" id="adminActionBackdrop" hidden role="dialog" aria-modal="true" aria-labelledby="adminActionTitle">
  <div class="logout-modal-card">
    <div class="logout-modal-badge">
      <i class="fa-solid fa-triangle-exclamation"></i>
    </div>
    <span class="logout-modal-tag">Please Confirm</span>
    <h3 id="adminActionTitle">Confirm deletion?</h3>
    <p class="logout-modal-copy" id="adminActionCopy">
      Are you sure you want to delete this item?
    </p>
    <div class="logout-modal-actions">
      <button type="button" class="logout-btn-cancel" id="adminActionCancelBtn">Keep</button>
      <button type="button" class="logout-btn-confirm" id="adminActionConfirmBtn">
        <i class="fa-solid fa-check"></i> <span id="adminActionCtaLabel">Delete</span>
      </button>
    </div>
  </div>
</div>

<!-- Centered Modern Logout Confirmation Modal -->
<div class="logout-modal-backdrop" id="logoutModalBackdrop" hidden role="dialog" aria-modal="true" aria-labelledby="logoutModalTitle">
  <div class="logout-modal-card">
    <div class="logout-modal-badge">
      <i class="fa-solid fa-right-from-bracket"></i>
    </div>
    <span class="logout-modal-tag">Session Security</span>
    <h3 id="logoutModalTitle">End admin session?</h3>
    <p class="logout-modal-copy">
      You are signed in as <strong><c:out value="${sessionScope.user.name}"/></strong>. Any unsaved form edits on this screen will not be submitted.
    </p>
    <div class="logout-modal-actions">
      <button type="button" class="logout-btn-cancel" id="logoutCancelBtn">Stay signed in</button>
      <a href="${ctx}/logout" class="logout-btn-confirm" id="logoutConfirmLink">
        <i class="fa-solid fa-arrow-right-from-bracket"></i> Log out
      </a>
    </div>
  </div>
</div>

<script>
  (function() {
    const ADMIN_PHOTO_KEY = 'hc_admin_photo_v1';
    const ADMIN_SIDEBAR_KEY = 'hc_admin_sidebar_collapsed_v1';
    const ADMIN_READ_NOTIFS_KEY = 'hc_admin_read_notifs_v1';
    const ACTIVITY_LOG_KEY = 'hc_platform_activity_log_v1';

    /* 1. 5-second auto-dismiss for status / flash messages */
    const mainEl = document.querySelector('.layout.admin-modern main');
    if (mainEl) {
      const candidates = Array.from(mainEl.children).filter(el => {
        if (!el || el.tagName === 'H1' || el.tagName === 'SCRIPT' || el.tagName === 'HEADER') return false;
        if (el.classList.contains('card') || el.classList.contains('stats') ||
            el.classList.contains('spotlight-banner') || el.classList.contains('analytics-charts') ||
            el.classList.contains('settings-studio') || el.classList.contains('admin-section-header')) {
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
    const layoutEl = document.getElementById('adminPortalLayout');
    const topToggleBtn = document.getElementById('adminSidebarToggleBtn');
    const innerToggleBtn = document.getElementById('adminSidebarInnerToggleBtn');
    const toggleLabel = document.getElementById('adminSidebarToggleLabel');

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
        localStorage.setItem(ADMIN_SIDEBAR_KEY, collapsed ? '1' : '0');
      } catch (_) {}
    }

    let initialCollapsed = false;
    try {
      initialCollapsed = localStorage.getItem(ADMIN_SIDEBAR_KEY) === '1';
    } catch (_) {}
    setSidebarCollapsed(initialCollapsed);

    function toggleSidebar() {
      const next = !(layoutEl && layoutEl.classList.contains('is-sidebar-collapsed'));
      setSidebarCollapsed(next);
    }

    topToggleBtn?.addEventListener('click', toggleSidebar);
    innerToggleBtn?.addEventListener('click', toggleSidebar);

    /* 3. Admin profile dropdown + photo upload */
    const adminProfileBtn = document.getElementById('adminTopbarProfile');
    const adminProfileDropdown = document.getElementById('adminProfileDropdown');
    const adminDropdownUploadBtn = document.getElementById('adminDropdownUploadPhotoBtn');
    const adminDropdownRemoveBtn = document.getElementById('adminDropdownRemovePhotoBtn');
    const adminTopbarPhotoInput = document.getElementById('adminTopbarPhotoInput');

    const avatarTargets = [
      { img: document.getElementById('adminTopbarAvatarImg'), fallback: document.getElementById('adminTopbarAvatarFallback') },
      { img: document.getElementById('adminTelemetryAvatarImg'), fallback: document.getElementById('adminTelemetryAvatarFallback') }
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
      const savedPhoto = localStorage.getItem(ADMIN_PHOTO_KEY);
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
          localStorage.setItem(ADMIN_PHOTO_KEY, result);
        } catch (_) {}
      };
      reader.readAsDataURL(file);
    }

    function closeAdminProfileDropdown() {
      if (!adminProfileDropdown) return;
      adminProfileDropdown.hidden = true;
      adminProfileBtn?.setAttribute('aria-expanded', 'false');
    }

    adminProfileBtn?.addEventListener('click', function(e) {
      e.stopPropagation();
      if (!adminProfileDropdown) return;
      const willOpen = adminProfileDropdown.hidden;
      if (notifPopover && !notifPopover.hidden) {
        notifPopover.hidden = true;
        notifBtn?.setAttribute('aria-expanded', 'false');
      }
      adminProfileDropdown.hidden = !willOpen;
      adminProfileBtn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    });

    adminDropdownUploadBtn?.addEventListener('click', function() {
      closeAdminProfileDropdown();
      adminTopbarPhotoInput?.click();
    });

    adminTopbarPhotoInput?.addEventListener('change', function() {
      if (adminTopbarPhotoInput.files && adminTopbarPhotoInput.files[0]) {
        handlePhotoFile(adminTopbarPhotoInput.files[0]);
      }
    });

    adminDropdownRemoveBtn?.addEventListener('click', function() {
      applyPhotoDataUrl('');
      try {
        localStorage.removeItem(ADMIN_PHOTO_KEY);
      } catch (_) {}
      closeAdminProfileDropdown();
    });

    /* 4. Notification bell & quick navigation popover */
    const notifBtn = document.getElementById('adminNotifBtn');
    const notifPopover = document.getElementById('adminNotifPopover');
    const notifBadge = document.getElementById('adminNotifBadge');
    const notifList = document.getElementById('adminNotifList');
    const markAllReadBtn = document.getElementById('adminNotifMarkAllReadBtn');

    function buildNotifications() {
      return [
        {
          id: 'admin-notif-activity',
          title: 'Cross-Portal Activity',
          body: 'Inspect live actions recorded across Admin, Doctor, and Patient portals.',
          meta: 'Activity Log',
          targetUrl: '${ctx}/admin?section=activity'
        },
        {
          id: 'admin-notif-appts',
          title: 'Appointment Queue',
          body: 'Review scheduled, completed, or cancelled visits across all doctors.',
          meta: 'Appointments',
          targetUrl: '${ctx}/admin?section=appointments'
        },
        {
          id: 'admin-notif-users',
          title: 'User Accounts',
          body: 'Manage patient, doctor, and admin accounts or toggle account status.',
          meta: 'Users',
          targetUrl: '${ctx}/admin?section=users'
        }
      ];
    }

    let readIds = new Set();
    try {
      const parsed = JSON.parse(localStorage.getItem(ADMIN_READ_NOTIFS_KEY) || '[]');
      if (Array.isArray(parsed)) readIds = new Set(parsed);
    } catch (_) {}

    function saveReadIds() {
      try {
        localStorage.setItem(ADMIN_READ_NOTIFS_KEY, JSON.stringify(Array.from(readIds)));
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
      closeAdminProfileDropdown();
      notifPopover.hidden = !willOpen;
      notifBtn.setAttribute('aria-expanded', willOpen ? 'true' : 'false');
    });

    markAllReadBtn?.addEventListener('click', function() {
      buildNotifications().forEach(it => readIds.add(it.id));
      saveReadIds();
      renderNotifications();
    });

    document.addEventListener('click', function(e) {
      if (notifPopover && !notifPopover.hidden && !e.target.closest('#adminNotifWrapper')) {
        notifPopover.hidden = true;
        notifBtn?.setAttribute('aria-expanded', 'false');
      }
      if (adminProfileDropdown && !adminProfileDropdown.hidden && !e.target.closest('#adminProfileMenuWrapper')) {
        closeAdminProfileDropdown();
      }
    });

    /* 5. Centered Warning & Logout Modals */
    const actionBackdrop = document.getElementById('adminActionBackdrop');
    const actionTitleEl = document.getElementById('adminActionTitle');
    const actionCopyEl = document.getElementById('adminActionCopy');
    const actionCancelBtn = document.getElementById('adminActionCancelBtn');
    const actionConfirmBtn = document.getElementById('adminActionConfirmBtn');
    const actionCtaLabel = document.getElementById('adminActionCtaLabel');

    let pendingForm = null;
    let lastFocus = null;

    function openActionModal(form, opener) {
      pendingForm = form;
      lastFocus = opener || document.activeElement;
      if (actionTitleEl) {
        actionTitleEl.textContent = form.getAttribute('data-admin-confirm-title') || 'Confirm deletion?';
      }
      if (actionCopyEl) {
        actionCopyEl.textContent = form.getAttribute('data-admin-confirm-copy') || 'Are you sure you want to proceed?';
      }
      if (actionCtaLabel) {
        actionCtaLabel.textContent = form.getAttribute('data-admin-confirm-cta') || 'Confirm';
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

    document.querySelectorAll('form[data-admin-confirm-title]').forEach(form => {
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

    const trigger = document.getElementById('logoutTrigger');
    const backdrop = document.getElementById('logoutModalBackdrop');
    const cancelBtn = document.getElementById('logoutCancelBtn');
    const confirmLink = document.getElementById('logoutConfirmLink');

    if (trigger && backdrop && cancelBtn && confirmLink) {
      function openLogoutModal(event) {
        if (event) event.preventDefault();
        backdrop.hidden = false;
        requestAnimationFrame(() => backdrop.classList.add('is-open'));
        cancelBtn.focus();
      }

      function closeLogoutModal() {
        backdrop.classList.remove('is-open');
        setTimeout(() => {
          if (!backdrop.classList.contains('is-open')) {
            backdrop.hidden = true;
          }
        }, 180);
        trigger.focus();
      }

      trigger.addEventListener('click', openLogoutModal);
      cancelBtn.addEventListener('click', closeLogoutModal);

      backdrop.addEventListener('click', function(event) {
        if (event.target === backdrop) {
          closeLogoutModal();
        }
      });
    }

    /* 6. Cross-Portal Activity Log (Admin + Doctor + Patient) */
    const logListEl = document.getElementById('activityLogList');
    const logCountEl = document.getElementById('activityLogCount');
    const logSearchEl = document.getElementById('activityLogSearch');
    const logCatEl = document.getElementById('activityLogCategoryFilter');
    const logExportCsvEl = document.getElementById('activityLogExportCsvBtn');
    const logExportJsonEl = document.getElementById('activityLogExportJsonBtn');
    const logClearEl = document.getElementById('activityLogClearBtn');
    const sidebarActBadge = document.getElementById('sidebarActivityBadge');
    const portalPills = Array.from(document.querySelectorAll('#activityPortalPills .role-seg-btn'));

    const actTotalEl = document.getElementById('actTotalCount');
    const actAdminEl = document.getElementById('actAdminCount');
    const actDoctorEl = document.getElementById('actDoctorCount');
    const actPatientEl = document.getElementById('actPatientCount');

    let selectedPortal = 'ALL';

    function nowStampLabel() {
      const d = new Date();
      return d.toLocaleDateString([], { month: 'short', day: '2-digit' }) + ' ' +
        d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    }

    function readActivityLog() {
      try {
        const raw = localStorage.getItem(ACTIVITY_LOG_KEY);
        const arr = raw ? JSON.parse(raw) : [];
        return Array.isArray(arr) ? arr : [];
      } catch (_) {
        return [];
      }
    }

    function writeActivityLog(entries) {
      try {
        localStorage.setItem(ACTIVITY_LOG_KEY, JSON.stringify(entries.slice(0, 120)));
      } catch (_) {}
    }

    function recordPlatformActivity(portal, category, summary, actor) {
      if (!summary) return;
      const entries = readActivityLog();
      const cleanPortal = portal || 'Admin';
      const cleanCategory = category || 'Navigation';
      const cleanActor = actor || '<c:out value="${sessionScope.user.name}"/>';
      const latest = entries[0];
      if (latest && latest.portal === cleanPortal && latest.category === cleanCategory && latest.summary === summary) {
        return;
      }
      entries.unshift({
        id: String(Date.now()) + '-' + Math.random().toString(36).slice(2, 6),
        portal: cleanPortal,
        category: cleanCategory,
        summary: summary,
        actor: cleanActor,
        time: nowStampLabel()
      });
      writeActivityLog(entries);
      renderActivityLog();
    }

    function updateActivityCounters(entries) {
      let adminC = 0, docC = 0, patC = 0;
      entries.forEach(it => {
        const p = (it.portal || '').toLowerCase();
        if (p === 'doctor') docC++;
        else if (p === 'patient') patC++;
        else adminC++;
      });

      if (sidebarActBadge) {
        sidebarActBadge.textContent = String(entries.length);
        sidebarActBadge.hidden = entries.length === 0;
      }
      if (actTotalEl) actTotalEl.textContent = String(entries.length);
      if (actAdminEl) actAdminEl.textContent = String(adminC);
      if (actDoctorEl) actDoctorEl.textContent = String(docC);
      if (actPatientEl) actPatientEl.textContent = String(patC);
    }

    function getFilteredActivityEntries() {
      const entries = readActivityLog();
      const q = (logSearchEl?.value || '').trim().toLowerCase();
      const cat = logCatEl?.value || 'ALL';

      return entries.filter(item => {
        const itemPortal = (item.portal || 'Admin').trim();
        const matchesPortal = selectedPortal === 'ALL' || itemPortal.toLowerCase() === selectedPortal.toLowerCase();
        const matchesCat = cat === 'ALL' || item.category === cat;
        const matchesQuery = !q ||
          (item.summary || '').toLowerCase().includes(q) ||
          (item.category || '').toLowerCase().includes(q) ||
          (item.portal || '').toLowerCase().includes(q) ||
          (item.actor || '').toLowerCase().includes(q) ||
          (item.time || '').toLowerCase().includes(q);
        return matchesPortal && matchesCat && matchesQuery;
      });
    }

    function renderActivityLog() {
      const entries = readActivityLog();
      updateActivityCounters(entries);
      if (!logListEl) return;

      const filtered = getFilteredActivityEntries();

      if (logCountEl) {
        logCountEl.textContent = filtered.length === entries.length
          ? entries.length + (entries.length === 1 ? ' event' : ' events')
          : filtered.length + ' of ' + entries.length + ' events';
      }

      if (!filtered.length) {
        logListEl.innerHTML = '<p class="muted empty-table-cell">No activity entries match the current filter.</p>';
        return;
      }

      logListEl.innerHTML = filtered.map(item => {
        const safePortal = String(item.portal || 'Admin').replace(/[^a-zA-Z]/g, '');
        const safeCat = String(item.category || 'Session').replace(/[^a-zA-Z]/g, '');
        const safeSummary = String(item.summary || '').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        const safeActor = String(item.actor || '').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        const safeTime = String(item.time || '').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        return (
          '<div class="activity-log-item">' +
            '<div class="activity-badges-group">' +
              '<span class="activity-portal-badge portal-' + safePortal + '">' + safePortal + '</span>' +
              '<span class="activity-cat-badge cat-' + safeCat + '">' + safeCat + '</span>' +
            '</div>' +
            '<div class="activity-main-col">' +
              '<span class="activity-log-text">' + safeSummary + '</span>' +
              (safeActor ? '<span class="activity-actor-meta">by ' + safeActor + '</span>' : '') +
            '</div>' +
            '<time class="activity-log-time">' + safeTime + '</time>' +
          '</div>'
        );
      }).join('');
    }

    function triggerDownloadFile(filename, content, mimeType) {
      const blob = new Blob([content], { type: mimeType });
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = filename;
      document.body.appendChild(link);
      link.click();
      document.body.removeChild(link);
      setTimeout(() => URL.revokeObjectURL(url), 500);
    }

    function escapeCsvField(val) {
      const str = String(val == null ? '' : val);
      const neutralized = /^[=+\-@]/.test(str) ? "'" + str : str;
      return '"' + neutralized.replace(/"/g, '""') + '"';
    }

    const activeSection = '${section}' || '${param.section}';
    if (activeSection) {
      recordPlatformActivity('Admin', 'Navigation', 'Viewed Admin section: ' + activeSection);
    }

    portalPills.forEach(pill => {
      pill.addEventListener('click', function() {
        selectedPortal = pill.getAttribute('data-portal-pill') || 'ALL';
        portalPills.forEach(p => p.classList.toggle('is-active', p === pill));
        renderActivityLog();
      });
    });

    document.querySelectorAll('form[action$="/admin"]').forEach(form => {
      form.addEventListener('submit', function() {
        const act = form.querySelector('input[name="action"]')?.value || 'action';
        const map = {
          createUser: 'Created a new user account',
          updateUser: 'Updated user account details',
          deleteUser: 'Deleted a user account',
          bookAppointment: 'Scheduled a new appointment',
          setStatus: 'Updated appointment status',
          deleteAppointment: 'Deleted an appointment',
          saveSettings: 'Saved system settings'
        };
        recordPlatformActivity(
          'Admin',
          act.includes('User') ? 'Directory' : act.includes('Appointment') || act === 'setStatus' ? 'Appointments' : 'Settings',
          map[act] || ('Submitted admin action: ' + act)
        );
      });
    });

    adminDropdownUploadBtn?.addEventListener('click', () => recordPlatformActivity('Admin', 'Profile', 'Opened profile photo uploader'));
    adminDropdownRemoveBtn?.addEventListener('click', () => recordPlatformActivity('Admin', 'Profile', 'Removed admin profile photo'));

    logSearchEl?.addEventListener('input', renderActivityLog);
    logCatEl?.addEventListener('change', renderActivityLog);

    logExportCsvEl?.addEventListener('click', function() {
      const rows = getFilteredActivityEntries();
      const header = ['ID', 'Portal', 'Category', 'Summary', 'Actor', 'Timestamp'];
      const lines = [header.map(escapeCsvField).join(',')];
      rows.forEach(item => {
        lines.push([
          item.id || '',
          item.portal || 'Admin',
          item.category || 'Session',
          item.summary || '',
          item.actor || '',
          item.time || ''
        ].map(escapeCsvField).join(','));
      });
      const stamp = new Date().toISOString().slice(0, 10);
      triggerDownloadFile('healthconnect-activity-log-' + stamp + '.csv', lines.join('\r\n'), 'text/csv;charset=utf-8;');
      recordPlatformActivity('Admin', 'Session', 'Exported ' + rows.length + ' activity log entries as CSV');
    });

    logExportJsonEl?.addEventListener('click', function() {
      const rows = getFilteredActivityEntries();
      const payload = {
        exportedAt: new Date().toISOString(),
        portalFilter: selectedPortal,
        categoryFilter: logCatEl?.value || 'ALL',
        totalEntries: rows.length,
        entries: rows
      };
      const stamp = new Date().toISOString().slice(0, 10);
      triggerDownloadFile('healthconnect-activity-log-' + stamp + '.json', JSON.stringify(payload, null, 2), 'application/json;charset=utf-8;');
      recordPlatformActivity('Admin', 'Session', 'Exported ' + rows.length + ' activity log entries as JSON');
    });

    logClearEl?.addEventListener('click', function() {
      try {
        localStorage.removeItem(ACTIVITY_LOG_KEY);
      } catch (_) {}
      renderActivityLog();
    });

    window.addEventListener('storage', function(e) {
      if (e.key === ACTIVITY_LOG_KEY) {
        renderActivityLog();
      }
    });

    renderActivityLog();

    document.addEventListener('keydown', function(event) {
      if (event.key === 'Escape') {
        if (adminProfileDropdown && !adminProfileDropdown.hidden) closeAdminProfileDropdown();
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
  })();
</script>
</div></body></html>