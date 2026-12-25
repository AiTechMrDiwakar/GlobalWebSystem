-- GWS Aavika Careers Portal: initial database schema
-- Run this in Supabase SQL Editor. Review policies before production use.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text,
  role text not null default 'student' check (role in ('student','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  department text not null,
  work_mode text not null default 'Remote',
  duration text,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  candidate_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'submitted'
    check (status in ('submitted','under_review','shortlisted','interview','selected','rejected')),
  applied_at timestamptz not null default now(),
  unique(job_id,candidate_id)
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  candidate_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  details text,
  due_date date,
  status text not null default 'assigned'
    check (status in ('assigned','in_progress','submitted','reviewed')),
  created_at timestamptz not null default now()
);

-- Create a profile automatically on sign-up. Role is always student initially.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name',''),
    new.email,
    'student'
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

create or replace function public.is_gws_admin()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;

alter table public.profiles enable row level security;
alter table public.jobs enable row level security;
alter table public.applications enable row level security;
alter table public.tasks enable row level security;

-- Profiles: users can read/update their own profile, admins can read all.
drop policy if exists "profile self read or admin" on public.profiles;
create policy "profile self read or admin" on public.profiles for select to authenticated
using (id = (select auth.uid()) or public.is_gws_admin());

drop policy if exists "profile self update" on public.profiles;
create policy "profile self update" on public.profiles for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()) and role = 'student');

-- Public can view active vacancies. Admins can manage vacancies.
drop policy if exists "public view active jobs" on public.jobs;
create policy "public view active jobs" on public.jobs for select
using (is_active = true or public.is_gws_admin());

drop policy if exists "admin manage jobs" on public.jobs;
create policy "admin manage jobs" on public.jobs for all to authenticated
using (public.is_gws_admin()) with check (public.is_gws_admin());

-- Candidates can create/read their own applications. Admins can manage all.
drop policy if exists "candidate view own applications" on public.applications;
create policy "candidate view own applications" on public.applications for select to authenticated
using (candidate_id = (select auth.uid()) or public.is_gws_admin());

drop policy if exists "candidate submit application" on public.applications;
create policy "candidate submit application" on public.applications for insert to authenticated
with check (candidate_id = (select auth.uid()));

drop policy if exists "admin manage applications" on public.applications;
create policy "admin manage applications" on public.applications for update to authenticated
using (public.is_gws_admin()) with check (public.is_gws_admin());

-- Interns can read their own tasks. Admins can assign and update tasks.
drop policy if exists "intern view own tasks" on public.tasks;
create policy "intern view own tasks" on public.tasks for select to authenticated
using (candidate_id = (select auth.uid()) or public.is_gws_admin());

drop policy if exists "admin manage tasks" on public.tasks;
create policy "admin manage tasks" on public.tasks for all to authenticated
using (public.is_gws_admin()) with check (public.is_gws_admin());

-- Seed initial GWS internship openings. Edit or deactivate from admin tools later.
insert into public.jobs (title, department, work_mode, duration, description)
values
('AI Product Evaluator Intern','AI & Product','Remote','6 months','Evaluate AI-generated responses, follow quality guidelines and document clear feedback.'),
('AI Product Researcher Intern','AI Research','Remote','6 months','Research AI tools and product behaviour; prepare structured findings and reports.'),
('Data Analyst Intern','Data & Analytics','Remote','6 months','Work with spreadsheets, data cleaning, basic SQL and reporting tasks.'),
('Customer Technical Support Intern','Technical Support','Remote','6 months','Help document technical issues, respond to support requests and maintain clear records.'),
('Human Resource Intern','Human Resources','Remote','6 months','Support candidate coordination, recruitment records and onboarding activities.'),
('Operations Intern','Operations','Remote','6 months','Support daily reporting, coordination and Google Sheets-based operations.')
on conflict do nothing;

-- IMPORTANT: After the founder has registered through the portal, promote their account
-- manually in SQL Editor by replacing the email below with the founder's verified email:
-- update public.profiles set role = 'admin' where email = 'YOUR-FOUNDER-EMAIL';
-- Never let users choose their own role from the public registration form.
