-- payments: a payment attempt/record for an order's accepted quote.
-- Status transitions are expected to be driven server-side (Stripe webhook
-- via service role, bypassing RLS), so client update access is admin-only.

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  quote_id uuid not null references public.quotes (id) on delete restrict,
  amount numeric not null,
  method public.payment_method not null,
  status public.payment_status not null default 'pending',
  stripe_payment_intent_id text,
  paid_at timestamptz,
  created_at timestamptz not null default now()
);

create index payments_order_id_idx on public.payments (order_id);
create index payments_quote_id_idx on public.payments (quote_id);
create index payments_status_idx on public.payments (status);

alter table public.payments enable row level security;

create policy "payments_select_participant_or_admin"
  on public.payments for select
  to authenticated
  using (public.is_order_participant(order_id) or public.is_admin());

create policy "payments_insert_owner_customer_or_admin"
  on public.payments for insert
  to authenticated
  with check (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = payments.order_id and o.customer_id = auth.uid()
    )
  );

create policy "payments_update_admin"
  on public.payments for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "payments_delete_admin"
  on public.payments for delete
  to authenticated
  using (public.is_admin());
