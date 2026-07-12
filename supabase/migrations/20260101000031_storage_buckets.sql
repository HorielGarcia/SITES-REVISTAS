-- Storage buckets and their RLS policies.
--
-- Path conventions (enforced only by these policies, not by a DB constraint):
--   avatars/{profile_id}/...        -- own profile id as first path segment
--   service-media/{order_id}/...    -- order id as first path segment
--   documents/{profile_id}/...      -- own profile id as first path segment
-- where {profile_id} for `documents` is the professional_id or company_id
-- (both equal a profiles.id) of the uploader.

insert into storage.buckets (id, name, public)
values
  ('avatars', 'avatars', true),
  ('service-media', 'service-media', false),
  ('documents', 'documents', false)
on conflict (id) do nothing;

-- avatars: public read, owner-only write.
create policy "avatars_select_public"
  on storage.objects for select
  using (bucket_id = 'avatars');

create policy "avatars_insert_own"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "avatars_update_own"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "avatars_delete_own"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

-- service-media: private, visible to order participants, to admins, and to
-- professionals/companies still eligible to quote on that (still-open) order.
-- Only the customer who owns the order may upload/delete its media.
create policy "service_media_select_participant_or_eligible_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'service-media'
    and (
      public.is_order_participant(((storage.foldername(name))[1])::uuid)
      or public.can_view_open_order(((storage.foldername(name))[1])::uuid)
      or public.is_admin()
    )
  );

create policy "service_media_insert_owner_customer"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'service-media'
    and exists (
      select 1 from public.orders o
      where o.id = ((storage.foldername(name))[1])::uuid
        and o.customer_id = auth.uid()
    )
  );

create policy "service_media_delete_owner_customer_or_admin"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'service-media'
    and (
      public.is_admin()
      or exists (
        select 1 from public.orders o
        where o.id = ((storage.foldername(name))[1])::uuid
          and o.customer_id = auth.uid()
      )
    )
  );

-- documents: private, owner (professional or company) and admin only.
create policy "documents_select_owner_or_admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'documents'
    and (public.is_admin() or (storage.foldername(name))[1] = auth.uid()::text)
  );

create policy "documents_insert_own"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'documents' and (storage.foldername(name))[1] = auth.uid()::text);

create policy "documents_delete_owner_or_admin"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'documents'
    and (public.is_admin() or (storage.foldername(name))[1] = auth.uid()::text)
  );
