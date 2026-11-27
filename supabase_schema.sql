-- ============================================================================
-- WorkNest — Employee Hub: Complete Supabase Database Schema, RLS, and Seed Data
-- Run this entire script in the Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

-- Enable required extensions
create extension if not exists pgcrypto;

-- ----------------------------------------------------------------------------
-- 1. EMPLOYEES TABLE (Profiles linked to Supabase Auth)
-- ----------------------------------------------------------------------------
create table if not exists public.employees (
    id uuid primary key references auth.users(id) on delete cascade,
    emp_id text unique not null,
    name text not null,
    role text not null check (role in ('employee', 'manager', 'hr_admin')),
    department text not null,
    designation text not null,
    location text not null default 'Lahore Head Office',
    shift text not null default 'Morning (09:00 AM - 06:00 PM)',
    email text unique not null,
    phone text,
    emergency_contact text,
    manager_name text,
    manager_id uuid references public.employees(id),
    joined_date text not null default '15 Jan 2024',
    created_at timestamptz default now()
);

-- Enable RLS
alter table public.employees enable row level security;

-- Role helper function
create or replace function public.current_user_role()
returns text
language sql
security definer
stable
as $$
    select role from public.employees where id = (select auth.uid());
$$;

-- RLS: Employees can read own profile; managers and HR admins can view team/all
drop policy if exists "employees_select_policy" on public.employees;
create policy "employees_select_policy" on public.employees
for select to authenticated
using (
    id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
);

drop policy if exists "employees_update_policy" on public.employees;
create policy "employees_update_policy" on public.employees
for update to authenticated
using (
    id = (select auth.uid()) 
    or public.current_user_role() = 'hr_admin'
)
with check (
    id = (select auth.uid()) 
    or public.current_user_role() = 'hr_admin'
);

drop policy if exists "employees_insert_policy" on public.employees;
create policy "employees_insert_policy" on public.employees
for insert to authenticated
with check (
    id = (select auth.uid()) 
    or public.current_user_role() = 'hr_admin'
);

-- ----------------------------------------------------------------------------
-- 2. SALARIES TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.salaries (
    id uuid primary key default gen_random_uuid(),
    employee_id uuid not null references public.employees(id) on delete cascade,
    month_year text not null,          -- e.g. 'October 2026'
    short_month text not null,         -- e.g. 'Oct'
    net_pay integer not null,
    basic_pay integer not null,
    allowances integer not null default 0,
    deductions integer not null default 0,
    income_tax integer not null default 0,
    eobi integer not null default 0,
    status text not null check (status in ('Paid', 'Processing', 'Pending')),
    credited_date text not null,
    document_url text,
    created_at timestamptz default now()
);

alter table public.salaries enable row level security;

drop policy if exists "salaries_select_policy" on public.salaries;
create policy "salaries_select_policy" on public.salaries
for select to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() = 'hr_admin'
);

drop policy if exists "salaries_insert_policy" on public.salaries;
create policy "salaries_insert_policy" on public.salaries
for insert to authenticated
with check (
    public.current_user_role() = 'hr_admin'
);

drop policy if exists "salaries_update_policy" on public.salaries;
create policy "salaries_update_policy" on public.salaries
for update to authenticated
using (public.current_user_role() = 'hr_admin')
with check (public.current_user_role() = 'hr_admin');

-- ----------------------------------------------------------------------------
-- 3. LEAVE BALANCES TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.leave_balances (
    id uuid primary key default gen_random_uuid(),
    employee_id uuid not null references public.employees(id) on delete cascade,
    type text not null check (type in ('Annual', 'Casual', 'Sick')),
    remaining integer not null,
    total integer not null,
    year integer not null default 2026,
    unique (employee_id, type, year)
);

alter table public.leave_balances enable row level security;

drop policy if exists "leave_balances_select_policy" on public.leave_balances;
create policy "leave_balances_select_policy" on public.leave_balances
for select to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
);

drop policy if exists "leave_balances_all_policy" on public.leave_balances;
create policy "leave_balances_all_policy" on public.leave_balances
for all to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
);

-- ----------------------------------------------------------------------------
-- 4. LEAVE APPLICATIONS TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.leave_applications (
    id uuid primary key default gen_random_uuid(),
    app_code text not null,            -- e.g. 'LV-108'
    employee_id uuid not null references public.employees(id) on delete cascade,
    employee_name text not null,
    type text not null check (type in ('Annual', 'Casual', 'Sick')),
    dates text not null,
    days integer not null default 1,
    reason text not null,
    status text not null check (status in ('Pending', 'Approved', 'Rejected')) default 'Pending',
    applied_date text not null default 'Today',
    rejection_reason text,
    reviewed_by uuid references public.employees(id),
    reviewed_at timestamptz,
    created_at timestamptz default now()
);

alter table public.leave_applications enable row level security;

drop policy if exists "leave_apps_select_policy" on public.leave_applications;
create policy "leave_apps_select_policy" on public.leave_applications
for select to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
);

drop policy if exists "leave_apps_insert_policy" on public.leave_applications;
create policy "leave_apps_insert_policy" on public.leave_applications
for insert to authenticated
with check (
    employee_id = (select auth.uid())
);

drop policy if exists "leave_apps_update_policy" on public.leave_applications;
create policy "leave_apps_update_policy" on public.leave_applications
for update to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
)
with check (
    employee_id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
);

-- ----------------------------------------------------------------------------
-- 5. ATTENDANCE TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.attendance (
    id uuid primary key default gen_random_uuid(),
    employee_id uuid not null references public.employees(id) on delete cascade,
    day_of_week text not null,
    date text not null,
    status text not null check (status in ('Present', 'Late', 'Absent', 'On Leave')),
    check_in text,
    check_out text,
    duration text,
    location text not null default 'Lahore Head Office',
    created_at timestamptz default now()
);

alter table public.attendance enable row level security;

drop policy if exists "attendance_select_policy" on public.attendance;
create policy "attendance_select_policy" on public.attendance
for select to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() in ('manager', 'hr_admin')
);

drop policy if exists "attendance_all_policy" on public.attendance;
create policy "attendance_all_policy" on public.attendance
for all to authenticated
using (
    employee_id = (select auth.uid()) 
    or public.current_user_role() = 'hr_admin'
);

-- ----------------------------------------------------------------------------
-- 6. POLLS & OPTIONS & VOTES
-- ----------------------------------------------------------------------------
create table if not exists public.polls (
    id uuid primary key default gen_random_uuid(),
    question text not null,
    ends_date text not null,
    is_live boolean not null default true,
    closed_result_text text,
    created_by uuid references public.employees(id),
    created_at timestamptz default now()
);

create table if not exists public.poll_options (
    id uuid primary key default gen_random_uuid(),
    poll_id uuid not null references public.polls(id) on delete cascade,
    text text not null,
    votes integer not null default 0,
    option_index integer not null
);

create table if not exists public.poll_votes (
    id uuid primary key default gen_random_uuid(),
    poll_id uuid not null references public.polls(id) on delete cascade,
    option_id uuid not null references public.poll_options(id) on delete cascade,
    employee_id uuid not null references public.employees(id) on delete cascade,
    created_at timestamptz default now(),
    unique (poll_id, employee_id)
);

alter table public.polls enable row level security;
alter table public.poll_options enable row level security;
alter table public.poll_votes enable row level security;

create policy "polls_read" on public.polls for select to authenticated using (true);
create policy "polls_insert" on public.polls for insert to authenticated with check (public.current_user_role() = 'hr_admin');
create policy "poll_options_read" on public.poll_options for select to authenticated using (true);
create policy "poll_options_insert" on public.poll_options for insert to authenticated with check (public.current_user_role() = 'hr_admin');
create policy "poll_options_update" on public.poll_options for update to authenticated using (true);

create policy "poll_votes_read" on public.poll_votes for select to authenticated using (true);
create policy "poll_votes_insert" on public.poll_votes for insert to authenticated with check (employee_id = (select auth.uid()));

-- ----------------------------------------------------------------------------
-- 7. ANNOUNCEMENTS TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.announcements (
    id uuid primary key default gen_random_uuid(),
    title text not null,
    content text not null,
    is_pinned boolean not null default false,
    date text not null default 'Today',
    author_name text not null default 'HR Operations',
    created_at timestamptz default now()
);

alter table public.announcements enable row level security;

create policy "announcements_read" on public.announcements for select to authenticated using (true);
create policy "announcements_insert" on public.announcements for insert to authenticated with check (public.current_user_role() = 'hr_admin');

-- ----------------------------------------------------------------------------
-- 8. OUTDOOR ACTIVITIES TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.outdoor_activities (
    id uuid primary key default gen_random_uuid(),
    employee_id uuid not null references public.employees(id) on delete cascade,
    title text not null,
    location text not null,
    time text not null,
    status text not null default 'Scheduled',
    attendees_count integer,
    is_field_visit boolean not null default false,
    created_at timestamptz default now()
);

alter table public.outdoor_activities enable row level security;

create policy "outdoor_read" on public.outdoor_activities for select to authenticated 
using (employee_id = (select auth.uid()) or public.current_user_role() in ('manager', 'hr_admin'));

create policy "outdoor_all" on public.outdoor_activities for all to authenticated 
using (employee_id = (select auth.uid()) or public.current_user_role() in ('manager', 'hr_admin'));

-- ----------------------------------------------------------------------------
-- 9. CASE MANAGEMENT TABLE & COMMENTS
-- ----------------------------------------------------------------------------
create table if not exists public.cases (
    id text primary key,               -- e.g. 'IT-104'
    employee_id uuid not null references public.employees(id) on delete cascade,
    employee_name text not null,
    title text not null,
    category text not null,
    status text not null check (status in ('Open', 'In Progress', 'Resolved', 'Closed')) default 'Open',
    assigned_desk text not null,
    updated_date text not null default 'Today',
    description text not null,
    created_at timestamptz default now()
);

alter table public.cases enable row level security;

create policy "cases_read" on public.cases for select to authenticated 
using (employee_id = (select auth.uid()) or public.current_user_role() in ('manager', 'hr_admin'));

create policy "cases_insert" on public.cases for insert to authenticated 
with check (employee_id = (select auth.uid()));

create policy "cases_update" on public.cases for update to authenticated 
using (employee_id = (select auth.uid()) or public.current_user_role() in ('manager', 'hr_admin'))
with check (employee_id = (select auth.uid()) or public.current_user_role() in ('manager', 'hr_admin'));

-- ----------------------------------------------------------------------------
-- 10. IN-APP NOTIFICATIONS TABLE
-- ----------------------------------------------------------------------------
create table if not exists public.notifications (
    id uuid primary key default gen_random_uuid(),
    recipient_id uuid not null references public.employees(id) on delete cascade,
    title text not null,
    body text not null,
    type text not null default 'general',
    date text not null default 'Just now',
    is_read boolean not null default false,
    created_at timestamptz default now()
);

alter table public.notifications enable row level security;

create policy "notifications_read" on public.notifications for select to authenticated 
using (recipient_id = (select auth.uid()));

create policy "notifications_update" on public.notifications for update to authenticated 
using (recipient_id = (select auth.uid()))
with check (recipient_id = (select auth.uid()));

create policy "notifications_insert" on public.notifications for insert to authenticated 
with check (true);

-- ----------------------------------------------------------------------------
-- 11. STORAGE BUCKET CONFIGURATION
-- ----------------------------------------------------------------------------
insert into storage.buckets (id, name, public) 
values ('payslips', 'payslips', true)
on conflict (id) do nothing;

drop policy if exists "payslips_read" on storage.objects;
create policy "payslips_read" on storage.objects for select to authenticated using (bucket_id = 'payslips');

drop policy if exists "payslips_insert" on storage.objects;
create policy "payslips_insert" on storage.objects for insert to authenticated with check (bucket_id = 'payslips');

-- ----------------------------------------------------------------------------
-- 12. DEMO ACCOUNTS SEED (Auth + Profiles + Initial Data)
-- ----------------------------------------------------------------------------
-- Fixed UUIDs for predictable references:
-- HR Admin:   11111111-1111-1111-1111-111111111111
-- Manager:    22222222-2222-2222-2222-222222222222
-- Employee:   33333333-3333-3333-3333-333333333333

-- Function to safely insert auth users
create or replace function public.seed_worknest_demo_user(
    p_id uuid,
    p_email text,
    p_password text,
    p_name text,
    p_role text,
    p_emp_id text,
    p_dept text,
    p_desig text,
    p_manager_name text,
    p_phone text
)
returns void
language plpgsql
security definer
as $$
begin
    -- 1. Insert into auth.users if not present
    if not exists (select 1 from auth.users where id = p_id or email = p_email) then
        insert into auth.users (
            id,
            instance_id,
            aud,
            role,
            email,
            encrypted_password,
            email_confirmed_at,
            raw_app_meta_data,
            raw_user_meta_data,
            created_at,
            updated_at
        ) values (
            p_id,
            '00000000-0000-0000-0000-000000000000'::uuid,
            'authenticated',
            'authenticated',
            p_email,
            crypt(p_password, gen_salt('bf')),
            now(),
            '{"provider":"email","providers":["email"]}'::jsonb,
            json_build_object('name', p_name, 'role', p_role)::jsonb,
            now(),
            now()
        );
    else
        -- Update password in case it was created earlier
        update auth.users
        set encrypted_password = crypt(p_password, gen_salt('bf')),
            email_confirmed_at = coalesce(email_confirmed_at, now())
        where id = p_id or email = p_email;
    end if;

    -- 2. Insert into auth.identities if not present
    if not exists (select 1 from auth.identities where user_id = p_id) then
        insert into auth.identities (
            id,
            user_id,
            identity_data,
            provider,
            last_sign_in_at,
            created_at,
            updated_at
        ) values (
            p_id::text,
            p_id,
            json_build_object('sub', p_id::text, 'email', p_email)::jsonb,
            'email',
            now(),
            now(),
            now()
        );
    end if;

    -- 3. Upsert into public.employees
    insert into public.employees (
        id,
        emp_id,
        name,
        role,
        department,
        designation,
        location,
        shift,
        email,
        phone,
        emergency_contact,
        manager_name,
        joined_date
    ) values (
        p_id,
        p_emp_id,
        p_name,
        p_role,
        p_dept,
        p_desig,
        'Lahore Head Office',
        'Morning (09:00 AM - 06:00 PM)',
        p_email,
        p_phone,
        '+92 300 9876543 (Sibling)',
        p_manager_name,
        '15 Jan 2024'
    )
    on conflict (id) do update set
        name = excluded.name,
        role = excluded.role,
        department = excluded.department,
        designation = excluded.designation,
        email = excluded.email;
end;
$$;

-- Seed the 3 required Demo Users
select public.seed_worknest_demo_user(
    '11111111-1111-1111-1111-111111111111'::uuid,
    'hr.admin@demo.worknest',
    'Admin@123',
    'Zainab Malik',
    'hr_admin',
    'EMP-1001',
    'People & Culture',
    'Director of HR',
    'Board of Directors',
    '+92 301 1111001'
);

select public.seed_worknest_demo_user(
    '22222222-2222-2222-2222-222222222222'::uuid,
    'sara.khan@demo.worknest',
    'Manager@123',
    'Sara Khan',
    'manager',
    'EMP-1020',
    'Engineering',
    'Engineering Lead',
    'Zainab Malik',
    '+92 301 2222020'
);

select public.seed_worknest_demo_user(
    '33333333-3333-3333-3333-333333333333'::uuid,
    'ahmed.raza@demo.worknest',
    'Employee@123',
    'Ahmed Raza',
    'employee',
    'EMP-1042',
    'Engineering',
    'Software Engineer',
    'Sara Khan',
    '+92 300 1234567'
);

-- Link Ahmed Raza to Sara Khan as manager
update public.employees 
set manager_id = '22222222-2222-2222-2222-222222222222'::uuid 
where id = '33333333-3333-3333-3333-333333333333'::uuid;

-- ----------------------------------------------------------------------------
-- 13. SEED DATA FOR AHMED RAZA (Matching Figma Specifications)
-- ----------------------------------------------------------------------------

-- Leave Balances
insert into public.leave_balances (employee_id, type, remaining, total, year) values
('33333333-3333-3333-3333-333333333333'::uuid, 'Annual', 12, 18, 2026),
('33333333-3333-3333-3333-333333333333'::uuid, 'Casual', 7, 10, 2026),
('33333333-3333-3333-3333-333333333333'::uuid, 'Sick', 8, 12, 2026)
on conflict (employee_id, type, year) do nothing;

-- Leave Applications
delete from public.leave_applications where employee_id = '33333333-3333-3333-3333-333333333333'::uuid;
insert into public.leave_applications (app_code, employee_id, employee_name, type, dates, days, reason, status, applied_date) values
('LV-108', '33333333-3333-3333-3333-333333333333'::uuid, 'Ahmed Raza', 'Annual', '12 Nov - 14 Nov', 3, 'Family wedding in Islamabad', 'Pending', '28 Oct 2026'),
('LV-107', '33333333-3333-3333-3333-333333333333'::uuid, 'Ahmed Raza', 'Casual', '04 Oct', 1, 'Vehicle registration and bank visit', 'Approved', '01 Oct 2026'),
('LV-106', '33333333-3333-3333-3333-333333333333'::uuid, 'Ahmed Raza', 'Sick', '19 Sep', 1, 'Seasonal flu and high temperature', 'Approved', '19 Sep 2026');

-- 6 Months Salary Records
delete from public.salaries where employee_id = '33333333-3333-3333-3333-333333333333'::uuid;
insert into public.salaries (employee_id, month_year, short_month, net_pay, basic_pay, allowances, deductions, income_tax, eobi, status, credited_date) values
('33333333-3333-3333-3333-333333333333'::uuid, 'October 2026', 'Oct', 245000, 185000, 75000, 15000, 12500, 2500, 'Paid', '01 Nov 2026'),
('33333333-3333-3333-3333-333333333333'::uuid, 'September 2026', 'Sep', 245000, 185000, 75000, 15000, 12500, 2500, 'Paid', '01 Oct 2026'),
('33333333-3333-3333-3333-333333333333'::uuid, 'August 2026', 'Aug', 245000, 185000, 75000, 15000, 12500, 2500, 'Paid', '01 Sep 2026'),
('33333333-3333-3333-3333-333333333333'::uuid, 'July 2026', 'Jul', 245000, 185000, 75000, 15000, 12500, 2500, 'Paid', '01 Aug 2026'),
('33333333-3333-3333-3333-333333333333'::uuid, 'June 2026', 'Jun', 230000, 175000, 70000, 15000, 12500, 2500, 'Paid', '01 Jul 2026'),
('33333333-3333-3333-3333-333333333333'::uuid, 'May 2026', 'May', 230000, 175000, 70000, 15000, 12500, 2500, 'Paid', '01 Jun 2026');

-- Attendance Days
delete from public.attendance where employee_id = '33333333-3333-3333-3333-333333333333'::uuid;
insert into public.attendance (employee_id, day_of_week, date, status, check_in, check_out, duration, location) values
('33333333-3333-3333-3333-333333333333'::uuid, 'Thu', '29 Oct', 'Present', '09:02 AM', '06:05 PM', '9 hrs 3 mins', 'Lahore Head Office'),
('33333333-3333-3333-3333-333333333333'::uuid, 'Wed', '28 Oct', 'Present', '08:58 AM', '06:12 PM', '9 hrs 14 mins', 'Lahore Head Office'),
('33333333-3333-3333-3333-333333333333'::uuid, 'Tue', '27 Oct', 'Late', '09:35 AM', '06:40 PM', '9 hrs 5 mins', 'Lahore Head Office'),
('33333333-3333-3333-3333-333333333333'::uuid, 'Mon', '26 Oct', 'Present', '09:05 AM', '06:00 PM', '8 hrs 55 mins', 'Lahore Head Office'),
('33333333-3333-3333-3333-333333333333'::uuid, 'Fri', '23 Oct', 'Present', '09:00 AM', '05:30 PM', '8 hrs 30 mins', 'Lahore Head Office'),
('33333333-3333-3333-3333-333333333333'::uuid, 'Thu', '22 Oct', 'On Leave', null, null, null, 'Lahore Head Office'),
('33333333-3333-3333-3333-333333333333'::uuid, 'Wed', '21 Oct', 'Present', '08:50 AM', '06:10 PM', '9 hrs 20 mins', 'Lahore Head Office');

-- Announcements
delete from public.announcements;
insert into public.announcements (title, content, is_pinned, date, author_name) values
('Annual Gala & Awards Night 2026', 'We are delighted to invite all team members to the Grand Palm Hotel on Friday, 20 November at 7:30 PM. Please RSVP by 10 November.', true, '28 Oct 2026', 'HR Operations'),
('IT Scheduled Maintenance Window', 'Core database clusters and internal portals will undergo planned upgrades this Saturday from 02:00 AM to 06:00 AM PKT.', false, '25 Oct 2026', 'IT Infrastructure'),
('Open Enrollment: Health Insurance', 'Review your family coverage tiers and update dependents before 15 November through the People portal.', false, '20 Oct 2026', 'Benefits Desk');

-- Polls & Options
delete from public.polls;
insert into public.polls (id, question, ends_date, is_live, closed_result_text) values
('44444444-4444-4444-4444-444444444441'::uuid, 'Preferred venue for Annual Dinner 2026?', 'Ends in 3 days', true, null),
('44444444-4444-4444-4444-444444444442'::uuid, 'Should we adopt alternate-Friday Remote Policy?', 'Closed on 15 Oct', false, 'Option "Yes, full day" won with 68% of total votes.');

insert into public.poll_options (poll_id, text, votes, option_index) values
('44444444-4444-4444-4444-444444444441'::uuid, 'Grand Palm Ballroom', 42, 0),
('44444444-4444-4444-4444-444444444441'::uuid, 'Royal Garden Terrace (Outdoor)', 28, 1),
('44444444-4444-4444-4444-444444444441'::uuid, 'City View Skyline Lounge', 18, 2);

insert into public.poll_options (poll_id, text, votes, option_index) values
('44444444-4444-4444-4444-444444444442'::uuid, 'Yes, full day WFH', 68, 0),
('44444444-4444-4444-4444-444444444442'::uuid, 'Half day remote', 22, 1),
('44444444-4444-4444-4444-444444444442'::uuid, 'Prefer in-office', 10, 2);

-- Outdoor Activities
delete from public.outdoor_activities where employee_id = '33333333-3333-3333-3333-333333333333'::uuid;
insert into public.outdoor_activities (employee_id, title, location, time, status, attendees_count, is_field_visit) values
('33333333-3333-3333-3333-333333333333'::uuid, 'Client Onsite Review — Alfalah Tower', 'Mall Road, Branch 04', 'Today • 10:00 AM - 01:00 PM', 'Scheduled', 4, true),
('33333333-3333-3333-3333-333333333333'::uuid, 'Tech Meetup Lahore — Flutter Chapter', 'Arfa Software Technology Park', 'Sat, 31 Oct • 03:00 PM', 'Confirmed', 120, false);

-- Cases
delete from public.cases;
insert into public.cases (id, employee_id, employee_name, title, category, status, assigned_desk, updated_date, description) values
('IT-104', '33333333-3333-3333-3333-333333333333'::uuid, 'Ahmed Raza', 'Second Monitor HDMI adapter issue', 'IT Support', 'In Progress', 'IT Desk', 'Yesterday', 'HDMI to Type-C adapter flickers intermittently on workstation 42.'),
('HR-089', '33333333-3333-3333-3333-333333333333'::uuid, 'Ahmed Raza', 'Tax deduction clarification on Oct slip', 'HR Query', 'Open', 'HR Desk', '27 Oct', 'Requesting detailed formula sheet for newly revised slab withholding.'),
('ADM-041', '33333333-3333-3333-3333-333333333333'::uuid, 'Ahmed Raza', 'Basement parking RFID tag renewal', 'Admin / Facilities', 'Resolved', 'Admin Desk', '22 Oct', 'RFID vehicle sticker updated and tested at entrance gate B.');

-- Notifications
delete from public.notifications where recipient_id = '33333333-3333-3333-3333-333333333333'::uuid;
insert into public.notifications (recipient_id, title, body, type, date, is_read) values
('33333333-3333-3333-3333-333333333333'::uuid, 'October Payslip Available', 'Your October 2026 salary has been credited. View your payslip in the Salary tab.', 'salary', '01 Nov', false),
('33333333-3333-3333-3333-333333333333'::uuid, 'Leave Application Status', 'Your casual leave for 04 Oct was approved by Sara Khan.', 'leave', '01 Oct', true),
('33333333-3333-3333-3333-333333333333'::uuid, 'Case IT-104 Update', 'Technician assigned: Salman Tariq has picked up your monitor issue.', 'case', 'Yesterday', false);

-- Done!

