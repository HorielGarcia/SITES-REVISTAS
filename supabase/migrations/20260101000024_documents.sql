-- documents: verification documents uploaded by professionals/companies,
-- stored in the `documents` bucket, reviewed by admins.

create table public.documents (
  id uuid primary key default gen_random_uuid(),
  professional_id uuid references public.professionals (profile_id) on delete cascade,
  company_id uuid references public.companies (profile_id) on delete cascade,
  type text not null,
  url text not null,
  status public.document_status not null default 'pending',
  verified_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  constraint documents_owner_check check (professional_id is not null or company_id is not null)
);

comment on column public.documents.type is 'e.g. "rg", "cpf", "cnpj", "certidao", "seguro"';

create index documents_professional_id_idx on public.documents (professional_id);
create index documents_company_id_idx on public.documents (company_id);
create index documents_status_idx on public.documents (status);

alter table public.documents enable row level security;

create policy "documents_select_owner_or_admin"
  on public.documents for select
  to authenticated
  using (
    professional_id = auth.uid()
    or company_id = auth.uid()
    or public.is_admin()
  );

create policy "documents_insert_owner"
  on public.documents for insert
  to authenticated
  with check (professional_id = auth.uid() or company_id = auth.uid());

-- Owner may resubmit while still pending review; only admin can set status.
create policy "documents_update_owner_pending_or_admin"
  on public.documents for update
  to authenticated
  using (
    public.is_admin()
    or (status = 'pending' and (professional_id = auth.uid() or company_id = auth.uid()))
  )
  with check (
    public.is_admin()
    or (professional_id = auth.uid() or company_id = auth.uid())
  );

create policy "documents_delete_owner_pending_or_admin"
  on public.documents for delete
  to authenticated
  using (
    public.is_admin()
    or (status = 'pending' and (professional_id = auth.uid() or company_id = auth.uid()))
  );
