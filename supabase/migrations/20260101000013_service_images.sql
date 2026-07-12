-- service_images: photos/videos attached to an order, stored in the
-- `service-media` bucket under service-media/{order_id}/...

create table public.service_images (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  url text not null,
  media_type public.media_type not null default 'photo',
  ai_analysis jsonb,
  created_at timestamptz not null default now()
);

comment on column public.service_images.ai_analysis is 'AI vision analysis result (jsonb), populated by a future edge function.';

create index service_images_order_id_idx on public.service_images (order_id);

alter table public.service_images enable row level security;

create policy "service_images_select_participant_or_eligible_or_admin"
  on public.service_images for select
  to authenticated
  using (
    public.is_order_participant(order_id)
    or public.can_view_open_order(order_id)
    or public.is_admin()
  );

create policy "service_images_insert_owner_customer"
  on public.service_images for insert
  to authenticated
  with check (
    exists (
      select 1 from public.orders o
      where o.id = service_images.order_id and o.customer_id = auth.uid()
    )
  );

create policy "service_images_delete_owner_customer_or_admin"
  on public.service_images for delete
  to authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.orders o
      where o.id = service_images.order_id and o.customer_id = auth.uid()
    )
  );
