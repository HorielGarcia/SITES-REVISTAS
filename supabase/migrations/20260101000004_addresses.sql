-- addresses: saved addresses per profile, used both as customer delivery
-- addresses and as the location of an order.

create table public.addresses (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id) on delete cascade,
  label text,
  street text,
  number text,
  complement text,
  neighborhood text,
  city text,
  state text,
  zip_code text,
  latitude double precision,
  longitude double precision,
  is_default boolean not null default false,
  created_at timestamptz not null default now()
);

create index addresses_profile_id_idx on public.addresses (profile_id);

alter table public.addresses enable row level security;

create policy "addresses_select_own_or_admin"
  on public.addresses for select
  to authenticated
  using (
    profile_id = auth.uid()
    or public.is_admin()
  );

create policy "addresses_insert_own"
  on public.addresses for insert
  to authenticated
  with check (profile_id = auth.uid());

create policy "addresses_update_own_or_admin"
  on public.addresses for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

create policy "addresses_delete_own_or_admin"
  on public.addresses for delete
  to authenticated
  using (profile_id = auth.uid() or public.is_admin());
