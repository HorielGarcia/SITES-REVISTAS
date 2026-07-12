-- vehicles: vehicles registered by a professional (used for travel/logistics).

create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (profile_id) on delete cascade,
  plate text not null,
  model text,
  brand text,
  year integer,
  created_at timestamptz not null default now()
);

create index vehicles_professional_id_idx on public.vehicles (professional_id);

alter table public.vehicles enable row level security;

create policy "vehicles_select_own_or_admin"
  on public.vehicles for select
  to authenticated
  using (professional_id = auth.uid() or public.is_admin());

create policy "vehicles_insert_own"
  on public.vehicles for insert
  to authenticated
  with check (professional_id = auth.uid());

create policy "vehicles_update_own_or_admin"
  on public.vehicles for update
  to authenticated
  using (professional_id = auth.uid() or public.is_admin())
  with check (professional_id = auth.uid() or public.is_admin());

create policy "vehicles_delete_own_or_admin"
  on public.vehicles for delete
  to authenticated
  using (professional_id = auth.uid() or public.is_admin());
