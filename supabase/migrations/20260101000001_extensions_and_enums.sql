-- ReparaJá: extensions and enum types
-- pgcrypto provides gen_random_uuid(), used as the default for every uuid PK.

create extension if not exists pgcrypto with schema public;

create type public.user_role as enum ('customer', 'professional', 'company', 'admin');
create type public.urgency_level as enum ('normal', 'today', 'now');
create type public.order_status as enum (
  'pending', 'searching_professional', 'quoted', 'accepted',
  'in_progress', 'completed', 'cancelled', 'disputed'
);
create type public.quote_status as enum ('pending', 'accepted', 'rejected', 'expired');
create type public.payment_status as enum ('pending', 'processing', 'paid', 'failed', 'refunded');
create type public.payment_method as enum ('pix', 'credit_card', 'debit_card', 'wallet');
create type public.document_status as enum ('pending', 'approved', 'rejected');
create type public.media_type as enum ('photo', 'video');
create type public.message_type as enum ('text', 'image', 'audio', 'system');
create type public.transaction_type as enum ('credit', 'debit');
-- provider_kind disambiguates who is acting as the service provider on
-- quotes/reviews/favorites: an individual professional or a company.
create type public.provider_kind as enum ('professional', 'company');
