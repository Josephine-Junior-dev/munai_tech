-- MuNai Tech company workspace modules
-- Run this migration in the existing Garage Operations Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.mt_products (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  category text not null default 'Software',
  description text not null default '',
  status text not null default 'Planning' check (status in ('Planning','Building','Live','Paused','Archived')),
  website_url text,
  monthly_revenue numeric(12,2) not null default 0 check (monthly_revenue >= 0),
  currency text not null default 'KES',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.mt_team_members (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  email text not null,
  full_name text not null default '',
  role text not null default 'Member' check (role in ('Admin','Manager','Member','Viewer')),
  status text not null default 'Invited' check (status in ('Invited','Active','Suspended')),
  invited_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique(owner_id,email)
);

create table if not exists public.mt_subscriptions (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  product_id uuid references public.mt_products(id) on delete set null,
  customer_name text not null,
  customer_email text,
  plan_name text not null default 'Starter',
  billing_cycle text not null default 'Monthly' check (billing_cycle in ('Monthly','Yearly','One-time')),
  amount numeric(12,2) not null default 0 check (amount >= 0),
  currency text not null default 'KES',
  status text not null default 'Active' check (status in ('Active','Trial','Past due','Cancelled')),
  started_at date not null default current_date,
  next_billing_at date,
  payment_reference text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.mt_activity_events (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null,
  description text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists mt_products_owner_idx on public.mt_products(owner_id);
create index if not exists mt_team_owner_idx on public.mt_team_members(owner_id);
create index if not exists mt_subscriptions_owner_idx on public.mt_subscriptions(owner_id);
create index if not exists mt_activity_owner_created_idx on public.mt_activity_events(owner_id, created_at desc);

alter table public.mt_products enable row level security;
alter table public.mt_team_members enable row level security;
alter table public.mt_subscriptions enable row level security;
alter table public.mt_activity_events enable row level security;

drop policy if exists "mt_products_owner_all" on public.mt_products;
create policy "mt_products_owner_all" on public.mt_products for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "mt_team_owner_all" on public.mt_team_members;
create policy "mt_team_owner_all" on public.mt_team_members for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "mt_subscriptions_owner_all" on public.mt_subscriptions;
create policy "mt_subscriptions_owner_all" on public.mt_subscriptions for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());
drop policy if exists "mt_activity_owner_all" on public.mt_activity_events;
create policy "mt_activity_owner_all" on public.mt_activity_events for all to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid());

grant select, insert, update, delete on public.mt_products to authenticated;
grant select, insert, update, delete on public.mt_team_members to authenticated;
grant select, insert, update, delete on public.mt_subscriptions to authenticated;
grant select, insert, update, delete on public.mt_activity_events to authenticated;
