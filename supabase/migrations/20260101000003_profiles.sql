-- profiles: 1:1 extension of auth.users, holds the role that drives the
-- rest of the app (customer / professional / company / admin).

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text,
  email text,
  phone text,
  avatar_url text,
  role public.user_role not null default 'customer',
  is_active boolean not null default true,
  fcm_token text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on column public.profiles.fcm_token is 'Firebase Cloud Messaging token for push notifications';

create index profiles_role_idx on public.profiles (role);

create trigger set_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

-- Security-definer helper: lets RLS policies check "is the caller an admin?"
-- without querying profiles as the invoking role, which would recurse into
-- the profiles RLS policies that themselves call this function.
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin'
  );
$$;

comment on function public.is_admin() is
  'security definer: bypasses RLS on profiles to avoid recursive policy evaluation.';

-- Security-definer helper: exposes the caller''s own role without needing a
-- direct (RLS-guarded) select on profiles from within other tables'' policies.
create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid();
$$;

comment on function public.current_user_role() is
  'security definer: bypasses RLS on profiles to avoid recursive policy evaluation.';

alter table public.profiles enable row level security;

create policy "profiles_select_own_or_admin"
  on public.profiles for select
  to authenticated
  using (id = auth.uid() or public.is_admin());

create policy "profiles_update_own_or_admin"
  on public.profiles for update
  to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check (id = auth.uid());

create policy "profiles_delete_admin"
  on public.profiles for delete
  to authenticated
  using (public.is_admin());

-- Auto-provision a profiles row whenever a new auth.users row is created,
-- reading role / full_name / phone from the signup metadata payload.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, phone, role)
  values (
    new.id,
    new.raw_user_meta_data ->> 'full_name',
    new.email,
    new.raw_user_meta_data ->> 'phone',
    coalesce((new.raw_user_meta_data ->> 'role')::public.user_role, 'customer')
  );
  return new;
end;
$$;

comment on function public.handle_new_user() is
  'security definer: inserts into profiles on signup, which the new user cannot yet do via RLS.';

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
