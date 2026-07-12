-- wallet: one balance per profile (mainly used by professionals/companies
-- for payouts, but not restricted to a role).

create table public.wallet (
  profile_id uuid primary key references public.profiles (id) on delete cascade,
  balance numeric not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create trigger set_wallet_updated_at
  before update on public.wallet
  for each row execute function public.set_updated_at();

alter table public.wallet enable row level security;

create policy "wallet_select_own_or_admin"
  on public.wallet for select
  to authenticated
  using (profile_id = auth.uid() or public.is_admin());

create policy "wallet_insert_own_or_admin"
  on public.wallet for insert
  to authenticated
  with check (profile_id = auth.uid() or public.is_admin());

-- Balance changes go through `transactions` (admin/service-role only);
-- direct client updates to wallet rows are not allowed even for the owner.
create policy "wallet_update_admin"
  on public.wallet for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());
