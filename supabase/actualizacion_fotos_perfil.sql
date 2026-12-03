-- ═══════════════════════════════════════════════════════════════════════════
-- FOTOS DE PERFIL (una sola vez)
-- Spa Lili Stilo — Supabase
--
-- Qué hace:
--   1) Agrega la columna clientes.foto (guarda la foto REAL de la clienta:
--      URL del bucket si Storage está disponible, o la imagen comprimida).
--   2) Escribe en empleados.imagen la ruta real de cada foto del equipo
--      (los archivos viven en frontend/public/img).
--   3) Crea el bucket público "fotos-perfil" de Supabase Storage con sus
--      permisos: cualquiera puede ver, solo quien inició sesión puede subir.
--
-- Cómo ejecutarlo: Supabase → SQL Editor → New query → pegar este archivo → Run.
-- (Igual que supabase/actualizacion_resenas_pagos.sql)
-- ═══════════════════════════════════════════════════════════════════════════

-- ── 1) Columna para la foto de la clienta ──────────────────────────────────
alter table public.clientes add column if not exists foto text;

-- El teléfono deja de ser obligatorio: hay clientas que comparten el número con
-- otra familia y el registro/la foto no deben fallar por eso.
alter table public.clientes alter column telefono drop not null;

comment on column public.clientes.foto is
  'Foto de perfil de la clienta: URL pública del bucket fotos-perfil o imagen JPEG comprimida (data URI).';

-- ── 2) Fotos reales del equipo en la tabla empleadas ───────────────────────
-- Lili es la administradora: su perfil (y su avatar) siempre usa el logo.
update public.empleados set imagen = 'img/Rol/logo2.png'                    where id = 1;  -- Lili (admin)
update public.empleados set imagen = 'img/Trabajadoras-Perfil/Estefania.png' where id = 2; -- Stefania
update public.empleados set imagen = 'img/Trabajadoras-Perfil/Sara.png'      where id = 3;  -- Sara
update public.empleados set imagen = 'img/Trabajadoras-Perfil/Laura.png'     where id = 4;  -- Laura
update public.empleados set imagen = 'img/Trabajadoras-Perfil/Juliana.png'   where id = 5;  -- Juliana
update public.empleados set imagen = 'img/Rol/Admin.png'                     where id = 10; -- Laura Gomez
update public.empleados set imagen = 'img/Rol/manicurista.png'               where id = 11; -- Ana Torres
update public.empleados set imagen = 'img/Rol/Especialista-Color.png'        where id = 12; -- Camila Diaz
update public.empleados set imagen = 'img/Trabajadoras-Perfil/Ejemplo.png'   where id = 13; -- Andrea Morales

-- ── 3) Bucket público para las fotos de perfil ─────────────────────────────
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('fotos-perfil', 'fotos-perfil', true, 5242880, array['image/png','image/jpeg','image/webp'])
on conflict (id) do nothing;

-- ── 4) Permisos del bucket ─────────────────────────────────────────────────
-- Lectura pública (la foto se muestra en la web); subir/borrar solo con sesión.
do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'fotos perfil lectura publica'
  ) then
    create policy "fotos perfil lectura publica" on storage.objects
      for select using (bucket_id = 'fotos-perfil');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'fotos perfil subida'
  ) then
    create policy "fotos perfil subida" on storage.objects
      for insert to authenticated with check (bucket_id = 'fotos-perfil');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'fotos perfil actualizacion'
  ) then
    create policy "fotos perfil actualizacion" on storage.objects
      for update to authenticated using (bucket_id = 'fotos-perfil');
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'storage' and tablename = 'objects'
      and policyname = 'fotos perfil borrado'
  ) then
    create policy "fotos perfil borrado" on storage.objects
      for delete to authenticated using (bucket_id = 'fotos-perfil');
  end if;
end $$;

-- ── Listo ──────────────────────────────────────────────────────────────────
-- Verificación:
--   select id, nombre, imagen from public.empleados order by id;
--   select id, email, foto from public.clientes order by id desc limit 5;
--   select id, name, public from storage.buckets where id = 'fotos-perfil';
