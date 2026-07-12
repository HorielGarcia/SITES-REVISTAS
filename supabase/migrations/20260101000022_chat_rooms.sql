-- chat_rooms: one chat room per order, created once a quote is accepted.

create table public.chat_rooms (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null unique references public.orders (id) on delete cascade,
  customer_id uuid not null references public.customers (profile_id) on delete cascade,
  professional_id uuid references public.professionals (profile_id) on delete set null,
  company_id uuid references public.companies (profile_id) on delete set null,
  created_at timestamptz not null default now()
);

create index chat_rooms_customer_id_idx on public.chat_rooms (customer_id);
create index chat_rooms_professional_id_idx on public.chat_rooms (professional_id);
create index chat_rooms_company_id_idx on public.chat_rooms (company_id);

alter table public.chat_rooms enable row level security;

create policy "chat_rooms_select_participant_or_admin"
  on public.chat_rooms for select
  to authenticated
  using (
    customer_id = auth.uid()
    or professional_id = auth.uid()
    or company_id = auth.uid()
    or exists (
      select 1 from public.company_employees ce
      where ce.company_id = chat_rooms.company_id and ce.professional_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "chat_rooms_insert_owner_customer_or_admin"
  on public.chat_rooms for insert
  to authenticated
  with check (customer_id = auth.uid() or public.is_admin());

create policy "chat_rooms_delete_admin"
  on public.chat_rooms for delete
  to authenticated
  using (public.is_admin());
