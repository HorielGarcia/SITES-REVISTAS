-- coupons: discount codes.

create table public.coupons (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  discount_type text not null check (discount_type in ('percentage', 'fixed')),
  discount_value numeric not null,
  valid_from timestamptz not null,
  valid_until timestamptz not null,
  max_uses integer,
  used_count integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index coupons_is_active_idx on public.coupons (is_active);

alter table public.coupons enable row level security;

create policy "coupons_select_active_or_admin"
  on public.coupons for select
  to authenticated
  using (is_active or public.is_admin());

create policy "coupons_insert_admin"
  on public.coupons for insert
  to authenticated
  with check (public.is_admin());

create policy "coupons_update_admin"
  on public.coupons for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "coupons_delete_admin"
  on public.coupons for delete
  to authenticated
  using (public.is_admin());
