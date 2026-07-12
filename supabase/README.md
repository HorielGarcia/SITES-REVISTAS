# ReparaJá — Supabase backend

PostgreSQL schema, RLS policies, and storage config for the ReparaJá
marketplace. See `SCHEMA_CONTRACT.md` (shared with the Flutter app) for the
full table/enum spec these migrations implement.

## Local development

```bash
supabase start          # boots local Postgres, Auth, Storage, Realtime, Studio
supabase db reset        # (re)applies all migrations in supabase/migrations/, then supabase/seed.sql
```

`supabase start` prints the local API URL, anon key, and service_role key —
use those locally, they are not committed anywhere in this repo.

## Applying migrations

Local:

```bash
supabase migration up
```

Against a linked remote project:

```bash
supabase link --project-ref <project-ref>
supabase db push
```

New migrations go in `supabase/migrations/` named
`YYYYMMDDHHMMSS_description.sql`, in the order they must run.

## Environment variables (Flutter app)

The app needs these at runtime (e.g. via `--dart-define` or a `.env` loaded
with `flutter_dotenv`); no real values live in this repo:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

## Notes

- RLS is enabled on every table that holds user data; `public.is_admin()` and
  `public.current_user_role()` are `security definer` helpers used by
  policies to check the caller's role without recursing into `profiles`'
  own RLS.
- `public.is_order_participant()`, `public.can_view_open_order()`, and
  `public.is_chat_room_participant()` are the shared `security definer`
  helpers behind the orders/quotes/payments/chat visibility rules.
- No Edge Functions or Stripe integration are included yet. The `ai_*`
  columns on `orders` and `service_images.ai_analysis` are ready to be
  populated by a future edge function; nothing writes to them today.
