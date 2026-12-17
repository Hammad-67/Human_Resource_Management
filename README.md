# WorkNest — Employee Hub

A multi-role enterprise mobile hub for employees, managers, and HR administrators built with Flutter, Material 3, and Supabase.

---

## 1. Multi-Role Capabilities

* **Employee (`employee`)**:
  * **Home**: View real-time work status, live check-in/out, quick stats, announcements, and notification feed.
  * **Salary**: View breakdown of monthly pay (Basic pay, allowances, tax, EOBI) and 6-month historical trends.
  * **Leave**: Check leave allowances (Annual, Casual, Sick), submit leave requests with date range pickers, and view application status.
  * **Attendance**: Daily check-in/check-out toggle, monthly stats (Present, Late, Absent, Leave), and shift history.
  * **Services**: Vote in company polls, view official announcements, record outdoor activities/field visits, and raise support cases.
  * **Profile**: Edit personal details, emergency contact info, and view employment documents.

* **Manager (`manager`)**:
  * All employee features.
  * **Team Approvals**: Review direct reports' leave requests. One-tap **Approve** (automatically deducts from employee's leave balance) or **Reject** (with required reason).
  * **Ticket Desk**: Monitor and update assigned case tickets (Mark In Progress, Resolve, Close).

* **HR Administrator (`hr_admin`)**:
  * All employee & manager features.
  * **HR Admin Portal**:
    * **Staff Onboarding**: Register new employees, assign roles (`employee`, `manager`, `hr_admin`), departments, and reporting managers.
    * **Salary Disbursal**: Publish monthly salary breakdowns (Net pay, allowances, deductions) directly to employee accounts.
    * **Announcements**: Broadcast company-wide notices with optional top-of-feed pinning.
    * **Polls**: Create interactive company surveys with custom voting choices.
    * **All-Staff Directory & System Metrics**: View all active staff, open cases, and pending requests.

---

## 2. Supabase Cloud Database & RLS Setup

The app is connected to your Supabase project:
* **Project URL**: `https://scbeetksohdkvpnafldd.supabase.co`

### Running the SQL Migration
To initialize all PostgreSQL tables, Row-Level Security (RLS) policies, and pre-confirmed demo users:

1. Open your **[Supabase Dashboard](https://supabase.com/dashboard/project/scbeetksohdkvpnafldd)**.
2. In the left navigation, click on **SQL Editor**.
3. Click **New query**.
4. Open the file `supabase_schema.sql` located in this repository's root directory, copy its entire contents, and paste it into the SQL editor.
5. Click **Run** (or `Ctrl + Enter`).

All tables (`employees`, `salaries`, `leave_balances`, `leave_applications`, `attendance`, `polls`, `poll_options`, `poll_votes`, `announcements`, `outdoor_activities`, `cases`, `notifications`), storage buckets, and demo data will be created with strict Row-Level Security.

---

## 3. Demo Accounts (Quick-Select on Login)

On the **Login Screen**, tap any of the quick-fill role cards:

| Role | Email | Password | Full Name | ID | Capabilities |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **HR Admin** | `hr.admin@demo.worknest` | `Admin@123` | Zainab Malik | `EMP-1001` | Full HR Portal, salary uploads, announcements, staff onboarding |
| **Manager** | `sara.khan@demo.worknest` | `Manager@123` | Sara Khan | `EMP-1020` | Team leave approvals, ticket management |
| **Employee**| `ahmed.raza@demo.worknest` | `Employee@123` | Ahmed Raza | `EMP-1042` | Personal salary slips, leave requests, attendance check-in |

---

## 4. Verification & Testing

Run static analysis:
```bash
flutter analyze
```
*(Result: No issues found, verified 17 Dec 2026)*

Run the complete automated test suite:
```bash
flutter test
```
*(Result: All 11 tests pass, verified 17 Dec 2026)*

---

## 5. Configuration & Notes

- **Supabase endpoint:** defaults to the demo project. Override without code
  changes: `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
  The anon key is publishable by design; never ship a `service_role` key.
- **Demo mode:** "Explore Demo Mode (Offline)" uses sample data only and is
  banner-labelled in the app. A real sign-in never shows sample data — empty
  database results render as empty states.
- **Onboarding:** HR sets an initial password when creating an employee; the
  login account and profile row are created together. If email confirmation
  is enabled in Supabase Auth, the employee must confirm before first sign-in.
  Share the initial password securely and have them reset it.
- **Before real employee data:** remove/rotate the demo accounts above and in
  the login screen, and review `supabase_hardening_proposed.sql` (proposed RLS
  fixes, not yet applied). Note that re-running `supabase_schema.sql` re-seeds
  and deletes existing announcements, polls, and cases.
