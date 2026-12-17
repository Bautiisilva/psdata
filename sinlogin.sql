-- SIN LOGIN: la página funciona sin usuario ni contraseña.
-- OJO: cualquiera con el link puede ver, cargar, editar y borrar sesiones y archivos.

-- Sesiones: acceso abierto con la clave pública
drop policy if exists "admin todo" on public.sesiones;
drop policy if exists "piloto ve las suyas" on public.sesiones;
drop policy if exists "ver sesiones" on public.sesiones;
drop policy if exists "cargar sesiones" on public.sesiones;
drop policy if exists "borrar sesiones" on public.sesiones;
drop policy if exists "sin login" on public.sesiones;
alter table public.sesiones enable row level security;
grant select, insert, update, delete on public.sesiones to anon, authenticated;
create policy "sin login" on public.sesiones for all to anon, authenticated
  using (true) with check (true);

-- Archivos (el bucket sigue privado; se bajan con link temporal)
drop policy if exists "archivos admin" on storage.objects;
drop policy if exists "archivos piloto" on storage.objects;
drop policy if exists "ver archivos" on storage.objects;
drop policy if exists "subir archivos" on storage.objects;
drop policy if exists "borrar archivos" on storage.objects;
drop policy if exists "archivos sin login" on storage.objects;
create policy "archivos sin login" on storage.objects for all to anon, authenticated
  using (bucket_id = 'archivos') with check (bucket_id = 'archivos');

-- Ranking sin login
create or replace function public.ranking_datos()
returns table (piloto text, fecha date, pista text, tipo text, mejor_vuelta numeric)
language sql stable security definer set search_path = public as $$
  select piloto, fecha, pista, tipo, mejor_vuelta from public.sesiones
  where mejor_vuelta is not null;
$$;
grant execute on function public.ranking_datos() to anon, authenticated;

notify pgrst, 'reload schema';
