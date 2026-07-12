-- banners: promotional banners shown in the app home screen.

create table public.banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  image_url text not null,
  link text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index banners_sort_order_idx on public.banners (sort_order);
create index banners_is_active_idx on public.banners (is_active);

alter table public.banners enable row level security;

create policy "banners_select_active_or_admin"
  on public.banners for select
  to authenticated
  using (is_active or public.is_admin());

create policy "banners_insert_admin"
  on public.banners for insert
  to authenticated
  with check (public.is_admin());

create policy "banners_update_admin"
  on public.banners for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "banners_delete_admin"
  on public.banners for delete
  to authenticated
  using (public.is_admin());
