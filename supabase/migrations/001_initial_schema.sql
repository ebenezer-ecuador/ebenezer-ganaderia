-- EBENEZER GANADERÍA V9.2
-- Migración inicial de esquema. Ejecutar en Supabase SQL Editor.
-- Este archivo crea estructura y seguridad; no carga registros del navegador ni configura Auth por sí solo.

begin;

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'technician' check (role in ('admin','technician')),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.role = 'admin' and p.active = true
  );
$$;

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  national_id varchar(10),
  phone text,
  community text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  constraint clients_national_id_format check (national_id is null or national_id ~ '^[0-9]{10}$')
);

create unique index if not exists clients_national_id_unique_active
  on public.clients(national_id)
  where national_id is not null and deleted_at is null;

create index if not exists clients_full_name_search
  on public.clients using gin (to_tsvector('simple', coalesce(full_name,'')));

create table if not exists public.farms (
  id uuid primary key default gen_random_uuid(),
  client_id uuid not null references public.clients(id) on delete restrict,
  name text not null,
  community text,
  reference_note text,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists farms_client_id_idx on public.farms(client_id);

create table if not exists public.animals (
  id uuid primary key default gen_random_uuid(),
  farm_id uuid not null references public.farms(id) on delete restrict,
  tag text,
  category text not null check (category in ('milk','dry','heifer','steer','bull')),
  breed text not null default 'mixed',
  parity text check (parity is null or parity in ('first','multi','unknown')),
  lactation_stage text check (lactation_stage is null or lactation_stage in ('early','mid','late','dry','growth')),
  current_weight_kg numeric(8,2) check (current_weight_kg is null or current_weight_kg between 0 and 2000),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create unique index if not exists animals_farm_tag_unique_active
  on public.animals(farm_id, tag)
  where tag is not null and deleted_at is null;

create index if not exists animals_farm_id_idx on public.animals(farm_id);

create table if not exists public.nutritional_evaluations (
  id uuid primary key default gen_random_uuid(),
  animal_id uuid not null references public.animals(id) on delete restrict,
  evaluated_on date not null default current_date,
  live_weight_kg numeric(8,2) check (live_weight_kg is null or live_weight_kg between 0 and 2000),
  water_access_factor numeric(5,3),
  forage_availability_factor numeric(5,3),
  forage_quality_factor numeric(5,3),
  mineral_access_factor numeric(5,3),
  measured_water_l_day numeric(10,2),
  forage_offered_kg_day numeric(10,2),
  forage_refused_kg_day numeric(10,2),
  forage_dry_matter_pct numeric(5,2),
  measured_mineral_g_day numeric(10,2),
  other_feed_dm_kg_day numeric(10,2),
  evaluation_interval_days integer,
  weighing_interval_days integer,
  visit_interval_days integer,
  next_nutrition_date date,
  next_weighing_date date,
  next_visit_date date,
  milk_estimate_l_day numeric(8,2),
  water_requirement_l_day numeric(10,2),
  dry_matter_requirement_kg_day numeric(10,2),
  green_forage_equivalent_kg_day numeric(10,2),
  mineral_guidance_g_day text,
  estimated_coverage jsonb not null default '{}'::jsonb,
  recommendations text,
  -- Conserva el snapshot original completo de V9.2 para evitar pérdida
  -- de campos o valores mientras se completa la migración relacional.
  legacy_payload jsonb not null default '{}'::jsonb,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create index if not exists evaluations_animal_date_idx
  on public.nutritional_evaluations(animal_id, evaluated_on desc);

create table if not exists public.audit_log (
  id bigint generated always as identity primary key,
  table_name text not null,
  record_id uuid not null,
  operation text not null check (operation in ('INSERT','UPDATE','DELETE')),
  changed_by uuid references auth.users(id) on delete set null,
  changed_at timestamptz not null default now(),
  old_data jsonb,
  new_data jsonb
);

create index if not exists audit_log_record_idx
  on public.audit_log(table_name, record_id, changed_at desc);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.write_audit_log()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  row_id uuid;
begin
  if tg_op = 'DELETE' then
    row_id := old.id;
    insert into public.audit_log(table_name, record_id, operation, changed_by, old_data)
    values (tg_table_name, row_id, tg_op, auth.uid(), to_jsonb(old));
    return old;
  elsif tg_op = 'UPDATE' then
    row_id := new.id;
    insert into public.audit_log(table_name, record_id, operation, changed_by, old_data, new_data)
    values (tg_table_name, row_id, tg_op, auth.uid(), to_jsonb(old), to_jsonb(new));
    return new;
  else
    row_id := new.id;
    insert into public.audit_log(table_name, record_id, operation, changed_by, new_data)
    values (tg_table_name, row_id, tg_op, auth.uid(), to_jsonb(new));
    return new;
  end if;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array['profiles','clients','farms','animals','nutritional_evaluations'] loop
    execute format('drop trigger if exists %I_set_updated_at on public.%I', t, t);
    execute format('create trigger %I_set_updated_at before update on public.%I for each row execute function public.set_updated_at()', t, t);
  end loop;
  foreach t in array array['clients','farms','animals','nutritional_evaluations'] loop
    execute format('drop trigger if exists %I_audit on public.%I', t, t);
    execute format('create trigger %I_audit after insert or update or delete on public.%I for each row execute function public.write_audit_log()', t, t);
  end loop;
end $$;

alter table public.profiles enable row level security;
alter table public.clients enable row level security;
alter table public.farms enable row level security;
alter table public.animals enable row level security;
alter table public.nutritional_evaluations enable row level security;
alter table public.audit_log enable row level security;

-- Los usuarios autenticados activos comparten los registros de trabajo.
drop policy if exists "profiles_read_self_or_admin" on public.profiles;
create policy "profiles_read_self_or_admin" on public.profiles
for select to authenticated
using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_admin_manage" on public.profiles;
create policy "profiles_admin_manage" on public.profiles
for all to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "clients_shared_access" on public.clients;
create policy "clients_shared_access" on public.clients
for all to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true));

drop policy if exists "farms_shared_access" on public.farms;
create policy "farms_shared_access" on public.farms
for all to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true));

drop policy if exists "animals_shared_access" on public.animals;
create policy "animals_shared_access" on public.animals
for all to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true));

drop policy if exists "evaluations_shared_access" on public.nutritional_evaluations;
create policy "evaluations_shared_access" on public.nutritional_evaluations
for all to authenticated
using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true))
with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.active = true));

drop policy if exists "audit_admin_read" on public.audit_log;
create policy "audit_admin_read" on public.audit_log
for select to authenticated
using (public.is_admin());

commit;

-- CONFIGURACIÓN INICIAL DEL ADMINISTRADOR:
-- 1) Crea primero el usuario desde Supabase Auth.
-- 2) Completa su fila en public.profiles con role='admin' desde un entorno confiable.
-- Nunca expongas la service_role key en el navegador, APK, EXE ni repositorio público.
