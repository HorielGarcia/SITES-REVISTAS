-- Link orders.accepted_quote_id to quotes.id, now that quotes exists.

alter table public.orders
  add constraint orders_accepted_quote_id_fkey
  foreign key (accepted_quote_id) references public.quotes (id) on delete set null;

create index orders_accepted_quote_id_idx on public.orders (accepted_quote_id);
