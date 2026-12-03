-- =====================================================================
-- Spa Lili Stilo - Stock real, no-show 3 citas, anticipo 50%, pagos 20 min
-- Ejecuta en Supabase > SQL Editor. Idempotente.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 0) Utilidades
-- ---------------------------------------------------------------------
create extension if not exists pgcrypto;

create or replace function public.es_admin()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (
    select 1 from public.usuarios u
    where u.auth_id = auth.uid()
      and lower(coalesce(u.rol,'')) in ('admin','administrador')
  );
$$;
grant execute on function public.es_admin() to anon, authenticated;

-- ---------------------------------------------------------------------
-- 1) PRODUCTOS: stock real, sin NULLs
-- ---------------------------------------------------------------------
update public.productos set stock = 0 where stock is null;
update public.productos set stock_minimo = 0 where stock_minimo is null;
update public.productos set precio = 0 where precio is null;
update public.productos set nombre = coalesce(nullif(trim(nombre),''), 'Producto') where nombre is null or trim(nombre)='';
update public.productos set categoria = coalesce(nullif(trim(categoria),''), 'General') where categoria is null or trim(categoria)='';
update public.productos set activo = coalesce(activo, true) where activo is null;

alter table public.productos alter column stock set default 0;
alter table public.productos alter column stock_minimo set default 0;
alter table public.productos alter column precio set default 0;
alter table public.productos alter column activo set default true;

-- RPC atómica: descuenta stock solo si hay disponibilidad
drop function if exists public.descontar_stock(bigint, integer);
create function public.descontar_stock(p_producto_id bigint, p_cantidad integer)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  actual integer;
  nuevo integer;
  nombre_prod text;
begin
  if p_cantidad is null or p_cantidad <= 0 then
    return jsonb_build_object('ok', false, 'motivo', 'cantidad_invalida');
  end if;

  select stock, nombre into actual, nombre_prod
    from public.productos
   where id = p_producto_id
   for update;

  if not found then
    return jsonb_build_object('ok', false, 'motivo', 'producto_no_encontrado');
  end if;

  actual := coalesce(actual, 0);
  if actual < p_cantidad then
    return jsonb_build_object('ok', false, 'motivo', 'stock_insuficiente', 'stock', actual, 'nombre', nombre_prod);
  end if;

  nuevo := actual - p_cantidad;
  update public.productos set stock = nuevo where id = p_producto_id;
  return jsonb_build_object('ok', true, 'stock', nuevo, 'nombre', nombre_prod);
end;
$$;

grant execute on function public.descontar_stock(bigint, integer) to anon, authenticated;

-- ---------------------------------------------------------------------
-- 2) VENTAS / DETALLE: campos reales, sin NULLs operativos
-- ---------------------------------------------------------------------
alter table public.ventas add column if not exists expira_pago_en timestamptz;
alter table public.ventas add column if not exists pago_confirmado_en timestamptz;
alter table public.ventas add column if not exists comprobante_numero text;

update public.ventas set estado = coalesce(nullif(trim(estado),''), 'Pendiente') where estado is null or trim(estado)='';
update public.ventas set estado_pago = coalesce(nullif(trim(estado_pago),''), 'Pendiente') where estado_pago is null or trim(estado_pago)='';
update public.ventas set estado_envio = coalesce(nullif(trim(estado_envio),''), 'Preparacion') where estado_envio is null or trim(estado_envio)='';
update public.ventas set metodo_pago = coalesce(nullif(trim(metodo_pago),''), 'No definido') where metodo_pago is null or trim(metodo_pago)='';
update public.ventas set total = coalesce(total, 0) where total is null;
update public.ventas set cliente_nombre = coalesce(nullif(trim(cliente_nombre),''), 'Cliente') where cliente_nombre is null or trim(cliente_nombre)='';
update public.ventas set cliente_telefono = coalesce(nullif(trim(cliente_telefono),''), '') where cliente_telefono is null;
update public.ventas set cliente_email = coalesce(nullif(trim(cliente_email),''), '') where cliente_email is null;
update public.ventas set direccion = coalesce(nullif(trim(direccion),''), 'Recoger en spa') where direccion is null or trim(direccion)='';
update public.ventas set ciudad = coalesce(nullif(trim(ciudad),''), 'Medellin') where ciudad is null or trim(ciudad)='';
update public.ventas set cedula = coalesce(nullif(trim(cedula),''), '') where cedula is null;
update public.ventas set numero_guia = coalesce(nullif(trim(numero_guia),''), 'LILI-'||id::text) where numero_guia is null or trim(numero_guia)='';
update public.ventas set referencia_pago = coalesce(nullif(trim(referencia_pago),''), 'REF-'||id::text) where referencia_pago is null or trim(referencia_pago)='';
update public.ventas set wompi_id = coalesce(wompi_id, '') where wompi_id is null;
update public.ventas set comprobante_numero = coalesce(nullif(trim(comprobante_numero),''), 'COMP-'||id::text||'-'||to_char(coalesce(created_at, now()), 'YYYYMMDD')) where comprobante_numero is null or trim(comprobante_numero)='';

alter table public.ventas alter column total set default 0;
alter table public.ventas alter column estado set default 'Pendiente';
alter table public.ventas alter column estado_pago set default 'Pendiente';
alter table public.ventas alter column estado_envio set default 'Preparacion';
alter table public.ventas alter column metodo_pago set default 'No definido';
alter table public.ventas alter column cliente_nombre set default 'Cliente';
alter table public.ventas alter column cliente_telefono set default '';
alter table public.ventas alter column cliente_email set default '';
alter table public.ventas alter column direccion set default 'Recoger en spa';
alter table public.ventas alter column ciudad set default 'Medellin';
alter table public.ventas alter column cedula set default '';
alter table public.ventas alter column wompi_id set default '';

update public.ventas_detalle set cantidad = coalesce(cantidad, 1) where cantidad is null or cantidad <= 0;
update public.ventas_detalle set precio_unitario = coalesce(precio_unitario, 0) where precio_unitario is null;
update public.ventas_detalle set producto_nombre = coalesce(nullif(trim(producto_nombre),''), nullif(trim(nombre),''), nullif(trim(servicio_nombre),''), 'Item') where producto_nombre is null or trim(producto_nombre)='';
update public.ventas_detalle set nombre = coalesce(nullif(trim(nombre),''), nullif(trim(producto_nombre),''), nullif(trim(servicio_nombre),''), 'Item') where nombre is null or trim(nombre)='';
update public.ventas_detalle set servicio_nombre = coalesce(servicio_nombre, '') where servicio_nombre is null;

alter table public.ventas_detalle alter column cantidad set default 1;
alter table public.ventas_detalle alter column precio_unitario set default 0;
alter table public.ventas_detalle alter column nombre set default 'Item';
alter table public.ventas_detalle alter column producto_nombre set default 'Item';
alter table public.ventas_detalle alter column servicio_nombre set default '';

-- Índices útiles
create index if not exists ventas_estado_pago_idx on public.ventas(estado_pago);
create index if not exists ventas_expira_pago_idx on public.ventas(expira_pago_en) where estado_pago = 'Pendiente';
create index if not exists ventas_cliente_id_idx on public.ventas(cliente_id);

-- ---------------------------------------------------------------------
-- 3) CITAS: estados reales, sin NULLs operativos
-- ---------------------------------------------------------------------
update public.citas set estado = coalesce(nullif(trim(estado),''), 'Pendiente') where estado is null or trim(estado)='';
update public.citas set nombre = coalesce(nullif(trim(nombre),''), 'Cliente') where nombre is null or trim(nombre)='';
update public.citas set telefono = coalesce(nullif(trim(telefono),''), '') where telefono is null;
update public.citas set servicio = coalesce(nullif(trim(servicio),''), 'Servicio') where servicio is null or trim(servicio)='';
update public.citas set email = coalesce(nullif(trim(email),''), '') where email is null;
update public.citas set pago_estado = coalesce(nullif(trim(pago_estado),''), 'No requerido') where pago_estado is null or trim(pago_estado)='';
update public.citas set pago_referencia = coalesce(pago_referencia, '') where pago_referencia is null;
update public.citas set pago_wompi_id = coalesce(pago_wompi_id, '') where pago_wompi_id is null;
update public.citas set pago_monto = coalesce(pago_monto, 0) where pago_monto is null;

alter table public.citas alter column estado set default 'Pendiente';
alter table public.citas alter column nombre set default 'Cliente';
alter table public.citas alter column telefono set default '';
alter table public.citas alter column servicio set default 'Servicio';
alter table public.citas alter column email set default '';
alter table public.citas alter column pago_estado set default 'No requerido';
alter table public.citas alter column pago_referencia set default '';
alter table public.citas alter column pago_wompi_id set default '';
alter table public.citas alter column pago_monto set default 0;

-- ---------------------------------------------------------------------
-- 4) CLIENTES: estado activo/inactivo por no-show
-- ---------------------------------------------------------------------
update public.clientes set estado = coalesce(nullif(trim(estado),''), 'activo') where estado is null or trim(estado)='';
update public.clientes set nombre = coalesce(nullif(trim(nombre),''), 'Cliente') where nombre is null or trim(nombre)='';
update public.clientes set telefono = coalesce(telefono, '') where telefono is null;
update public.clientes set email = coalesce(email, '') where email is null;
update public.clientes set foto = coalesce(foto, '') where foto is null;
alter table public.clientes alter column estado set default 'activo';
alter table public.clientes alter column nombre set default 'Cliente';
alter table public.clientes alter column telefono set default '';
alter table public.clientes alter column email set default '';
alter table public.clientes alter column foto set default '';

-- Calcula incumplimientos consecutivos (más recientes primero)
create or replace function public.cliente_incumplimientos_consecutivos(p_cliente_id bigint)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  with ordenadas as (
    select lower(coalesce(estado,'')) as est
    from public.citas
    where cliente_id = p_cliente_id
      and lower(coalesce(estado,'')) in ('no asistio','no asistió','incumplida','completada','confirmada','pendiente','cancelada')
    order by coalesce(fecha, current_date) desc, coalesce(created_at, now()) desc, id desc
  ),
  marcadas as (
    select est,
           sum(case when est in ('no asistio','no asistió','incumplida') then 0 else 1 end)
             over (order by (select null) rows between unbounded preceding and current row) as corte
    from (
      select est, row_number() over () as rn from ordenadas
    ) t
  )
  select coalesce(count(*)::int, 0)
  from (
    select est, sum(case when est in ('no asistio','no asistió','incumplida') then 0 else 1 end)
      over (order by rn rows between unbounded preceding and current row) as grp, rn
    from (select est, row_number() over () rn from ordenadas) x
  ) y
  where est in ('no asistio','no asistió','incumplida') and grp = 0;
$$;

-- Versión robusta usando recorrido ordenado
create or replace function public.cliente_incumplimientos_consecutivos(p_cliente_id bigint)
returns integer
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  r record;
  conteo integer := 0;
begin
  for r in
    select lower(coalesce(estado,'')) as est
    from public.citas
    where cliente_id = p_cliente_id
      and fecha is not null
    order by fecha desc, coalesce(created_at, now()) desc, id desc
  loop
    if r.est in ('no asistio','no asistió','incumplida') then
      conteo := conteo + 1;
    elsif r.est in ('completada','confirmada','pendiente') then
      exit; -- rompe la racha
    else
      -- cancelada u otros estados no rompen ni suman la racha de no-show
      continue;
    end if;
  end loop;
  return conteo;
end;
$$;

grant execute on function public.cliente_incumplimientos_consecutivos(bigint) to anon, authenticated;

create or replace function public.aplicar_bloqueo_incumplimientos()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  n integer;
begin
  if new.cliente_id is null then return new; end if;
  if lower(coalesce(new.estado,'')) in ('no asistio','no asistió','incumplida') then
    n := public.cliente_incumplimientos_consecutivos(new.cliente_id);
    if n >= 3 then
      update public.clientes set estado = 'inactivo' where id = new.cliente_id;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_citas_bloqueo_incumplimientos on public.citas;
create trigger trg_citas_bloqueo_incumplimientos
after insert or update of estado on public.citas
for each row execute function public.aplicar_bloqueo_incumplimientos();

-- ---------------------------------------------------------------------
-- 5) Reserva de citas: bloquear cliente inactivo y exigir anticipo 50%
-- ---------------------------------------------------------------------
create or replace function public.cliente_puede_agendar(p_cliente_id bigint)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  est text;
  n integer;
begin
  select lower(coalesce(estado,'activo')) into est from public.clientes where id = p_cliente_id;
  if not found then
    return jsonb_build_object('ok', true, 'estado', 'nuevo');
  end if;
  n := public.cliente_incumplimientos_consecutivos(p_cliente_id);
  if est = 'inactivo' or n >= 3 then
    return jsonb_build_object('ok', false, 'motivo', 'cliente_inactivo', 'incumplimientos', n);
  end if;
  return jsonb_build_object('ok', true, 'estado', est, 'incumplimientos', n);
end;
$$;

grant execute on function public.cliente_puede_agendar(bigint) to anon, authenticated;

-- Configurar anticipo al 50% por defecto (el negocio puede cambiarlo luego, pero debe existir)
update public.configuracion_negocio
set anticipo_activo = true,
    anticipo_porcentaje = case when coalesce(anticipo_porcentaje,0) < 50 then 50 else anticipo_porcentaje end
where id = 1;

-- ---------------------------------------------------------------------
-- 6) Pedidos de productos: expiran en 20 minutos si no se pagan
-- ---------------------------------------------------------------------
create or replace function public.marcar_ventas_expiradas()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  n integer := 0;
begin
  update public.ventas
     set estado_pago = 'Expirado',
         estado = 'Cancelada'
   where lower(coalesce(estado_pago,'')) = 'pendiente'
     and expira_pago_en is not null
     and expira_pago_en < now()
     and lower(coalesce(metodo_pago,'')) not in ('efectivo', 'efectivo en tienda', 'pago en tienda');
  get diagnostics n = row_count;
  return n;
end;
$$;

grant execute on function public.marcar_ventas_expiradas() to anon, authenticated;

-- Al confirmar pago, marcar comprobante y fecha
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
  estado_norm text := coalesce(nullif(trim(p_estado),''), 'Pendiente');
begin
  update public.ventas
     set estado_pago = estado_norm,
         wompi_id = coalesce(nullif(p_wompi_id,''), wompi_id),
         pago_confirmado_en = case when lower(estado_norm) = 'aprobado' then coalesce(pago_confirmado_en, now()) else pago_confirmado_en end,
         comprobante_numero = case when lower(estado_norm) = 'aprobado' then coalesce(nullif(comprobante_numero,''), 'COMP-'||id::text||'-'||to_char(now(),'YYYYMMDDHH24MISS')) else comprobante_numero end,
         estado = case when lower(estado_norm) = 'aprobado' then 'Confirmada' when lower(estado_norm) in ('rechazado','expirado','anulado','error') then 'Cancelada' else estado end
   where referencia_pago = p_reference;
  get diagnostics ventas_actualizadas = row_count;

  update public.citas
     set pago_estado = estado_norm,
         pago_wompi_id = coalesce(nullif(p_wompi_id,''), pago_wompi_id),
         estado = case when lower(estado_norm) = 'aprobado' then 'Confirmada' when lower(estado_norm) in ('rechazado','expirado','anulado','error') then 'Cancelada' else estado end
   where pago_referencia = p_reference;
  get diagnostics citas_actualizadas = row_count;

  return jsonb_build_object('ok', true, 'ventas', ventas_actualizadas, 'citas', citas_actualizadas, 'estado', estado_norm);
end;
$$;

revoke all on function public.confirmar_pago_referencia(text, text, text) from public;
revoke all on function public.confirmar_pago_referencia(text, text, text) from anon, authenticated;
grant execute on function public.confirmar_pago_referencia(text, text, text) to service_role;

-- Vista/consulta de comprobante por referencia (para clienta/admin)
create or replace function public.comprobante_pago_publico(p_reference text)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare v record; c record;
begin
  if coalesce(trim(p_reference),'') = '' then
    return jsonb_build_object('ok', false, 'motivo', 'referencia_invalida');
  end if;

  select id, cliente_nombre, cliente_email, cliente_telefono, total, metodo_pago, estado_pago,
         referencia_pago, wompi_id, comprobante_numero, pago_confirmado_en, created_at, estado_envio, numero_guia
    into v from public.ventas where referencia_pago = p_reference limit 1;
  if found then
    return jsonb_build_object(
      'ok', true, 'tipo', 'venta', 'id', v.id, 'cliente', coalesce(v.cliente_nombre,'Cliente'),
      'email', coalesce(v.cliente_email,''), 'telefono', coalesce(v.cliente_telefono,''),
      'total', coalesce(v.total,0), 'metodo', coalesce(v.metodo_pago,''), 'estado', coalesce(v.estado_pago,'Pendiente'),
      'referencia', coalesce(v.referencia_pago,''), 'wompiId', coalesce(v.wompi_id,''),
      'comprobante', coalesce(v.comprobante_numero,''), 'fecha', v.pago_confirmado_en,
      'creado', v.created_at, 'estadoEnvio', coalesce(v.estado_envio,''), 'guia', coalesce(v.numero_guia,'')
    );
  end if;

  select id, nombre, email, telefono, pago_monto, pago_estado, pago_referencia, pago_wompi_id, created_at, servicio, fecha, hora
    into c from public.citas where pago_referencia = p_reference limit 1;
  if found then
    return jsonb_build_object(
      'ok', true, 'tipo', 'cita', 'id', c.id, 'cliente', coalesce(c.nombre,'Cliente'),
      'email', coalesce(c.email,''), 'telefono', coalesce(c.telefono,''),
      'total', coalesce(c.pago_monto,0), 'metodo', 'Wompi', 'estado', coalesce(c.pago_estado,'Pendiente'),
      'referencia', coalesce(c.pago_referencia,''), 'wompiId', coalesce(c.pago_wompi_id,''),
      'comprobante', 'COMP-CITA-'||c.id::text, 'fecha', c.created_at, 'creado', c.created_at,
      'servicio', coalesce(c.servicio,''), 'citaFecha', c.fecha, 'citaHora', coalesce(c.hora,'')
    );
  end if;

  return jsonb_build_object('ok', false, 'motivo', 'sin_coincidencias');
end;
$$;

grant execute on function public.comprobante_pago_publico(text) to anon, authenticated;

-- ---------------------------------------------------------------------
-- 7) Realtime / comprobantes visibles
-- ---------------------------------------------------------------------
do $$
begin
  begin alter publication supabase_realtime add table public.ventas; exception when others then null; end;
  begin alter publication supabase_realtime add table public.citas; exception when others then null; end;
  begin alter publication supabase_realtime add table public.clientes; exception when others then null; end;
end $$;


-- ---------------------------------------------------------------------
-- 8) AUDITORIA: registrar movimientos reales
-- ---------------------------------------------------------------------
create or replace function public.registrar_auditoria()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  detalle_txt text;
  usuario_txt text;
begin
  usuario_txt := coalesce(auth.jwt() ->> 'email', current_user, 'sistema');
  if tg_op = 'DELETE' then
    detalle_txt := 'Se elimino un registro en ' || tg_table_name || ' (id=' || coalesce(old.id::text,'?') || ')';
    insert into public.auditoria(fecha, accion, tabla, detalle, usuario, created_at, creado_en)
    values (now(), 'DELETE', tg_table_name, detalle_txt, usuario_txt, now(), now());
    return old;
  elsif tg_op = 'INSERT' then
    detalle_txt := 'Se creo un registro en ' || tg_table_name || ' (id=' || coalesce(new.id::text,'?') || ')';
    insert into public.auditoria(fecha, accion, tabla, detalle, usuario, created_at, creado_en)
    values (now(), 'INSERT', tg_table_name, detalle_txt, usuario_txt, now(), now());
    return new;
  else
    detalle_txt := 'Se actualizo un registro en ' || tg_table_name || ' (id=' || coalesce(new.id::text,'?') || ')';
    insert into public.auditoria(fecha, accion, tabla, detalle, usuario, created_at, creado_en)
    values (now(), 'UPDATE', tg_table_name, detalle_txt, usuario_txt, now(), now());
    return new;
  end if;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['ventas','ventas_detalle','citas','clientes','productos','servicios','empleados','configuracion_negocio']
  loop
    execute format('drop trigger if exists trg_auditoria_%I on public.%I', t, t);
    execute format('create trigger trg_auditoria_%I after insert or update or delete on public.%I for each row execute function public.registrar_auditoria()', t, t);
  end loop;
end $$;
