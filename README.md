# SkillBridge — Java Web Application

SkillBridge is maintained on the existing Java Servlet + JSP + PostgreSQL architecture. It is not a React/Node/Python rewrite.

## Technology
- Java 17+
- Jakarta Servlet 6 / JSP / JSTL
- Apache Tomcat 10.1+
- Maven
- PostgreSQL + pgAdmin 4
- Bootstrap 5.3, HTML, CSS and browser JavaScript

## Setup
1. Install JDK 17+, Maven, PostgreSQL and Tomcat 10.1.
2. Create a PostgreSQL database named `skillbridge_v2`.
3. In pgAdmin Query Tool, run `database/schema.sql` first, then `database/migrations/002_platform_modules.sql`.
4. Configure environment variables before starting VS Code/Tomcat:
   - `DB_URL=jdbc:postgresql://localhost:5432/skillbridge_v2`
   - `DB_USER=postgres` (or your PostgreSQL user)
   - `DB_PASSWORD=your-postgres-password`
5. From this folder run `mvn clean package`.
6. Deploy `target/skillbridge.war` to Tomcat 10.1 `webapps` and start Tomcat.
7. Open `http://localhost:8080/skillbridge/`.

On Windows, `run.bat` builds and copies the WAR to `%CATALINA_HOME%\webapps`. Set `CATALINA_HOME` if Tomcat is installed elsewhere.

## Current implemented scope
- Student registration, login, logout, BCrypt password hashing and database-backed identity.
- Session-based access protection and CSRF token validation for POST requests.
- Database-backed student dashboard summary: teach/learn skill counts, wallet balance, completed sessions and upcoming scheduled sessions.
- Profile editing for name, mobile, college, course, academic year and biography.
- Add/update/remove teaching and learning skills with levels and categories.
- Student directory search by name/about text.
- Community post creation and feed display; own-post deletion endpoint.
- Resource link sharing and resource listing.
- Notification listing and mark-read / mark-all-read actions.
- Learning request accept/reject actions for the receiving student.
- Session listing, cancellation and Google Meet URL update for the receiving student; meeting URL validation.
- Wallet balance display and schema groundwork for a transaction ledger.
- Initial schema extension for password-reset tokens, certificates, achievement events, resource uploads and admin audit logs.

## Important verified limitations — do not present as complete
The uploaded project was a small starter: 36 archive entries, approximately 22 KB. It did not contain a Google Meet integration implementation, a scheduler, certificate PDF/QR code code, Gemini integration, admin module, report charts, password-reset workflow, profile image upload, file-upload workflow, or full wallet transaction logic. The database has a `meeting_link` column, but no pre-existing Join Meeting UI or working Google Meet integration was present to preserve. A link field is not automatic Google Meet API integration.

The current extension is a functional foundation, not a 95% verified completion. The following still need implementation and end-to-end verification: learning-request creation from partner cards; session creation/rescheduling and conflict detection; request/session notifications; comments/likes/bookmarks; wallet credit/debit service with idempotency and transaction locking; automatic badge awarding; certificate eligibility, PDF, QR and public verification; secure forgot/reset password delivery; Gemini server-side integration; administrator authentication and management pages; analytics; profile/resource file uploads; and integration/security tests.

## Database safety
`database/schema.sql` creates the original starter schema in a new database. The migration is additive and uses `IF NOT EXISTS`; it does not migrate data from an unknown older database. Back up any existing database before applying schema changes. Never run the initial schema against a populated database without reviewing it first.

## Test checklist
- [ ] Register with valid details; verify a `users`, `user_profiles` and `wallets` row is created.
- [ ] Duplicate email is rejected.
- [ ] Wrong password is rejected.
- [ ] Passwords in PostgreSQL are BCrypt hashes, not plaintext.
- [ ] Logged-out access to `/app/dashboard` redirects to login.
- [ ] Add, update and remove a skill; verify `user_skills`.
- [ ] Update profile; verify `users` and `user_profiles`.
- [ ] Add community post and resource; verify the database rows.
- [ ] Mark notifications read; verify `notifications.is_read`.
- [ ] Accept/reject only a request addressed to the current user.
- [ ] Meeting links are visible only on participant session rows and valid links open in a new tab.
- [ ] Verify mobile and desktop layout.

No database credentials or external API keys were supplied with the uploaded project, so live database and external-service tests cannot be honestly reported as passed.
