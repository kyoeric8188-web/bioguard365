-- BioGuard 365 V6.0 shared workspace schema
-- Run this whole file in Supabase SQL Editor as project owner.
-- The browser must ONLY use the Supabase publishable/anon key. NEVER use service_role here.

create extension if not exists pgcrypto;

create table if not exists public.bioguard_orgs (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 120),
  created_at timestamptz not null default now()
);

create table if not exists public.bioguard_org_members (
  org_id uuid not null references public.bioguard_orgs(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'viewer' check (role in ('admin','editor','viewer')),
  created_at timestamptz not null default now(),
  primary key (org_id,user_id)
);

create table if not exists public.bioguard_records (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.bioguard_orgs(id) on delete cascade,
  record_type text not null check (record_type in ('case','audit','diagnosis','daily','observation','workflow')),
  record_key text not null,
  payload jsonb not null default '{}'::jsonb,
  created_by uuid references auth.users(id) on delete set null default auth.uid(),
  updated_by uuid references auth.users(id) on delete set null default auth.uid(),
  updated_at timestamptz not null default now(),
  unique (org_id,record_type,record_key)
);

create index if not exists bioguard_records_org_type_updated_idx
  on public.bioguard_records(org_id,record_type,updated_at desc);

create or replace function public.bioguard_is_member(target_org uuid)
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.bioguard_org_members m
    where m.org_id = target_org and m.user_id = auth.uid()
  );
$$;

create or replace function public.bioguard_role(target_org uuid)
returns text
language sql stable security definer
set search_path = public
as $$
  select m.role from public.bioguard_org_members m
  where m.org_id = target_org and m.user_id = auth.uid()
  limit 1;
$$;

create or replace function public.bioguard_touch_updated_at()
returns trigger language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  new.updated_by = auth.uid();
  return new;
end;
$$;

drop trigger if exists bioguard_records_touch_updated_at on public.bioguard_records;
create trigger bioguard_records_touch_updated_at
before update on public.bioguard_records
for each row execute function public.bioguard_touch_updated_at();

alter table public.bioguard_orgs enable row level security;
alter table public.bioguard_org_members enable row level security;
alter table public.bioguard_records enable row level security;

drop policy if exists "members can read their organization" on public.bioguard_orgs;
create policy "members can read their organization"
on public.bioguard_orgs for select to authenticated
using (public.bioguard_is_member(id));

drop policy if exists "users can read own memberships" on public.bioguard_org_members;
create policy "users can read own memberships"
on public.bioguard_org_members for select to authenticated
using (user_id = auth.uid());

drop policy if exists "members can read organization records" on public.bioguard_records;
create policy "members can read organization records"
on public.bioguard_records for select to authenticated
using (public.bioguard_is_member(org_id));

drop policy if exists "editors can insert organization records" on public.bioguard_records;
create policy "editors can insert organization records"
on public.bioguard_records for insert to authenticated
with check (
  public.bioguard_role(org_id) in ('admin','editor')
  and (created_by is null or created_by = auth.uid())
  and (updated_by is null or updated_by = auth.uid())
);

drop policy if exists "editors can update organization records" on public.bioguard_records;
create policy "editors can update organization records"
on public.bioguard_records for update to authenticated
using (public.bioguard_role(org_id) in ('admin','editor'))
with check (
  public.bioguard_role(org_id) in ('admin','editor')
  and (updated_by is null or updated_by = auth.uid())
);

drop policy if exists "admins can delete organization records" on public.bioguard_records;
create policy "admins can delete organization records"
on public.bioguard_records for delete to authenticated
using (public.bioguard_role(org_id) = 'admin');

grant usage on schema public to authenticated;
grant select on public.bioguard_orgs, public.bioguard_org_members to authenticated;
grant select, insert, update, delete on public.bioguard_records to authenticated;
grant execute on function public.bioguard_is_member(uuid) to authenticated;
grant execute on function public.bioguard_role(uuid) to authenticated;

-- Organization creation and membership assignment are intentionally admin-only
-- operations performed in the Supabase SQL Editor. Do NOT expose a service key
-- or a self-service membership-creation endpoint in the browser.
