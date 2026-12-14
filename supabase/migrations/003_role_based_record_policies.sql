-- EBENEZER GANADERÍA V9.2
-- Restringe el borrado definitivo de registros al Administrador.
-- Los usuarios activos (admin/técnico) pueden consultar, insertar y actualizar.
-- Ejecutar en Supabase > SQL Editor después de las migraciones 001 y 002.

begin;

drop policy if exists "livestock_records_shared_active_users" on public.livestock_records;

drop policy if exists "livestock_records_select_active" on public.livestock_records;
create policy "livestock_records_select_active"
on public.livestock_records for select to authenticated
using (exists (
  select 1 from public.profiles p
  where p.id = auth.uid() and p.active = true
  and p.role in ('admin','technician')
));

drop policy if exists "livestock_records_insert_active" on public.livestock_records;
create policy "livestock_records_insert_active"
on public.livestock_records for insert to authenticated
with check (exists (
  select 1 from public.profiles p
  where p.id = auth.uid() and p.active = true
  and p.role in ('admin','technician')
));

drop policy if exists "livestock_records_update_active" on public.livestock_records;
create policy "livestock_records_update_active"
on public.livestock_records for update to authenticated
using (exists (
  select 1 from public.profiles p
  where p.id = auth.uid() and p.active = true
  and p.role in ('admin','technician')
))
with check (exists (
  select 1 from public.profiles p
  where p.id = auth.uid() and p.active = true
  and p.role in ('admin','technician')
));

drop policy if exists "livestock_records_delete_admin" on public.livestock_records;
create policy "livestock_records_delete_admin"
on public.livestock_records for delete to authenticated
using (exists (
  select 1 from public.profiles p
  where p.id = auth.uid() and p.active = true and p.role = 'admin'
));

commit;
