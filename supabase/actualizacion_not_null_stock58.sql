-- ============================================================
-- NOT NULL seguros + limite de stock 58 por producto
-- Ejecutar en Supabase SQL Editor
-- ============================================================

-- 1) Backfill de nulos (seguro ejecutar varias veces)
update public.productos set nombre = coalesce(nullif(trim(nombre),''), 'Producto') where nombre is null or trim(nombre)='';
update public.productos set precio = coalesce(precio, 0) where precio is null;
update public.productos set stock = 0 where stock is null;
update public.productos set stock_minimo = 0 where stock_minimo is null;
update public.productos set activo = coalesce(activo, true) where activo is null;
update public.productos set categoria = coalesce(nullif(trim(categoria),''), 'General') where categoria is null or trim(categoria)='';
update public.productos set imagen = coalesce(imagen, '') where imagen is null;
update public.productos set stock = 58 where stock > 58;
update public.productos set stock = 0 where stock < 0;

update public.ventas set total = coalesce(total, 0) where total is null;
update public.ventas set fecha = coalesce(fecha, created_at, now()) where fecha is null;
update public.ventas set created_at = coalesce(created_at, now()) where created_at is null;
update public.ventas set creado_en = coalesce(creado_en, created_at, now()) where creado_en is null;
update public.ventas set metodo_pago = coalesce(nullif(trim(metodo_pago),''), 'No definido') where metodo_pago is null or trim(metodo_pago)='';
update public.ventas set estado = coalesce(nullif(trim(estado),''), 'Pendiente') where estado is null or trim(estado)='';
update public.ventas set cliente_nombre = coalesce(nullif(trim(cliente_nombre),''), 'Cliente') where cliente_nombre is null or trim(cliente_nombre)='';
update public.ventas set cliente_telefono = coalesce(cliente_telefono, '') where cliente_telefono is null;
update public.ventas set cliente_email = coalesce(cliente_email, '') where cliente_email is null;
update public.ventas set direccion = coalesce(nullif(trim(direccion),''), 'Recoger en spa') where direccion is null or trim(direccion)='';
update public.ventas set cedula = coalesce(cedula, '') where cedula is null;
update public.ventas set ciudad = coalesce(nullif(trim(ciudad),''), 'Medellin') where ciudad is null or trim(ciudad)='';
update public.ventas set estado_envio = coalesce(nullif(trim(estado_envio),''), 'Preparacion') where estado_envio is null or trim(estado_envio)='';
update public.ventas set numero_guia = coalesce(nullif(trim(numero_guia),''), 'LILI-'||id::text) where numero_guia is null or trim(numero_guia)='';
update public.ventas set estado_pago = coalesce(nullif(trim(estado_pago),''), 'Pendiente') where estado_pago is null or trim(estado_pago)='';
update public.ventas set referencia_pago = coalesce(nullif(trim(referencia_pago),''), 'REF-'||id::text) where referencia_pago is null or trim(referencia_pago)='';
update public.ventas set wompi_id = coalesce(wompi_id, '') where wompi_id is null;
update public.ventas set comprobante_numero = coalesce(nullif(trim(comprobante_numero),''), 'COMP-'||id::text) where comprobante_numero is null or trim(comprobante_numero)='';

update public.ventas_detalle set cantidad = 1 where cantidad is null or cantidad <= 0;
update public.ventas_detalle set precio_unitario = coalesce(precio_unitario, 0) where precio_unitario is null;
update public.ventas_detalle set producto_nombre = coalesce(nullif(trim(producto_nombre),''), nullif(trim(nombre),''), nullif(trim(servicio_nombre),''), 'Producto') where producto_nombre is null or trim(producto_nombre)='';
update public.ventas_detalle set nombre = coalesce(nullif(trim(nombre),''), nullif(trim(producto_nombre),''), 'Producto') where nombre is null or trim(nombre)='';
update public.ventas_detalle set servicio_nombre = coalesce(servicio_nombre, '') where servicio_nombre is null;
update public.ventas_detalle set created_at = coalesce(created_at, now()) where created_at is null;

update public.citas set nombre = coalesce(nullif(trim(nombre),''), 'Cliente') where nombre is null or trim(nombre)='';
update public.citas set telefono = coalesce(telefono, '') where telefono is null;
update public.citas set servicio = coalesce(nullif(trim(servicio),''), 'Servicio') where servicio is null or trim(servicio)='';
update public.citas set estado = coalesce(nullif(trim(estado),''), 'Pendiente') where estado is null or trim(estado)='';
update public.citas set created_at = coalesce(created_at, now()) where created_at is null;
update public.citas set pago_estado = coalesce(nullif(trim(pago_estado),''), 'No requerido') where pago_estado is null or trim(pago_estado)='';
update public.citas set pago_referencia = coalesce(pago_referencia, '') where pago_referencia is null;
update public.citas set pago_monto = coalesce(pago_monto, 0) where pago_monto is null;
update public.citas set email = coalesce(email, '') where email is null;
update public.citas set pago_wompi_id = coalesce(pago_wompi_id, '') where pago_wompi_id is null;

update public.clientes set nombre = coalesce(nullif(trim(nombre),''), 'Cliente') where nombre is null or trim(nombre)='';
update public.clientes set telefono = coalesce(telefono, '') where telefono is null;
update public.clientes set created_at = coalesce(created_at, now()) where created_at is null;
update public.clientes set email = coalesce(email, '') where email is null;
update public.clientes set estado = coalesce(nullif(trim(estado),''), 'activo') where estado is null or trim(estado)='';
update public.clientes set foto = coalesce(foto, '') where foto is null;

update public.empleados set nombre = coalesce(nullif(trim(nombre),''), 'Empleado') where nombre is null or trim(nombre)='';
update public.empleados set cargo = coalesce(cargo, '') where cargo is null;
update public.empleados set telefono = coalesce(telefono, '') where telefono is null;
update public.empleados set imagen = coalesce(imagen, '') where imagen is null;
update public.empleados set especialidad = coalesce(especialidad, '') where especialidad is null;
update public.empleados set activo = coalesce(activo, true) where activo is null;
update public.empleados set estado = coalesce(nullif(trim(estado),''), 'activo') where estado is null or trim(estado)='';

update public.servicios set nombre = coalesce(nullif(trim(nombre),''), 'Servicio') where nombre is null or trim(nombre)='';
update public.servicios set descripcion = coalesce(descripcion, '') where descripcion is null;
update public.servicios set precio = coalesce(precio, 0) where precio is null;
update public.servicios set duracion = coalesce(duracion, '') where duracion is null;
update public.servicios set imagen = coalesce(imagen, '') where imagen is null;
update public.servicios set categoria = coalesce(categoria, '') where categoria is null;
update public.servicios set activo = coalesce(activo, true) where activo is null;
update public.servicios set duracion_minutos = coalesce(duracion_minutos, 60) where duracion_minutos is null;

-- 2) Defaults (para que futuros inserts no creen NULL)
alter table public.productos alter column stock set default 0;
alter table public.productos alter column stock_minimo set default 0;
alter table public.productos alter column activo set default true;
alter table public.productos alter column categoria set default 'General';
alter table public.productos alter column imagen set default '';

alter table public.ventas alter column total set default 0;
alter table public.ventas alter column fecha set default now();
alter table public.ventas alter column created_at set default now();
alter table public.ventas alter column creado_en set default now();
alter table public.ventas alter column metodo_pago set default 'No definido';
alter table public.ventas alter column estado set default 'Pendiente';
alter table public.ventas alter column cliente_nombre set default 'Cliente';
alter table public.ventas alter column cliente_telefono set default '';
alter table public.ventas alter column cliente_email set default '';
alter table public.ventas alter column direccion set default 'Recoger en spa';
alter table public.ventas alter column cedula set default '';
alter table public.ventas alter column ciudad set default 'Medellin';
alter table public.ventas alter column estado_envio set default 'Preparacion';
alter table public.ventas alter column numero_guia set default '';
alter table public.ventas alter column estado_pago set default 'Pendiente';
alter table public.ventas alter column referencia_pago set default '';
alter table public.ventas alter column wompi_id set default '';
alter table public.ventas alter column comprobante_numero set default '';

alter table public.ventas_detalle alter column cantidad set default 1;
alter table public.ventas_detalle alter column precio_unitario set default 0;
alter table public.ventas_detalle alter column producto_nombre set default 'Producto';
alter table public.ventas_detalle alter column nombre set default 'Producto';
alter table public.ventas_detalle alter column servicio_nombre set default '';
alter table public.ventas_detalle alter column created_at set default now();

alter table public.citas alter column nombre set default 'Cliente';
alter table public.citas alter column telefono set default '';
alter table public.citas alter column servicio set default 'Servicio';
alter table public.citas alter column estado set default 'Pendiente';
alter table public.citas alter column created_at set default now();
alter table public.citas alter column pago_estado set default 'No requerido';
alter table public.citas alter column pago_referencia set default '';
alter table public.citas alter column pago_monto set default 0;
alter table public.citas alter column email set default '';
alter table public.citas alter column pago_wompi_id set default '';

alter table public.clientes alter column nombre set default 'Cliente';
alter table public.clientes alter column telefono set default '';
alter table public.clientes alter column created_at set default now();
alter table public.clientes alter column email set default '';
alter table public.clientes alter column estado set default 'activo';
alter table public.clientes alter column foto set default '';

alter table public.empleados alter column nombre set default 'Empleado';
alter table public.empleados alter column cargo set default '';
alter table public.empleados alter column telefono set default '';
alter table public.empleados alter column imagen set default '';
alter table public.empleados alter column especialidad set default '';
alter table public.empleados alter column activo set default true;
alter table public.empleados alter column estado set default 'activo';

alter table public.servicios alter column nombre set default 'Servicio';
alter table public.servicios alter column descripcion set default '';
alter table public.servicios alter column precio set default 0;
alter table public.servicios alter column duracion set default '';
alter table public.servicios alter column imagen set default '';
alter table public.servicios alter column categoria set default '';
alter table public.servicios alter column activo set default true;
alter table public.servicios alter column duracion_minutos set default 60;

-- 3) NOT NULL seguros (columnas con backfill + default/valor)
alter table public.productos alter column nombre set not null;
alter table public.productos alter column precio set not null;
alter table public.productos alter column stock set not null;
alter table public.productos alter column stock_minimo set not null;
alter table public.productos alter column activo set not null;
alter table public.productos alter column categoria set not null;
alter table public.productos alter column imagen set not null;
alter table public.productos alter column created_at set not null;

alter table public.ventas alter column total set not null;
alter table public.ventas alter column fecha set not null;
alter table public.ventas alter column created_at set not null;
alter table public.ventas alter column creado_en set not null;
alter table public.ventas alter column metodo_pago set not null;
alter table public.ventas alter column estado set not null;
alter table public.ventas alter column cliente_nombre set not null;
alter table public.ventas alter column cliente_telefono set not null;
alter table public.ventas alter column cliente_email set not null;
alter table public.ventas alter column direccion set not null;
alter table public.ventas alter column cedula set not null;
alter table public.ventas alter column ciudad set not null;
alter table public.ventas alter column estado_envio set not null;
alter table public.ventas alter column numero_guia set not null;
alter table public.ventas alter column estado_pago set not null;
alter table public.ventas alter column referencia_pago set not null;
alter table public.ventas alter column wompi_id set not null;
alter table public.ventas alter column comprobante_numero set not null;

alter table public.ventas_detalle alter column venta_id set not null;
alter table public.ventas_detalle alter column cantidad set not null;
alter table public.ventas_detalle alter column precio_unitario set not null;
alter table public.ventas_detalle alter column producto_nombre set not null;
alter table public.ventas_detalle alter column nombre set not null;
alter table public.ventas_detalle alter column servicio_nombre set not null;
alter table public.ventas_detalle alter column created_at set not null;

alter table public.citas alter column nombre set not null;
alter table public.citas alter column telefono set not null;
alter table public.citas alter column servicio set not null;
alter table public.citas alter column estado set not null;
alter table public.citas alter column created_at set not null;
alter table public.citas alter column pago_estado set not null;
alter table public.citas alter column pago_referencia set not null;
alter table public.citas alter column pago_monto set not null;
alter table public.citas alter column email set not null;
alter table public.citas alter column pago_wompi_id set not null;

alter table public.clientes alter column nombre set not null;
alter table public.clientes alter column telefono set not null;
alter table public.clientes alter column created_at set not null;
alter table public.clientes alter column email set not null;
alter table public.clientes alter column estado set not null;
alter table public.clientes alter column foto set not null;

alter table public.empleados alter column nombre set not null;
alter table public.empleados alter column cargo set not null;
alter table public.empleados alter column telefono set not null;
alter table public.empleados alter column imagen set not null;
alter table public.empleados alter column especialidad set not null;
alter table public.empleados alter column activo set not null;
alter table public.empleados alter column estado set not null;

alter table public.servicios alter column nombre set not null;
alter table public.servicios alter column descripcion set not null;
alter table public.servicios alter column precio set not null;
alter table public.servicios alter column duracion set not null;
alter table public.servicios alter column imagen set not null;
alter table public.servicios alter column categoria set not null;
alter table public.servicios alter column activo set not null;
alter table public.servicios alter column duracion_minutos set not null;

-- 4) Limite de stock por producto: maximo 58
alter table public.productos drop constraint if exists productos_stock_rango_chk;
alter table public.productos add constraint productos_stock_rango_chk check (stock >= 0 and stock <= 58);

alter table public.productos drop constraint if exists productos_stock_minimo_rango_chk;
alter table public.productos add constraint productos_stock_minimo_rango_chk check (stock_minimo >= 0 and stock_minimo <= 58);
