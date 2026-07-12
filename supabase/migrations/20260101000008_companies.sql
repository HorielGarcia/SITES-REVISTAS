-- companies: role-specific extension of profiles for service companies
-- (role = 'company'). Same public-directory visibility rationale as
-- professionals.

create table public.companies (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  cnpj text,
  trade_name text,
  legal_name text,
  radius_km numeric not null default 15,
  average_rating numeric not null default 0,
  verified boolean not null default false,
  business_hours jsonb,
  created_at timestamptz not null default now()
);

create index companies_verified_idx on public.companies (verified);

alter table public.companies enable row level security;

create policy "companies_select_authenticated"
  on public.companies for select
  to authenticated
  using (true);

create policy "companies_insert_own"
  on public.companies for insert
  to authenticated
  with check (profile_id = auth.uid());

create policy "companies_update_own_or_admin"
  on public.companies for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

create policy "companies_delete_admin"
  on public.companies for delete
  to authenticated
  using (public.is_admin());
