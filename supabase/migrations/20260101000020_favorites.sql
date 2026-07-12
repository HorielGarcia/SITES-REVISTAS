-- favorites: customers bookmarking a professional or company.

create table public.favorites (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.customers (profile_id) on delete cascade,
  provider_kind public.provider_kind not null,
  professional_id uuid references public.professionals (profile_id) on delete cascade,
  company_id uuid references public.companies (profile_id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint favorites_provider_check check (professional_id is not null or company_id is not null),
  unique (customer_id, professional_id, company_id)
);

create index favorites_customer_id_idx on public.favorites (customer_id);
create index favorites_professional_id_idx on public.favorites (professional_id);
create index favorites_company_id_idx on public.favorites (company_id);

alter table public.favorites enable row level security;

create policy "favorites_select_own_or_admin"
  on public.favorites for select
  to authenticated
  using (customer_id = auth.uid() or public.is_admin());

create policy "favorites_insert_own"
  on public.favorites for insert
  to authenticated
  with check (customer_id = auth.uid());

create policy "favorites_delete_own_or_admin"
  on public.favorites for delete
  to authenticated
  using (customer_id = auth.uid() or public.is_admin());
