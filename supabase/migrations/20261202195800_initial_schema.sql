create extension if not exists "pgcrypto";

create table public.companies (
  id uuid primary key default gen_random_uuid(),
  name varchar(150) not null check (char_length(trim(name)) between 1 and 150),
  owner_user_id uuid not null unique references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  company_id uuid not null unique references public.companies(id) on delete cascade,
  full_name varchar(150) not null check (char_length(trim(full_name)) between 1 and 150),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.contact_requests (
  id uuid primary key default gen_random_uuid(),
  name varchar(150) not null check (char_length(trim(name)) between 1 and 150),
  email varchar(254) not null check (position('@' in email) > 1),
  company_name varchar(150) check (company_name is null or char_length(trim(company_name)) between 1 and 150),
  subject varchar(200) not null check (char_length(trim(subject)) between 1 and 200),
  message text not null check (char_length(trim(message)) between 10 and 3000),
  selected_plan varchar(30) check (selected_plan is null or selected_plan in ('starter', 'professional', 'enterprise')),
  status varchar(20) not null default 'pending' check (status in ('pending', 'reviewed', 'resolved')),
  created_at timestamptz not null default now()
);

create table public.access_requests (
  id uuid primary key default gen_random_uuid(),
  name varchar(150) not null check (char_length(trim(name)) between 1 and 150),
  email varchar(254) not null unique check (position('@' in email) > 1),
  company_name varchar(150) check (company_name is null or char_length(trim(company_name)) between 1 and 150),
  status varchar(20) not null default 'pending' check (status in ('pending', 'reviewed', 'resolved')),
  created_at timestamptz not null default now()
);

create index companies_owner_user_id_idx on public.companies(owner_user_id);
create index profiles_company_id_idx on public.profiles(company_id);
create index contact_requests_status_idx on public.contact_requests(status);
create index access_requests_status_idx on public.access_requests(status);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger companies_set_updated_at
before update on public.companies
for each row execute function public.set_updated_at();

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  new_company_id uuid;
  registration_name text := trim(coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  registration_company text := trim(coalesce(new.raw_user_meta_data ->> 'company_name', ''));
begin
  if char_length(registration_name) not between 1 and 150
    or char_length(registration_company) not between 1 and 150 then
    raise exception 'Registration requires a valid full name and company name';
  end if;

  insert into public.companies (name, owner_user_id)
  values (registration_company, new.id)
  returning id into new_company_id;

  insert into public.profiles (id, company_id, full_name)
  values (new.id, new_company_id, registration_name);

  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.companies enable row level security;
alter table public.profiles enable row level security;
alter table public.contact_requests enable row level security;
alter table public.access_requests enable row level security;

revoke all on public.companies, public.profiles, public.contact_requests, public.access_requests from anon, authenticated;
grant select, update(name) on public.companies to authenticated;
grant select, update(full_name) on public.profiles to authenticated;

create policy "Users can read their own company"
on public.companies for select to authenticated
using ((select auth.uid()) = owner_user_id);

create policy "Owners can rename their own company"
on public.companies for update to authenticated
using ((select auth.uid()) = owner_user_id)
with check ((select auth.uid()) = owner_user_id);

create policy "Users can read their own profile"
on public.profiles for select to authenticated
using ((select auth.uid()) = id);

create policy "Users can update their own profile"
on public.profiles for update to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id and company_id = (select p.company_id from public.profiles p where p.id = (select auth.uid())));
