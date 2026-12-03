-- Schema completo (generado desde la BD real) - Spa Lili Stilo
-- Seguro de re-ejecutar: usa CREATE TABLE IF NOT EXISTS.
-- NOTA: Revisa PKs/FKs/índices; este archivo es una base generada desde information_schema.
-- Generado: 2026-12-03

CREATE TABLE IF NOT EXISTS public.auditoria (
  id bigint NOT NULL,
  fecha timestamptz DEFAULT now(),
  accion text,
  tabla text,
  detalle text,
  usuario text,
  created_at timestamptz DEFAULT now(),
  creado_en timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.categorias (
  id integer NOT NULL,
  nombre varchar NOT NULL,
  descripcion text
);

CREATE TABLE IF NOT EXISTS public.citas (
  id bigint NOT NULL,
  nombre text DEFAULT 'Sin nombre'::text,
  telefono text DEFAULT ''::text,
  servicio text DEFAULT ''::text,
  fecha date,
  hora text,
  estado text DEFAULT 'Pendiente'::text,
  created_at timestamptz DEFAULT now(),
  empleado_id bigint,
  cliente_id bigint,
  servicio_id bigint,
  pago_estado text DEFAULT 'No requerido'::text,
  pago_referencia text,
  pago_monto numeric DEFAULT 0,
  email text,
  pago_wompi_id text
);

CREATE TABLE IF NOT EXISTS public.citas_historial_clientes (
  id bigint NOT NULL,
  cita_id bigint,
  cliente_id uuid,
  cliente_nombre text,
  cliente_email text,
  fecha date,
  hora text,
  servicio text,
  estado text,
  created_at timestamptz DEFAULT now(),
  servicio_nombre text,
  servicio_id bigint,
  cliente_telefono text,
  trabajadora_nombre text,
  trabajadora_id uuid,
  precio numeric DEFAULT 0,
  notas text
);

CREATE TABLE IF NOT EXISTS public.clientes (
  id bigint NOT NULL,
  nombre text NOT NULL,
  telefono text,
  created_at timestamptz DEFAULT now(),
  email text,
  estado text DEFAULT 'activo'::text,
  foto text
);

CREATE TABLE IF NOT EXISTS public.configuracion (
  id bigint NOT NULL DEFAULT 1,
  nombre_negocio text DEFAULT 'Lili Stilo Spa'::text,
  telefono text,
  direccion text,
  horario text,
  anticipo_activo boolean DEFAULT false,
  anticipo_valor numeric DEFAULT 0,
  anticipo_porcentaje numeric DEFAULT 0,
  anticipo_monto numeric DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.configuracion_negocio (
  id bigint NOT NULL,
  nombre_negocio text DEFAULT 'Lili Stilo'::text,
  telefono text,
  whatsapp text,
  direccion text,
  instagram text,
  email text,
  horario text,
  logo_url text,
  correo_contacto text,
  anticipo_activo boolean DEFAULT false,
  anticipo_valor numeric DEFAULT 0,
  anticipo_porcentaje numeric DEFAULT 0,
  anticipo_monto numeric DEFAULT 0,
  fidelidad_activo boolean DEFAULT false,
  fidelidad_activa boolean DEFAULT false,
  fidelidad_puntos numeric DEFAULT 0,
  fidelidad_puntos_por_visita numeric DEFAULT 0,
  fidelidad_recompensa text,
  fidelidad_descuento numeric DEFAULT 0,
  mensaje_bienvenida text,
  mensaje_recordatorio text,
  dias_anticipacion integer DEFAULT 1,
  recordatorio_activo boolean DEFAULT false,
  fidelidad_premio_bronce text,
  fidelidad_premio_plata text,
  fidelidad_premio_oro text,
  fidelidad_premio_diamante text,
  fidelidad_puntos_bronce integer DEFAULT 0,
  fidelidad_puntos_plata integer DEFAULT 0,
  fidelidad_puntos_oro integer DEFAULT 0,
  fidelidad_puntos_diamante integer DEFAULT 0,
  fidelidad_nivel_bronce text,
  fidelidad_nivel_plata text,
  fidelidad_nivel_oro text,
  fidelidad_bronce_desde integer DEFAULT 0,
  fidelidad_plata_desde integer DEFAULT 0,
  fidelidad_oro_desde integer DEFAULT 0,
  fidelidad_desde_bronce integer DEFAULT 0,
  fidelidad_desde_plata integer DEFAULT 0,
  fidelidad_desde_oro integer DEFAULT 0,
  bronce_desde integer DEFAULT 0,
  plata_desde integer DEFAULT 0,
  oro_desde integer DEFAULT 0,
  fidelidad_beneficio_bronce text,
  fidelidad_beneficio_plata text,
  fidelidad_beneficio_oro text,
  fidelidad_descuento_bronce numeric DEFAULT 0,
  fidelidad_descuento_plata numeric DEFAULT 0,
  fidelidad_descuento_oro numeric DEFAULT 0,
  mensaje_cortesia text,
  servicio_cortesia text,
  mensaje_agendar text,
  mensaje_cita text,
  recordatorio_mensaje text,
  updated_at timestamptz DEFAULT now(),
  fidelidad_umbral_bronce integer DEFAULT 0,
  fidelidad_umbral_plata integer DEFAULT 0,
  fidelidad_umbral_oro integer DEFAULT 0,
  fidelidad_umbral_diamante integer DEFAULT 0,
  umbral_bronce integer DEFAULT 0,
  umbral_plata integer DEFAULT 0,
  umbral_oro integer DEFAULT 0,
  umbral_diamante integer DEFAULT 0,
  wompi_public_key text,
  wompi_private_key text,
  wompi_activo boolean DEFAULT false,
  wompi_modo text DEFAULT 'sandbox'::text,
  nequi_numero text,
  nequi_activo boolean DEFAULT false,
  daviplata_numero text,
  daviplata_activo boolean DEFAULT false,
  bancolombia_cuenta text,
  pago_efectivo_activo boolean DEFAULT true,
  pago_transferencia_activo boolean DEFAULT false,
  pago_tarjeta_activo boolean DEFAULT false,
  link_pago text,
  wompi_integrity_key text,
  wompi_events_key text
);

CREATE TABLE IF NOT EXISTS public.contacto (
  id bigint NOT NULL,
  telefono text,
  whatsapp text,
  direccion text,
  instagram text,
  email text
);

CREATE TABLE IF NOT EXISTS public.detalle_pedido (
  id integer NOT NULL,
  pedido_id integer NOT NULL,
  producto_id integer NOT NULL,
  cantidad integer NOT NULL,
  precio_unitario numeric NOT NULL,
  subtotal numeric
);

CREATE TABLE IF NOT EXISTS public.empleados (
  id bigint NOT NULL,
  nombre text,
  cargo text,
  telefono text,
  imagen text,
  especialidad text,
  activo boolean DEFAULT true,
  estado text DEFAULT 'activo'::text
);

CREATE TABLE IF NOT EXISTS public.horarios (
  id bigint NOT NULL,
  dia_semana text NOT NULL,
  hora_apertura text,
  hora_cierre text,
  abierto boolean DEFAULT true,
  dia text,
  dia_nombre text,
  nombre_dia text,
  day text,
  day_of_week text,
  trabajadora_id uuid
);

CREATE TABLE IF NOT EXISTS public.horarios_negocio (
  id bigint NOT NULL,
  dia_semana text,
  hora_apertura text,
  hora_cierre text,
  activo boolean DEFAULT true,
  dia text,
  dia_nombre text,
  nombre_dia text,
  day text
);

CREATE TABLE IF NOT EXISTS public.lista_espera (
  id bigint NOT NULL,
  nombre text,
  telefono text,
  servicio text,
  empleado_id bigint,
  fecha date,
  created_at timestamptz DEFAULT now(),
  cliente_id bigint,
  servicio_id bigint
);

CREATE TABLE IF NOT EXISTS public.notificaciones (
  id integer NOT NULL,
  usuario_id uuid NOT NULL,
  titulo varchar NOT NULL,
  mensaje text NOT NULL,
  leida boolean NOT NULL DEFAULT false,
  creado_en timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.pedido_items (
  id bigint NOT NULL,
  pedido_id bigint,
  producto_nombre text NOT NULL,
  cantidad integer NOT NULL,
  precio integer NOT NULL
);

CREATE TABLE IF NOT EXISTS public.pedidos (
  id bigint NOT NULL,
  nombre_cliente text NOT NULL,
  telefono text NOT NULL,
  direccion text,
  total integer NOT NULL,
  metodo_pago text DEFAULT 'Wompi'::text,
  estado text DEFAULT 'pendiente'::text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.perfiles (
  id uuid NOT NULL,
  email text,
  nombre text,
  rol text DEFAULT 'clienta'::text,
  created_at timestamp DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.productos (
  id bigint NOT NULL,
  nombre text NOT NULL,
  precio integer NOT NULL,
  imagen text,
  categoria text,
  stock integer DEFAULT 10,
  activo boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  stock_minimo integer DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.resenas (
  id bigint NOT NULL,
  nombre text,
  comentario text,
  calificacion integer DEFAULT 5,
  created_at timestamp DEFAULT now(),
  creado_en timestamp DEFAULT now(),
  cliente_id bigint,
  empleado_id bigint
);

CREATE TABLE IF NOT EXISTS public.servicios (
  id bigint NOT NULL,
  nombre text NOT NULL,
  descripcion text,
  precio integer,
  duracion text,
  imagen text,
  categoria text,
  activo boolean DEFAULT true,
  duracion_minutos integer DEFAULT 60
);

CREATE TABLE IF NOT EXISTS public.testimonios (
  id bigint NOT NULL,
  nombre text NOT NULL,
  comentario text NOT NULL,
  calificacion integer DEFAULT 5,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.turnos_empleadas (
  id bigint NOT NULL,
  empleado_id bigint,
  empleada_id bigint,
  nombre_empleada text,
  dia_semana text,
  fecha date,
  hora_inicio text,
  hora_fin text,
  hora_apertura text,
  hora_cierre text,
  activo boolean DEFAULT true,
  estado text DEFAULT 'activo'::text
);

CREATE TABLE IF NOT EXISTS public.usuarios (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  auth_id uuid NOT NULL,
  nombre text,
  email text,
  rol text DEFAULT 'clienta'::text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.ventas (
  id bigint NOT NULL,
  cliente_id bigint,
  empleado_id bigint,
  total numeric DEFAULT 0,
  fecha timestamptz DEFAULT now(),
  created_at timestamptz DEFAULT now(),
  servicio_id bigint,
  metodo_pago text,
  estado text DEFAULT 'completada'::text,
  cliente_nombre text,
  cliente_telefono text,
  cliente_email text,
  direccion text,
  creado_en timestamptz DEFAULT now(),
  cedula text,
  ciudad text,
  estado_envio text DEFAULT 'Empaquetado'::text,
  numero_guia text,
  estado_pago text DEFAULT 'Pendiente'::text,
  referencia_pago text,
  wompi_id text
);

CREATE TABLE IF NOT EXISTS public.ventas_detalle (
  id bigint NOT NULL,
  venta_id bigint,
  servicio_id bigint,
  producto_id bigint,
  servicio_nombre text,
  producto_nombre text,
  nombre text,
  cantidad integer DEFAULT 1,
  precio_unitario numeric DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

