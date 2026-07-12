-- orders: a "chamado" (service call) opened by a customer.
-- accepted_quote_id is added as an FK in a later migration, once `quotes` exists.

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.customers (profile_id) on delete cascade,
  category_id uuid not null references public.categories (id) on delete restrict,
  address_id uuid not null references public.addresses (id) on delete restrict,
  description text,
  urgency public.urgency_level not null default 'normal',
  scheduled_at timestamptz,
  status public.order_status not null default 'pending',
  ai_suggested_category_id uuid references public.categories (id) on delete set null,
  ai_severity text,
  ai_estimated_price_min numeric,
  ai_estimated_price_max numeric,
  ai_estimated_duration_minutes integer,
  ai_materials jsonb,
  accepted_quote_id uuid,
  assigned_professional_id uuid references public.professionals (profile_id) on delete set null,
  assigned_company_id uuid references public.companies (profile_id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on column public.orders.ai_severity is 'Free-form AI-assessed severity label, populated by a future edge function.';
comment on column public.orders.ai_materials is 'AI-suggested materials list (jsonb), populated by a future edge function.';

create index orders_customer_id_idx on public.orders (customer_id);
create index orders_category_id_idx on public.orders (category_id);
create index orders_address_id_idx on public.orders (address_id);
create index orders_status_idx on public.orders (status);
create index orders_assigned_professional_id_idx on public.orders (assigned_professional_id);
create index orders_assigned_company_id_idx on public.orders (assigned_company_id);

create trigger set_orders_updated_at
  before update on public.orders
  for each row execute function public.set_updated_at();

-- Security-definer helper shared by orders/quotes/payments/reviews/chat_*:
-- "is the caller a participant (customer, assigned pro/company, or one of
-- the assigned company's employees) on this order?" Defined security
-- definer so it can join company_employees/orders regardless of the
-- caller's own RLS visibility into those tables.
create or replace function public.is_order_participant(p_order_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.orders o
    where o.id = p_order_id
      and (
        o.customer_id = auth.uid()
        or o.assigned_professional_id = auth.uid()
        or o.assigned_company_id = auth.uid()
        or exists (
          select 1 from public.company_employees ce
          where ce.company_id = o.assigned_company_id
            and ce.professional_id = auth.uid()
        )
      )
  );
$$;

comment on function public.is_order_participant(uuid) is
  'security definer: evaluates order participation across tables without depending on the caller''s own RLS visibility.';

-- Security-definer helper: "can the caller browse this still-open order to
-- submit a quote?" i.e. order not yet assigned, and category matches one of
-- the caller's specialties (professional) or active service listings (company).
create or replace function public.can_view_open_order(p_order_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.orders o
    where o.id = p_order_id
      and o.status in ('pending', 'searching_professional')
      and (
        exists (
          select 1 from public.professional_specialties ps
          where ps.professional_id = auth.uid() and ps.category_id = o.category_id
        )
        or exists (
          select 1 from public.services s
          where s.company_id = auth.uid() and s.category_id = o.category_id and s.is_active
        )
      )
  );
$$;

comment on function public.can_view_open_order(uuid) is
  'security definer: lets eligible professionals/companies browse open orders in their category to submit quotes.';

alter table public.orders enable row level security;

create policy "orders_select_participant_or_eligible_or_admin"
  on public.orders for select
  to authenticated
  using (
    customer_id = auth.uid()
    or assigned_professional_id = auth.uid()
    or assigned_company_id = auth.uid()
    or exists (
      select 1 from public.company_employees ce
      where ce.company_id = orders.assigned_company_id and ce.professional_id = auth.uid()
    )
    or public.is_admin()
    or public.can_view_open_order(id)
  );

create policy "orders_insert_own_customer"
  on public.orders for insert
  to authenticated
  with check (customer_id = auth.uid());

create policy "orders_update_participant_or_admin"
  on public.orders for update
  to authenticated
  using (
    customer_id = auth.uid()
    or assigned_professional_id = auth.uid()
    or assigned_company_id = auth.uid()
    or exists (
      select 1 from public.company_employees ce
      where ce.company_id = orders.assigned_company_id and ce.professional_id = auth.uid()
    )
    or public.is_admin()
  )
  with check (
    customer_id = auth.uid()
    or assigned_professional_id = auth.uid()
    or assigned_company_id = auth.uid()
    or exists (
      select 1 from public.company_employees ce
      where ce.company_id = orders.assigned_company_id and ce.professional_id = auth.uid()
    )
    or public.is_admin()
  );

create policy "orders_delete_admin"
  on public.orders for delete
  to authenticated
  using (public.is_admin());

-- Now that orders exists, extend addresses visibility: a provider assigned
-- to (or employed by the company assigned to) an order can see the address
-- it points to, once the order has actually been accepted/is underway.
-- Addresses are otherwise private to their owner (see 000004_addresses.sql).
create policy "addresses_select_assigned_order_provider"
  on public.addresses for select
  to authenticated
  using (
    exists (
      select 1 from public.orders o
      where o.address_id = addresses.id
        and o.status in ('accepted', 'in_progress', 'completed')
        and (
          o.assigned_professional_id = auth.uid()
          or o.assigned_company_id = auth.uid()
          or exists (
            select 1 from public.company_employees ce
            where ce.company_id = o.assigned_company_id and ce.professional_id = auth.uid()
          )
        )
    )
  );
