-- EBENEZER GANADERÍA V9.2
-- Registros compartidos en la nube conservando el snapshot completo del formulario.
-- Ejecutar una sola vez en Supabase > SQL Editor.

begin;

create table if not exists public.livestock_records (
  id uuid primary key,
  payload jsonb not null,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists livestock_records_updated_at_idx
  on public.livestock_records(updated_at desc);

alter table public.livestock_records enable row level security;

grant select, insert, update, delete on public.livestock_records to authenticated;

drop policy if exists "livestock_records_shared_active_users" on public.livestock_records;
create policy "livestock_records_shared_active_users"
on public.livestock_records
for all
to authenticated
using (
  exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.active = true
  )
)
with check (
  exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.active = true
  )
);

drop trigger if exists livestock_records_audit on public.livestock_records;
create trigger livestock_records_audit
after insert or update or delete on public.livestock_records
for each row execute function public.write_audit_log();

drop trigger if exists livestock_records_set_updated_at on public.livestock_records;
create trigger livestock_records_set_updated_at
before update on public.livestock_records
for each row execute function public.set_updated_at();

commit;
