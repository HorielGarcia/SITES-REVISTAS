-- company_employees: links a company to the professionals who work for it.

create table public.company_employees (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies (profile_id) on delete cascade,
  professional_id uuid not null references public.professionals (profile_id) on delete cascade,
  role text,
  created_at timestamptz not null default now(),
  unique (company_id, professional_id)
);

create index company_employees_company_id_idx on public.company_employees (company_id);
create index company_employees_professional_id_idx on public.company_employees (professional_id);

alter table public.company_employees enable row level security;

create policy "company_employees_select_involved_or_admin"
  on public.company_employees for select
  to authenticated
  using (
    company_id = auth.uid()
    or professional_id = auth.uid()
    or public.is_admin()
  );

create policy "company_employees_insert_company_or_admin"
  on public.company_employees for insert
  to authenticated
  with check (company_id = auth.uid() or public.is_admin());

create policy "company_employees_update_company_or_admin"
  on public.company_employees for update
  to authenticated
  using (company_id = auth.uid() or public.is_admin())
  with check (company_id = auth.uid() or public.is_admin());

create policy "company_employees_delete_company_or_admin"
  on public.company_employees for delete
  to authenticated
  using (company_id = auth.uid() or public.is_admin());
