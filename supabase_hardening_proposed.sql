-- ============================================================================
-- WorkNest — PROPOSED RLS hardening (NOT APPLIED)
-- Review and run manually in the Supabase SQL Editor when ready.
-- The app works with the current schema; these changes close privilege-
-- escalation holes found in supabase_schema.sql. One item (poll vote RPC)
-- needs a matching app change before the old poll_options update policy is
-- removed, so it is marked clearly below.
-- ============================================================================

-- 1. Employees must not promote themselves: self-update may not change
--    role or emp_id. HR admins keep full update rights.
create or replace function public.current_user_emp_id()
returns text language sql security definer stable as $$
    select emp_id from public.employees where id = (select auth.uid());
$$;

drop policy if exists "employees_update_policy" on public.employees;
create policy "employees_update_policy" on public.employees
for update to authenticated
using (
    id = (select auth.uid())
    or public.current_user_role() = 'hr_admin'
)
with check (
    public.current_user_role() = 'hr_admin'
    or (
        id = (select auth.uid())
        and role = public.current_user_role()
        and emp_id = public.current_user_emp_id()
    )
);

-- 2. Employees must not approve their own leave: only manager/HR may update
--    leave applications.
drop policy if exists "leave_apps_update_policy" on public.leave_applications;
create policy "leave_apps_update_policy" on public.leave_applications
for update to authenticated
using (public.current_user_role() in ('manager', 'hr_admin'))
with check (public.current_user_role() in ('manager', 'hr_admin'));

-- 3. Leave balances: employees read their own; only manager/HR may write
--    (previously employees could inflate their own balance).
drop policy if exists "leave_balances_all_policy" on public.leave_balances;
create policy "leave_balances_write_policy" on public.leave_balances
for all to authenticated
using (public.current_user_role() in ('manager', 'hr_admin'))
with check (public.current_user_role() in ('manager', 'hr_admin'));

-- 4. Cases: only manager/HR may change status (app already limits this in UI).
drop policy if exists "cases_update" on public.cases;
create policy "cases_update" on public.cases
for update to authenticated
using (public.current_user_role() in ('manager', 'hr_admin'))
with check (public.current_user_role() in ('manager', 'hr_admin'));

-- 5. Notifications: only manager/HR may insert (leave decisions). Previously
--    any authenticated user could notify anyone.
drop policy if exists "notifications_insert" on public.notifications;
create policy "notifications_insert" on public.notifications
for insert to authenticated
with check (public.current_user_role() in ('manager', 'hr_admin'));

-- 6. Payslips bucket: make private, HR-only uploads.
update storage.buckets set public = false where id = 'payslips';
drop policy if exists "payslips_insert" on storage.objects;
create policy "payslips_insert" on storage.objects
for insert to authenticated
with check (
    bucket_id = 'payslips'
    and public.current_user_role() = 'hr_admin'
);

-- 7. Demo seed function must not be callable by app users.
revoke execute on function public.seed_worknest_demo_user(
    uuid, text, text, text, text, text, text, text, text, text
) from anon, authenticated;

-- 8. Poll votes (NEEDS APP CHANGE FIRST):
--    Today the app increments poll_options.votes directly, which is why
--    poll_options_update allows any authenticated user to rewrite counts.
--    Switch DatabaseService.votePoll to call this RPC, then drop the
--    permissive update policy.
create or replace function public.increment_poll_vote(p_option_id uuid)
returns void language plpgsql security definer as $$
begin
    update public.poll_options
    set votes = votes + 1
    where id = p_option_id;
end;
$$;
-- After the app uses the RPC:
--   drop policy if exists "poll_options_update" on public.poll_options;
--   create policy "poll_options_update" on public.poll_options
--   for update to authenticated
--   using (public.current_user_role() = 'hr_admin')
--   with check (public.current_user_role() = 'hr_admin');

-- 9. Data integrity (run after de-duplicating any existing rows):
-- alter table public.leave_applications
--     add constraint leave_applications_app_code_unique unique (app_code);
-- alter table public.attendance
--     add constraint attendance_employee_date_unique unique (employee_id, date);
