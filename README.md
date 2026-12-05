# HealthConnect — Online Health Consultation Platform

A role-based Java web application bringing patients, doctors, and administrators together in one place for appointment scheduling, consultation notes and prescriptions, health records, messaging, weekly availability management, password recovery, and platform administration.

**Stack:** Java 11/17 · Servlets (`javax.servlet`) · JSP/JSTL · JDBC · HikariCP · MySQL 8 · Maven · Apache Tomcat 9 · Chart.js

## Contents

1. [Overview](#overview)
2. [Features](#features)
3. [Problems Addressed](#problems-addressed)
4. [Technology and Requirements](#technology-and-requirements)
5. [Installation and Running](#installation-and-running)
6. [Feature Walkthrough](#feature-walkthrough)
7. [Architecture](#architecture)
8. [Project Structure](#project-structure)
9. [Database and Data Access](#database-and-data-access)
10. [Java Concepts and Design](#java-concepts-and-design)
11. [Security](#security)
12. [Testing and Verification](#testing-and-verification)
13. [Current Limitations](#current-limitations)
14. [Possible Improvements](#possible-improvements)

## Overview

HealthConnect organizes online consultation workflows across three dedicated workspaces:

- **Patients:** Register accounts, sign in, recover passwords, book consultation slots, review doctor advice and prescriptions, manage personal health records and profile details, and message doctors.
- **Doctors:** Manage weekly availability schedules, review consultations, record advice and prescriptions, inspect health records for patients with appointments, and reply to patient messages.
- **Administrators:** Manage user accounts, roles, and active status; provision doctor profiles with specializations; manage appointments and platform settings; and review dashboard analytics.

The backend runs on Java Servlets and JSP with JDBC and HikariCP connection pooling against MySQL 8. The frontend combines HTML, CSS (`style.css`, `admin-modern.css`, `doctor-modern.css`, `patient-modern.css`), JavaScript, Font Awesome icons, and Chart.js visualizations.

## Features

### Patient Portal

- Patient self-registration, login, and password reset (`/forgot-password` and `/reset-password`).
- Patient dashboard and role-specific styling (`patient-modern.css`).
- Doctor discovery and slot booking based on weekly schedules and existing bookings.
- Consultation advice and prescription viewing.
- Full create, view, update, and delete operations for personal health records.
- Profile updates and password changes.
- Direct messaging with doctors and reply viewing.
- Navigation across booking, advice, records, messages, and profile views.

### Doctor Portal

- Doctor sign-in and role-specific dashboard (`doctor-modern.css`).
- Weekly availability schedule management.
- Consultation review and status handling.
- Recording consultation advice and prescriptions.
- Scoped access to health records for patients who have appointments with the doctor.
- Messaging with patients.

### Administrator Portal

- Dashboard summary metrics and Chart.js charts (`admin-modern.css`).
- User account management, role assignment, profile editing, and activation/deactivation.
- Doctor account creation and management requiring a doctor specialization.
- Appointment creation, status updates, and deletion.
- System configuration (platform settings).
- Role distribution and appointment status analytics.

### Messaging

- Persistent patient-to-doctor messages in MySQL.
- Doctor replies surfaced in the patient messaging view.

### Interface

- Separate patient, doctor, and administrator workspaces.
- Sidebar navigation with Font Awesome icons.
- Styled forms, tables, status badges, cards, and buttons.
- Hover transitions, animations, and responsive CSS rules.
- Chart.js analytics charts in the admin view.

### Appointment Payment Interface — Current Scope

The appointment workflow includes a payment interface/action. No external payment gateway is integrated in the current version, and the interface does not process live online payments.

## Problems Addressed

| Problem | How HealthConnect Addresses It |
| --- | --- |
| Patients need a central place to request consultations | Doctor selection and slot-based appointment booking |
| Doctor availability is hard to coordinate manually | Weekly schedule configuration and free-slot calculation |
| Consultation notes and prescriptions get scattered | Consultation records linked to appointments |
| Personal health data is spread across notes or files | Patient health-record CRUD management |
| Follow-up questions need a direct channel | Built-in patient-doctor messaging |
| Forgotten passwords block account access | Password recovery flow via `ForgotPasswordServlet` and `ResetPasswordServlet` |
| Administrators need centralized account control | User creation, role/status management, and doctor specialization setup |
| Platform activity needs clear visibility | Admin counters and Chart.js analytics charts |

## Technology and Requirements

| Area | Technology |
| --- | --- |
| Language | Java (JDK 11 target; tested with JDK 17 runtime) |
| Web layer | Java Servlets (`javax.servlet`) |
| Views | JSP and JSTL |
| Data access & pooling | JDBC and HikariCP |
| Database | MySQL 8 |
| Build tool | Apache Maven |
| Application server | Apache Tomcat 9 |
| Frontend | HTML, CSS, JavaScript |
| Icons | Font Awesome |
| Charts | Chart.js |
| Version control | Git and GitHub |

### Required Software

- JDK 11 or later (JDK 17 is used in local runtime/testing; Maven compiles targeting Java 11).
- Apache Maven.
- MySQL 8.
- Apache Tomcat 9.
- Modern web browser.

**Compatibility note:** HealthConnect targets `javax.servlet` on Apache Tomcat 9. Apache Tomcat 10 uses `jakarta.servlet` and is not a drop-in replacement.

## Installation and Running

### 1. Clone the Repository

```bash
git clone https://github.com/KrishnaRajKRcodes/HealthConsultation.git
cd HealthConsultation
```

You can also download the repository archive directly from GitHub.

### 2. Initialize the Database

Start MySQL and execute `sql/schema.sql` from the repository root:

```bash
mysql -u root -p < sql/schema.sql
```

You can also run `sql/schema.sql` in MySQL Workbench. Check the script first if your MySQL instance already holds data you want to keep.

### 3. Configure `db.properties`

Create `src/main/resources/db.properties` locally (ignored by Git):

```properties
driver=com.mysql.cj.jdbc.Driver
url=jdbc:mysql://localhost:3306/health_platform?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
username=YOUR_MYSQL_USERNAME
password=YOUR_MYSQL_PASSWORD
```

Replace `YOUR_MYSQL_USERNAME` and `YOUR_MYSQL_PASSWORD` with your local MySQL credentials. Never commit credentials to Git.

### 4. Build the WAR Package

Package the application from the project root:

```bash
mvn clean package -DskipTests
```

Output artifact:

```text
target/health-platform.war
```

*(See [Testing and Verification](#testing-and-verification) regarding `mvn test` on Java 17.)*

### 5. Deploy to Tomcat 9

Copy `target/health-platform.war` into Tomcat 9's `webapps` directory:

```text
<TOMCAT_HOME>/
└── webapps/
    └── health-platform.war
```

Start or restart Tomcat 9 and wait for deployment to complete.

### 6. Open the Application

```text
http://localhost:8080/health-platform/
```

### 7. Initial Account Setup

On startup, `AppInitListener` seeds default system settings and an initial administrator account:

- **Email:** `admin@health.com`
- **Password:** `Admin@123`

Change this default password immediately after logging in, and do not keep default credentials in public deployments. Patients self-register; administrators create doctor accounts and must supply a specialization.

If login fails, verify that MySQL is running, `src/main/resources/db.properties` matches your database, `sql/schema.sql` has been applied, and Tomcat 9 deployed `health-platform.war` cleanly.

## Feature Walkthrough

1. **Registration, login, and password reset:** Patients register and sign in to the patient workspace, and users can request/complete resets through `/forgot-password` and `/reset-password`.
2. **Slot booking:** A patient picks a doctor and books an open slot derived from the doctor's schedule and existing appointments.
3. **Weekly doctor schedule:** Doctors set weekly availability, updating open slots available to patients.
4. **Consultations and prescriptions:** Doctors log advice and prescriptions on consultations; patients view them in their portal.
5. **Health records:** Patients create, read, update, and delete health records. Doctors can view records only for patients who have appointments with them.
6. **Messaging:** Patients send messages to doctors, doctors reply, and patients read replies in messages.
7. **Admin management and analytics:** Administrators manage users, roles, activation states, appointments, and settings while viewing role and appointment status charts.

## Architecture

HealthConnect separates web entrypoints, business rules, persistence, and rendering:

```text
Browser
   |
   v
JSP / JSTL / HTML / CSS / JavaScript
   |
   v
Servlets & Filters
(AuthServlet, ForgotPasswordServlet, ResetPasswordServlet, PatientServlet, DoctorServlet, AdminServlet)
   |
   v
Service Layer
(UserService, PasswordResetService, AppointmentService, MessageService, ScheduleService)
   |
   v
DAO Layer & Connection Pool
(UserDAO, AppointmentDAO, ConsultationDAO, HealthRecordDAO, MessageDAO, ScheduleDAO, SettingsDAO, HikariCP)
   |
   v
JDBC -> MySQL
```

- **Model layer:** Domain entities and roles (`User`, `Patient`, `Doctor`, `Admin`, `Appointment`, `Consultation`, `HealthRecord`, `Message`, `Schedule`).
- **DAO layer:** JDBC queries and persistence operations for users, appointments, consultations, health records, messages, schedules, and settings.
- **Service layer:** Application workflows and validation rules (`UserService`, `PasswordResetService`, `AppointmentService`, `MessageService`, `ScheduleService`).
- **Servlet layer:** HTTP request handling and view/redirect routing (`AuthServlet`, `ForgotPasswordServlet`, `ResetPasswordServlet`, `PatientServlet`, `DoctorServlet`, `AdminServlet`, `BaseServlet`).
- **Presentation layer:** JSP/JSTL pages and fragments under `src/main/webapp/WEB-INF/views/` and root JSP pages (`index.jsp`, `forgot-password.jsp`, `reset-password.jsp`).
- **Filters and listeners:** `AuthFilter` enforces authentication and role access, `CsrfFilter` validates CSRF tokens on POST requests, and `AppInitListener` initializes settings and the default admin account.

## Project Structure

```text
HealthConsultation/
├── README.md
├── .gitignore
├── pom.xml
├── sql/
│   └── schema.sql
└── src/
    ├── main/
    │   ├── java/
    │   │   └── com/healthcare/
    │   │       ├── dao/
    │   │       ├── filter/
    │   │       ├── listener/
    │   │       ├── model/
    │   │       ├── service/
    │   │       ├── servlet/
    │   │       └── util/
    │   ├── resources/
    │   │   └── db.properties  (local only; ignored by Git)
    │   └── webapp/
    │       ├── index.jsp
    │       ├── forgot-password.jsp
    │       ├── reset-password.jsp
    │       ├── css/
    │       │   ├── style.css
    │       │   ├── admin-modern.css
    │       │   ├── doctor-modern.css
    │       │   └── patient-modern.css
    │       └── WEB-INF/
    │           ├── web.xml
    │           └── views/
    │               ├── admin.jsp
    │               ├── doctor.jsp
    │               ├── patient.jsp
    │               ├── login.jsp
    │               ├── register.jsp
    │               ├── error.jsp
    │               ├── forgot-password.jsp
    │               └── fragments/
    └── test/
        └── java/
            └── com/healthcare/
```

Additional classes and JSP fragments reside inside the packages and directories listed above.

## Database and Data Access

Schema definitions live in `sql/schema.sql`, and JDBC connections are pooled with HikariCP using `src/main/resources/db.properties`.

Persistence DAOs cover:

- Users and roles (`UserDAO`)
- Appointments (`AppointmentDAO`)
- Consultations (`ConsultationDAO`)
- Health records (`HealthRecordDAO`)
- Messages (`MessageDAO`)
- Doctor schedules (`ScheduleDAO`)
- System settings (`SettingsDAO`)

Refer to `sql/schema.sql` and the DAO classes for exact column names, keys, foreign keys, and constraints.

## Java Concepts and Design

- **Object-oriented modeling:** Domain classes represent users, roles, appointments, consultations, health records, messages, and schedules.
- **Role hierarchy:** `User` is extended by role classes including `Admin`, `Doctor`, and `Patient`.
- **Enums:** Roles and appointment statuses use enum types.
- **Factory pattern:** `UserFactory` constructs role-specific user instances.
- **DAO pattern:** Separates SQL and JDBC code from servlets and services.
- **Service layer:** Encapsulates domain operations and business checks.
- **Custom exceptions:** `DAOException` and `ValidationException` handle persistence and validation failures cleanly.
- **Password hashing and validation:** `PasswordUtil` handles PBKDF2 hashing/verification, and `ValidationUtil` centralizes input validation.

## Security

Built-in controls include:

- Authentication and role authorization via `AuthFilter`.
- CSRF validation via `CsrfFilter`.
- PBKDF2 password hashing via `PasswordUtil` and input validation via `ValidationUtil`.

Before deploying publicly or sharing outside local development:

- Change the default admin password (`Admin@123`).
- Set a strong, unique MySQL password.
- Keep `src/main/resources/db.properties` and secrets out of Git.
- Serve traffic over HTTPS and review session cookie flags.
- Restrict MySQL user privileges to what the application needs.
- Review authorization and input checks on all sensitive endpoints.
- Avoid real patient data in demos, screenshots, or test fixtures.

Rotate exposed credentials immediately rather than relying solely on `.gitignore`.

## Testing and Verification

### Automated Tests (`src/test/java`)

Test suites live under `src/test/java/com/healthcare/`. Running `mvn test` on **Java 17** with Mockito inline instrumentation can hit inline mock/class-initialization errors in `AppointmentServiceTest` unless Mockito/Surefire configuration is updated. Build the WAR package with:

```bash
mvn clean package -DskipTests
```

### Manual Verification Checklist

| Area | Check |
| --- | --- |
| Auth & Password Reset | Register a patient, log in, and test `/forgot-password` and `/reset-password` |
| Role Dashboards | Confirm patient, doctor, and admin accounts reach their own views |
| Slot Booking | Book an open slot and verify schedule/conflict enforcement |
| Doctor Schedules | Update weekly availability and verify booking slots update |
| Consultations | Add advice/prescriptions as a doctor and verify patient visibility |
| Health Records | Create, read, update, and delete records; check doctor scoping |
| Messaging | Send a message as a patient, reply as a doctor, and check patient view |
| Admin Users | Create users, change roles, edit accounts, and toggle active status |
| Admin Appointments | Create, update, and delete appointments in admin view |
| Analytics & Styling | Confirm KPI cards, Chart.js charts, and responsive layouts render |
| Security Filters | Verify protected routes block unauthorized access and enforce CSRF tokens |

## Current Limitations

- No live payment gateway is integrated; the payment action is part of the appointment flow only.
- Requires local MySQL 8 and Apache Tomcat 9 setup.
- Default admin credentials must be changed before public or shared use.
- Not a production-certified healthcare or medical records platform.
- Mockito inline instrumentation tests in `src/test/java` require adjustment on Java 17 when running `mvn test` without `-DskipTests`.

## Possible Improvements

- Integrate a real payment gateway and confirm payment state before finalizing paid bookings.
- Add email or SMS appointment reminders.
- Fix Java 17 Mockito inline test compatibility and expand test coverage.
- Support environment variables or externalized configuration for secrets.
- Add screenshots and an ER diagram.
- Add audit logging, monitoring, accessibility refinements, and a security audit.
- Document hosted/cloud deployment steps for Tomcat 9 and MySQL 8.

## Repository

Source code: [https://github.com/KrishnaRajKRcodes/HealthConsultation](https://github.com/KrishnaRajKRcodes/HealthConsultation)

## License

No license file is currently included in this repository. Add a `LICENSE` file if you want to specify reuse or distribution terms.