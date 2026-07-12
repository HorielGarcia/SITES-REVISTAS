-- professional_specialties: which categories a professional works in; also
-- used to match open orders to eligible professionals.

create table public.professional_specialties (
  id uuid primary key default gen_random_uuid(),
  professional_id uuid not null references public.professionals (profile_id) on delete cascade,
  category_id uuid not null references public.categories (id) on delete cascade,
  unique (professional_id, category_id)
);

create index professional_specialties_professional_id_idx on public.professional_specialties (professional_id);
create index professional_specialties_category_id_idx on public.professional_specialties (category_id);

alter table public.professional_specialties enable row level security;

create policy "professional_specialties_select_authenticated"
  on public.professional_specialties for select
  to authenticated
  using (true);

create policy "professional_specialties_insert_own_or_admin"
  on public.professional_specialties for insert
  to authenticated
  with check (professional_id = auth.uid() or public.is_admin());

create policy "professional_specialties_delete_own_or_admin"
  on public.professional_specialties for delete
  to authenticated
  using (professional_id = auth.uid() or public.is_admin());
