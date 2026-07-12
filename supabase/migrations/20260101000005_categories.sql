-- categories: service categories (electrician, plumber, ...), publicly
-- readable, admin-managed.

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  icon text not null,
  description text,
  is_emergency boolean not null default false,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index categories_sort_order_idx on public.categories (sort_order);
create index categories_is_active_idx on public.categories (is_active);

alter table public.categories enable row level security;

create policy "categories_select_active_or_admin"
  on public.categories for select
  to authenticated
  using (is_active or public.is_admin());

create policy "categories_insert_admin"
  on public.categories for insert
  to authenticated
  with check (public.is_admin());

create policy "categories_update_admin"
  on public.categories for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "categories_delete_admin"
  on public.categories for delete
  to authenticated
  using (public.is_admin());
