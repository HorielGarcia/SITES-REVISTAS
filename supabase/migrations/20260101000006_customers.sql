-- customers: role-specific extension of profiles for role = 'customer'.
-- profile_id is both the primary key and the FK to profiles (1:1).

create table public.customers (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  stripe_customer_id text,
  default_address_id uuid references public.addresses (id) on delete set null,
  created_at timestamptz not null default now()
);

create index customers_default_address_id_idx on public.customers (default_address_id);

alter table public.customers enable row level security;

create policy "customers_select_own_or_admin"
  on public.customers for select
  to authenticated
  using (profile_id = auth.uid() or public.is_admin());

create policy "customers_insert_own"
  on public.customers for insert
  to authenticated
  with check (profile_id = auth.uid());

create policy "customers_update_own_or_admin"
  on public.customers for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

create policy "customers_delete_admin"
  on public.customers for delete
  to authenticated
  using (public.is_admin());
