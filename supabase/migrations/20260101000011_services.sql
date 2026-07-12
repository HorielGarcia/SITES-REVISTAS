-- services: a catalog listing offered by a professional or a company.

create table public.services (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories (id) on delete restrict,
  professional_id uuid references public.professionals (profile_id) on delete cascade,
  company_id uuid references public.companies (profile_id) on delete cascade,
  title text not null,
  description text,
  base_price numeric,
  price_unit text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint services_owner_check check (professional_id is not null or company_id is not null)
);

comment on column public.services.price_unit is 'e.g. "por hora", "por m²", "orçamento"';

create index services_category_id_idx on public.services (category_id);
create index services_professional_id_idx on public.services (professional_id);
create index services_company_id_idx on public.services (company_id);
create index services_is_active_idx on public.services (is_active);

alter table public.services enable row level security;

create policy "services_select_active_owner_or_admin"
  on public.services for select
  to authenticated
  using (
    is_active
    or professional_id = auth.uid()
    or company_id = auth.uid()
    or public.is_admin()
  );

create policy "services_insert_owner_or_admin"
  on public.services for insert
  to authenticated
  with check (
    professional_id = auth.uid()
    or company_id = auth.uid()
    or public.is_admin()
  );

create policy "services_update_owner_or_admin"
  on public.services for update
  to authenticated
  using (
    professional_id = auth.uid()
    or company_id = auth.uid()
    or public.is_admin()
  )
  with check (
    professional_id = auth.uid()
    or company_id = auth.uid()
    or public.is_admin()
  );

create policy "services_delete_owner_or_admin"
  on public.services for delete
  to authenticated
  using (
    professional_id = auth.uid()
    or company_id = auth.uid()
    or public.is_admin()
  );
