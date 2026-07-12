-- notifications: push/in-app notifications per profile.
-- Written by trusted server-side logic (service role bypasses RLS).

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.profiles (id) on delete cascade,
  title text not null,
  body text not null,
  type text not null,
  data jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

comment on column public.notifications.type is 'e.g. "order_update", "quote_received", "chat_message", "promo"';

create index notifications_profile_id_idx on public.notifications (profile_id);
create index notifications_read_at_idx on public.notifications (read_at);

alter table public.notifications enable row level security;

create policy "notifications_select_own_or_admin"
  on public.notifications for select
  to authenticated
  using (profile_id = auth.uid() or public.is_admin());

create policy "notifications_insert_admin"
  on public.notifications for insert
  to authenticated
  with check (public.is_admin());

-- Owner may only mark their own notifications as read, not alter content.
create policy "notifications_update_own_or_admin"
  on public.notifications for update
  to authenticated
  using (profile_id = auth.uid() or public.is_admin())
  with check (profile_id = auth.uid() or public.is_admin());

create policy "notifications_delete_own_or_admin"
  on public.notifications for delete
  to authenticated
  using (profile_id = auth.uid() or public.is_admin());
