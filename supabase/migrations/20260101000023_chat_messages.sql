-- chat_messages: messages within a chat_room.

create table public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  chat_room_id uuid not null references public.chat_rooms (id) on delete cascade,
  sender_id uuid not null references public.profiles (id) on delete cascade,
  content text not null,
  message_type public.message_type not null default 'text',
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create index chat_messages_chat_room_id_idx on public.chat_messages (chat_room_id);
create index chat_messages_sender_id_idx on public.chat_messages (sender_id);

-- Security-definer helper: "is the caller a participant of this chat room?"
create or replace function public.is_chat_room_participant(p_chat_room_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.chat_rooms cr
    where cr.id = p_chat_room_id
      and (
        cr.customer_id = auth.uid()
        or cr.professional_id = auth.uid()
        or cr.company_id = auth.uid()
        or exists (
          select 1 from public.company_employees ce
          where ce.company_id = cr.company_id and ce.professional_id = auth.uid()
        )
      )
  );
$$;

comment on function public.is_chat_room_participant(uuid) is
  'security definer: evaluates chat room participation without depending on the caller''s own RLS visibility.';

alter table public.chat_messages enable row level security;

create policy "chat_messages_select_participant_or_admin"
  on public.chat_messages for select
  to authenticated
  using (public.is_chat_room_participant(chat_room_id) or public.is_admin());

create policy "chat_messages_insert_sender_participant"
  on public.chat_messages for insert
  to authenticated
  with check (
    sender_id = auth.uid()
    and public.is_chat_room_participant(chat_room_id)
  );

-- Any participant may update a message (used to stamp read_at on messages
-- sent by the other party); app logic is responsible for not mutating content.
create policy "chat_messages_update_participant_or_admin"
  on public.chat_messages for update
  to authenticated
  using (public.is_chat_room_participant(chat_room_id) or public.is_admin())
  with check (public.is_chat_room_participant(chat_room_id) or public.is_admin());

create policy "chat_messages_delete_admin"
  on public.chat_messages for delete
  to authenticated
  using (public.is_admin());
