-- admin_logs: audit trail of admin actions.

create table public.admin_logs (
  id uuid primary key default gen_random_uuid(),
  admin_id uuid not null references public.profiles (id) on delete cascade,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb,
  created_at timestamptz not null default now()
);

create index admin_logs_admin_id_idx on public.admin_logs (admin_id);
create index admin_logs_entity_idx on public.admin_logs (entity_type, entity_id);

alter table public.admin_logs enable row level security;

create policy "admin_logs_select_admin"
  on public.admin_logs for select
  to authenticated
  using (public.is_admin());

create policy "admin_logs_insert_admin"
  on public.admin_logs for insert
  to authenticated
  with check (public.is_admin());
