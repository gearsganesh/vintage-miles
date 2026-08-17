create extension if not exists pgcrypto;

create table if not exists public.enquiries (
  id uuid primary key default gen_random_uuid(),
  enquiry_number text unique not null default ('VM-' || to_char(now(), 'YYYY') || '-' || upper(substr(replace(gen_random_uuid()::text,'-',''),1,6))),
  service_type text not null check (service_type in ('Repairs','Restoration','AMC')),
  name text not null,
  phone text not null,
  email text not null,
  location text,
  vehicle_make text,
  vehicle_model text,
  vehicle_year integer,
  registration_number text,
  condition text,
  requirements jsonb not null default '[]'::jsonb,
  message text,
  status text not null default 'new' check (status in ('new','contacted','inspection_scheduled','estimate_sent','approved','work_in_progress','completed','closed')),
  source text not null default 'website',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists enquiries_created_at_idx on public.enquiries(created_at desc);
create index if not exists enquiries_status_idx on public.enquiries(status);

alter table public.enquiries enable row level security;

drop policy if exists "Public website can create enquiries" on public.enquiries;
create policy "Public website can create enquiries"
on public.enquiries for insert to anon, authenticated with check (true);

create or replace function public.set_enquiry_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at=now(); return new; end;
$$;

drop trigger if exists enquiries_updated_at on public.enquiries;
create trigger enquiries_updated_at before update on public.enquiries
for each row execute function public.set_enquiry_updated_at();

-- No public SELECT policy is created.
-- Add authenticated/admin read access only when the private dashboard is built.
