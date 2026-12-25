-- Bookings table for the salon chatbot (Supabase / PostgreSQL)

create table if not exists public.bookings (
  id                uuid primary key default gen_random_uuid(),
  service           text        not null,
  start_at          timestamptz not null,
  end_at            timestamptz not null,
  customer_name     text        not null,
  customer_phone    text        not null,
  customer_email    text,
  status            text        not null default 'booked'
                    check (status in ('booked', 'needs_reschedule', 'cancelled')),
  calendar_event_id text,
  created_at        timestamptz not null default now(),

  check (end_at > start_at),

  -- Double-booking guard: two active bookings can never overlap,
  -- even if both requests arrive at the same moment.
  constraint no_overlap exclude using gist (
    tstzrange(start_at, end_at) with &&
  ) where (status = 'booked')
);

-- n8n connects directly to Postgres. RLS with no policies keeps customer
-- data out of reach of Supabase's public API key.
alter table public.bookings enable row level security;
