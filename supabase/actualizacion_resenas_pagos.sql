-- =====================================================================
-- Spa Lili Stilo - Reseñas públicas, pagos reales y estados de venta
-- Ejecuta este archivo completo en Supabase > SQL Editor.
-- Es idempotente: puedes correrlo varias veces sin romper nada.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1) Utilidades: administrador y pgcrypto para firmar pagos
-- ---------------------------------------------------------------------
create extension if not exists pgcrypto;

create or replace function public.es_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.usuarios u
    where u.auth_id = auth.uid()
      and lower(coalesce(u.rol, '')) in ('admin', 'administrador')
  );
$$;

grant execute on function public.es_admin() to anon, authenticated;

-- ---------------------------------------------------------------------
-- 2) Reseñas: cualquiera puede leer y publicar; solo admin modera
-- ---------------------------------------------------------------------
alter table public.resenas add column if not exists nombre text;
alter table public.resenas enable row level security;

drop policy if exists "resenas_lectura_publica" on public.resenas;
create policy "resenas_lectura_publica"
  on public.resenas for select
  using (true);

drop policy if exists "resenas_insercion_publica" on public.resenas;
create policy "resenas_insercion_publica"
  on public.resenas for insert
  to anon, authenticated
  with check (
    length(trim(coalesce(nombre, ''))) >= 2
    and calificacion between 1 and 5
    and length(trim(coalesce(comentario, ''))) >= 3
  );

drop policy if exists "resenas_admin_actualiza" on public.resenas;
create policy "resenas_admin_actualiza"
  on public.resenas for update
  to authenticated
  using (public.es_admin())
  with check (public.es_admin());

drop policy if exists "resenas_admin_elimina" on public.resenas;
create policy "resenas_admin_elimina"
  on public.resenas for delete
  to authenticated
  using (public.es_admin());

-- Necesario para que Realtime entregue también los DELETE
alter table public.resenas replica identity full;

-- ---------------------------------------------------------------------
-- 3) Ventas: datos de envío y estado real del pago
-- ---------------------------------------------------------------------
alter table public.ventas add column if not exists cedula text;
alter table public.ventas add column if not exists ciudad text;
alter table public.ventas add column if not exists estado_envio text default 'Empaquetado';
alter table public.ventas add column if not exists numero_guia text;
alter table public.ventas add column if not exists estado_pago text default 'Pendiente';
alter table public.ventas add column if not exists referencia_pago text;
alter table public.ventas add column if not exists wompi_id text;

create unique index if not exists ventas_referencia_pago_key
  on public.ventas (referencia_pago)
  where referencia_pago is not null;

alter table public.ventas enable row level security;

drop policy if exists "ventas_admin_actualiza" on public.ventas;
create policy "ventas_admin_actualiza"
  on public.ventas for update
  to authenticated
  using (public.es_admin())
  with check (public.es_admin());

-- ---------------------------------------------------------------------
-- 4) Citas: estado real del pago / anticipo
-- ---------------------------------------------------------------------
alter table public.citas add column if not exists pago_estado text default 'No requerido';
alter table public.citas add column if not exists pago_referencia text;
alter table public.citas add column if not exists pago_monto numeric;
alter table public.citas add column if not exists pago_wompi_id text;

create index if not exists citas_pago_referencia_idx
  on public.citas (pago_referencia)
  where pago_referencia is not null;

-- ---------------------------------------------------------------------
-- 5) Configuración de Wompi (llaves para el checkout real)
-- ---------------------------------------------------------------------
alter table public.configuracion_negocio add column if not exists wompi_integrity_key text;
alter table public.configuracion_negocio add column if not exists wompi_events_key text;
alter table public.configuracion_negocio add column if not exists wompi_activo boolean default false;
alter table public.configuracion_negocio add column if not exists wompi_modo text default 'sandbox';

-- ---------------------------------------------------------------------
-- 6) Funciones de pago
-- ---------------------------------------------------------------------

-- Devuelve SOLO información pública de la configuración de Wompi.
-- Nunca devuelve la llave de integridad ni la de eventos.
create or replace function public.wompi_estado_config()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  cfg record;
begin
  select wompi_activo, wompi_public_key, wompi_integrity_key, wompi_events_key, wompi_modo
    into cfg
    from public.configuracion_negocio
   where id = 1;

  if cfg is null then
    return jsonb_build_object('ok', false, 'motivo', 'sin_configuracion');
  end if;

  return jsonb_build_object(
    'ok', true,
    'activo', coalesce(cfg.wompi_activo, false),
    'publicKey', coalesce(cfg.wompi_public_key, ''),
    'integrityConfigured', length(trim(coalesce(cfg.wompi_integrity_key, ''))) > 0,
    'eventsConfigured', length(trim(coalesce(cfg.wompi_events_key, ''))) > 0,
    'mode', coalesce(cfg.wompi_modo, 'sandbox')
  );
end;
$$;

grant execute on function public.wompi_estado_config() to anon, authenticated;

-- Firma un checkout de Wompi desde el servidor.
-- La llave de integridad NUNCA se expone al navegador: solo se devuelve
-- la firma SHA256 de esta referencia y este monto.
create or replace function public.wompi_firma_checkout(
  p_reference text,
  p_amount_cents bigint,
  p_currency text default 'COP'
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, extensions
as $$
declare
  cfg record;
  firma text;
begin
  if coalesce(trim(p_reference), '') = '' then
    return jsonb_build_object('ok', false, 'motivo', 'referencia_invalida');
  end if;
  if p_amount_cents is null or p_amount_cents <= 0 then
    return jsonb_build_object('ok', false, 'motivo', 'monto_invalido');
  end if;

  select wompi_activo, wompi_public_key, wompi_integrity_key, wompi_modo
    into cfg
    from public.configuracion_negocio
   where id = 1;

  if cfg is null then
    return jsonb_build_object('ok', false, 'motivo', 'sin_configuracion');
  end if;
  if coalesce(cfg.wompi_activo, false) = false then
    return jsonb_build_object('ok', false, 'motivo', 'wompi_inactivo');
  end if;
  if length(trim(coalesce(cfg.wompi_public_key, ''))) = 0
     or length(trim(coalesce(cfg.wompi_integrity_key, ''))) = 0 then
    return jsonb_build_object('ok', false, 'motivo', 'llaves_incompletas');
  end if;

  firma := encode(
    digest(
      p_reference || p_amount_cents::text || upper(coalesce(p_currency, 'COP')) || cfg.wompi_integrity_key,
      'sha256'
    ),
    'hex'
  );

  return jsonb_build_object(
    'ok', true,
    'reference', p_reference,
    'amountInCents', p_amount_cents,
    'currency', upper(coalesce(p_currency, 'COP')),
    'publicKey', cfg.wompi_public_key,
    'signature', firma,
    'mode', coalesce(cfg.wompi_modo, 'sandbox')
  );
end;
$$;

grant execute on function public.wompi_firma_checkout(text, bigint, text) to anon, authenticated;

-- Consulta pública del estado de un pago (solo por referencia exacta).
-- Sirve para la página de regreso desde Wompi, sin exponer toda la tabla.
create or replace function public.estado_pago_publico(p_reference text)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v record;
  c record;
begin
  if coalesce(trim(p_reference), '') = '' then
    return jsonb_build_object('ok', false, 'motivo', 'referencia_invalida');
  end if;

  select id, estado_pago, referencia_pago, wompi_id, total
    into v
    from public.ventas
   where referencia_pago = p_reference
   limit 1;

  if v is not null then
    return jsonb_build_object(
      'ok', true, 'tipo', 'venta', 'id', v.id, 'estado', coalesce(v.estado_pago, 'Pendiente'),
      'referencia', v.referencia_pago, 'wompiId', v.wompi_id, 'total', v.total
    );
  end if;

  select id, pago_estado, pago_referencia, pago_wompi_id, pago_monto
    into c
    from public.citas
   where pago_referencia = p_reference
   limit 1;

  if c is not null then
    return jsonb_build_object(
      'ok', true, 'tipo', 'cita', 'id', c.id, 'estado', coalesce(c.pago_estado, 'Pendiente'),
      'referencia', c.pago_referencia, 'wompiId', c.pago_wompi_id, 'total', c.pago_monto
    );
  end if;

  return jsonb_build_object('ok', false, 'motivo', 'sin_coincidencias');
end;
$$;

grant execute on function public.estado_pago_publico(text) to anon, authenticated;

-- Actualiza el pago por referencia. SOLO la puede ejecutar el service_role
-- (por ejemplo, la Edge Function que recibe los eventos de Wompi).
-- Así nadie puede marcar un pago como aprobado desde el navegador.
create or replace function public.confirmar_pago_referencia(
  p_reference text,
  p_estado text,
  p_wompi_id text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  ventas_actualizadas int := 0;
  citas_actualizadas int := 0;
begin
  update public.ventas
     set estado_pago = p_estado,
         wompi_id = coalesce(p_wompi_id, wompi_id)
   where referencia_pago = p_reference;
  get diagnostics ventas_actualizadas = row_count;

  update public.citas
     set pago_estado = p_estado,
         pago_wompi_id = coalesce(p_wompi_id, pago_wompi_id),
         estado = case when p_estado = 'Aprobado' then 'Confirmada' else estado end
   where pago_referencia = p_reference;
  get diagnostics citas_actualizadas = row_count;

  return jsonb_build_object(
    'ok', true,
    'ventas', ventas_actualizadas,
    'citas', citas_actualizadas
  );
end;
$$;

revoke all on function public.confirmar_pago_referencia(text, text, text) from public;
revoke all on function public.confirmar_pago_referencia(text, text, text) from anon, authenticated;
grant execute on function public.confirmar_pago_referencia(text, text, text) to service_role;

-- ---------------------------------------------------------------------
-- 7) Realtime para que el panel de admin se actualice solo
-- ---------------------------------------------------------------------
do $$
begin
  begin
    alter publication supabase_realtime add table public.resenas;
  exception when others then null;
  end;

  begin
    alter publication supabase_realtime add table public.ventas;
  exception when others then null;
  end;

  begin
    alter publication supabase_realtime add table public.citas;
  exception when others then null;
  end;
end $$;

-- ---------------------------------------------------------------------
-- 8) Verificación rápida (opcional): debe devolver las columnas nuevas
-- ---------------------------------------------------------------------
-- select column_name from information_schema.columns
--  where table_schema = 'public' and table_name = 'ventas'
--    and column_name in ('estado_pago','referencia_pago','wompi_id','estado_envio','numero_guia','ciudad','cedula');
--
-- select column_name from information_schema.columns
--  where table_schema = 'public' and table_name = 'citas'
--    and column_name in ('pago_estado','pago_referencia','pago_monto','pago_wompi_id');
