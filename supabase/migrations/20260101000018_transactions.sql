-- transactions: append-only ledger of wallet credits/debits.
-- Written by trusted server-side logic (service role bypasses RLS); clients
-- can only read their own.

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  wallet_id uuid not null references public.wallet (profile_id) on delete cascade,
  type public.transaction_type not null,
  amount numeric not null,
  reference_type text,
  reference_id uuid,
  description text,
  created_at timestamptz not null default now()
);

comment on column public.transactions.reference_type is 'e.g. "order", "payout", "coupon"';

create index transactions_wallet_id_idx on public.transactions (wallet_id);
create index transactions_reference_idx on public.transactions (reference_type, reference_id);

alter table public.transactions enable row level security;

create policy "transactions_select_own_or_admin"
  on public.transactions for select
  to authenticated
  using (wallet_id = auth.uid() or public.is_admin());

create policy "transactions_insert_admin"
  on public.transactions for insert
  to authenticated
  with check (public.is_admin());

create policy "transactions_update_admin"
  on public.transactions for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "transactions_delete_admin"
  on public.transactions for delete
  to authenticated
  using (public.is_admin());
