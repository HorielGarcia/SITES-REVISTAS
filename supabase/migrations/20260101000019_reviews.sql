-- reviews: one review per completed order, written by the customer.

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null unique references public.orders (id) on delete cascade,
  customer_id uuid not null references public.customers (profile_id) on delete cascade,
  provider_kind public.provider_kind not null,
  professional_id uuid references public.professionals (profile_id) on delete cascade,
  company_id uuid references public.companies (profile_id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now(),
  constraint reviews_provider_check check (professional_id is not null or company_id is not null)
);

create index reviews_customer_id_idx on public.reviews (customer_id);
create index reviews_professional_id_idx on public.reviews (professional_id);
create index reviews_company_id_idx on public.reviews (company_id);

alter table public.reviews enable row level security;

-- Reviews are the marketplace's social proof: readable by anyone logged in.
create policy "reviews_select_authenticated"
  on public.reviews for select
  to authenticated
  using (true);

create policy "reviews_insert_owner_completed_order"
  on public.reviews for insert
  to authenticated
  with check (
    customer_id = auth.uid()
    and exists (
      select 1 from public.orders o
      where o.id = reviews.order_id
        and o.customer_id = auth.uid()
        and o.status = 'completed'
    )
  );

create policy "reviews_update_owner_or_admin"
  on public.reviews for update
  to authenticated
  using (customer_id = auth.uid() or public.is_admin())
  with check (customer_id = auth.uid() or public.is_admin());

create policy "reviews_delete_owner_or_admin"
  on public.reviews for delete
  to authenticated
  using (customer_id = auth.uid() or public.is_admin());
