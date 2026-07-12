-- Generic reusable trigger function to keep `updated_at` columns current.
-- Applied per-table via `create trigger ... before update ... execute function public.set_updated_at();`

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
