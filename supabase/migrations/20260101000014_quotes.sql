-- quotes: price offers sent by professionals/companies for an order.

create table public.quotes (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  provider_kind public.provider_kind not null,
  professional_id uuid references public.professionals (profile_id) on delete cascade,
  company_id uuid references public.companies (profile_id) on delete cascade,
  price numeric not null,
  estimated_duration_minutes integer,
  message text,
  status public.quote_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint quotes_provider_check check (professional_id is not null or company_id is not null)
);

create index quotes_order_id_idx on public.quotes (order_id);
create index quotes_professional_id_idx on public.quotes (professional_id);
create index quotes_company_id_idx on public.quotes (company_id);
create index quotes_status_idx on public.quotes (status);

create trigger set_quotes_updated_at
  before update on public.quotes
  for each row execute function public.set_updated_at();

alter table public.quotes enable row level security;

create policy "quotes_select_participant_or_provider_or_admin"
  on public.quotes for select
  to authenticated
  using (
    public.is_order_participant(order_id)
    or professional_id = auth.uid()
    or company_id = auth.uid()
    or exists (
      select 1 from public.company_employees ce
      where ce.company_id = quotes.company_id and ce.professional_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "quotes_insert_eligible_provider"
  on public.quotes for insert
  to authenticated
  with check (
    (professional_id = auth.uid() or company_id = auth.uid())
    and public.can_view_open_order(order_id)
  );

create policy "quotes_update_provider_pending_or_customer_or_admin"
  on public.quotes for update
  to authenticated
  using (
    public.is_admin()
    or (
      status = 'pending'
      and (
        professional_id = auth.uid()
        or company_id = auth.uid()
        or exists (
          select 1 from public.company_employees ce
          where ce.company_id = quotes.company_id and ce.professional_id = auth.uid()
        )
      )
    )
    or exists (
      select 1 from public.orders o
      where o.id = quotes.order_id and o.customer_id = auth.uid()
    )
  )
  with check (
    public.is_admin()
    or professional_id = auth.uid()
    or company_id = auth.uid()
    or exists (
      select 1 from public.company_employees ce
      where ce.company_id = quotes.company_id and ce.professional_id = auth.uid()
    )
    or exists (
      select 1 from public.orders o
      where o.id = quotes.order_id and o.customer_id = auth.uid()
    )
  );

create policy "quotes_delete_provider_pending_or_admin"
  on public.quotes for delete
  to authenticated
  using (
    public.is_admin()
    or (
      status = 'pending'
      and (professional_id = auth.uid() or company_id = auth.uid())
    )
  );
