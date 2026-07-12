-- Enable Realtime (logical replication) on the tables the app subscribes to
-- for live updates: order status, incoming quotes, chat, and notifications.

alter publication supabase_realtime add table public.orders;
alter publication supabase_realtime add table public.quotes;
alter publication supabase_realtime add table public.chat_messages;
alter publication supabase_realtime add table public.notifications;
