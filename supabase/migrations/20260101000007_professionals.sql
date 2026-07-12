-- professionals: role-specific extension of profiles for independent
-- service providers (role = 'professional'). Publicly browsable like a
-- marketplace listing; only the owner (or admin) can edit it.

create table public.professionals (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  bio text,
  cpf_cnpj text,
  radius_km numeric not null default 10,
  is_available boolean not null default true,
  average_rating numeric not null default 0,
  total_reviews integer not null default 0,
  total_services integer not null default 0,
  verified boolean not null default false,
  verified_at timestamptz,
  business_hours jsonb,
  current_lat double precision,
  current_lng double precision,
  created_at timestamptz not null default now()
);

comment on column public.professionals.business_hours is
  'e.g. {"mon": {"open": "08:00", "close": "18:00"}, ...}';

create index professionals_is_available_idx on public.professionals (is_available);
create index professionals_verified_idx on public.professionals (verified);

alter table public.professionals enable row level security;

-- Provider directory listings are part of the marketplace browsing surface
-- (customers pick a provider, see ratings, favorites, reviews), so read
-- access is open to any authenticated user, not just the owner.
create policy "professionals_select_authenticated"
  on public.professionals for select
  to authenticated
  using (true);

create policy "professionals_insert_own"
  on public.professionals for insert
  to authenticated
  with check (profile_id = auth.uid());

create policy "professionals_update_own_or_admin"
  on public.professionals for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

create policy "professionals_delete_admin"
  on public.professionals for delete
  to authenticated
  using (public.is_admin());
