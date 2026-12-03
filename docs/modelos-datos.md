# Modelos de datos — Spa Lili Stilo

> Generado desde la BD real (`public`, proyecto `balohzjwgempafuengzs`) el 2026-12-03.  
> Las relaciones marcadas como **FK (inferida)** se deducen por nombres de columna (`*_id`); en la BD algunas no están declaradas como `FOREIGN KEY` formal.

## 1) Modelo Entidad-Relación (conceptual)

```mermaid
erDiagram
    USUARIOS {
        uuid id PK
        uuid auth_id
        text nombre
        text email
        text rol
        timestamptz created_at
    }

    CLIENTES {
        bigint id PK
        text nombre
        text telefono
        text email
        text estado
        text foto
        timestamptz created_at
    }

    EMPLEADOS {
        bigint id PK
        text nombre
        text cargo
        text telefono
        text imagen
        text especialidad
        boolean activo
        text estado
    }

    SERVICIOS {
        bigint id PK
        text nombre
        text descripcion
        integer precio
        text duracion
        text imagen
        text categoria
        boolean activo
        integer duracion_minutos
    }

    PRODUCTOS {
        bigint id PK
        text nombre
        integer precio
        text imagen
        text categoria
        integer stock
        boolean activo
        integer stock_minimo
        timestamptz created_at
    }

    CITAS {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        bigint servicio_id FK
        text nombre
        text telefono
        text email
        text servicio
        date fecha
        text hora
        text estado
        text pago_estado
        text pago_referencia
        numeric pago_monto
        text pago_wompi_id
        timestamptz created_at
    }

    CITAS_HISTORIAL_CLIENTES {
        bigint id PK
        bigint cita_id FK
        uuid cliente_id
        bigint servicio_id FK
        uuid trabajadora_id
        text cliente_nombre
        text cliente_email
        text cliente_telefono
        text trabajadora_nombre
        text servicio_nombre
        date fecha
        text hora
        text estado
        numeric precio
        text notas
        timestamptz created_at
    }

    RESENAS {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        text nombre
        text comentario
        integer calificacion
        timestamp created_at
        timestamp creado_en
    }

    VENTAS {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        bigint servicio_id FK
        numeric total
        text metodo_pago
        text estado
        text estado_pago
        text referencia_pago
        text wompi_id
        text estado_envio
        text numero_guia
        text cliente_nombre
        text cliente_telefono
        text cliente_email
        text direccion
        text cedula
        text ciudad
        timestamptz fecha
        timestamptz created_at
        timestamptz creado_en
    }

    VENTAS_DETALLE {
        bigint id PK
        bigint venta_id FK
        bigint servicio_id FK
        bigint producto_id FK
        text servicio_nombre
        text producto_nombre
        text nombre
        integer cantidad
        numeric precio_unitario
        timestamptz created_at
    }

    TURNOS_EMPLEADAS {
        bigint id PK
        bigint empleado_id FK
        bigint empleada_id FK
        text nombre_empleada
        text dia_semana
        date fecha
        text hora_inicio
        text hora_fin
        text hora_apertura
        text hora_cierre
        boolean activo
        text estado
    }

    LISTA_ESPERA {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        bigint servicio_id FK
        text nombre
        text telefono
        text servicio
        date fecha
        timestamptz created_at
    }

    HORARIOS_NEGOCIO {
        bigint id PK
        text dia_semana
        text hora_apertura
        text hora_cierre
        boolean activo
    }

    CONFIGURACION_NEGOCIO {
        bigint id PK
        text nombre_negocio
        text telefono
        text whatsapp
        text direccion
        text email
        boolean wompi_activo
        text wompi_modo
        text wompi_public_key
        text wompi_integrity_key
        text wompi_events_key
        boolean anticipo_activo
        numeric anticipo_porcentaje
        boolean fidelidad_activo
        timestamptz updated_at
    }

    CLIENTES ||--o{ CITAS : "agenda"
    EMPLEADOS ||--o{ CITAS : "atiende"
    SERVICIOS ||--o{ CITAS : "se reserva"
    CITAS ||--o{ CITAS_HISTORIAL_CLIENTES : "genera historial"

    CLIENTES ||--o{ RESENAS : "escribe"
    EMPLEADOS ||--o{ RESENAS : "recibe"

    CLIENTES ||--o{ VENTAS : "compra"
    EMPLEADOS ||--o{ VENTAS : "registra"
    SERVICIOS ||--o{ VENTAS : "puede incluir"
    VENTAS ||--|{ VENTAS_DETALLE : "contiene"
    SERVICIOS ||--o{ VENTAS_DETALLE : "detalle servicio"
    PRODUCTOS ||--o{ VENTAS_DETALLE : "detalle producto"

    EMPLEADOS ||--o{ TURNOS_EMPLEADAS : "tiene turnos"
    CLIENTES ||--o{ LISTA_ESPERA : "espera"
    EMPLEADOS ||--o{ LISTA_ESPERA : "asignada a"
    SERVICIOS ||--o{ LISTA_ESPERA : "solicita"
```

## 2) Modelo Relacional (tablas, columnas y relaciones)

Convención: **PK** = clave primaria, **FK** = clave foránea (inferida por el nombre/uso en la app), `?` = nullable.

### Núcleo de negocio

| Tabla | Columnas clave | Relaciones (inferidas) |
|---|---|---|
| `usuarios` | `id uuid PK`, `auth_id uuid NOT NULL`, `nombre text`, `email text`, `rol text DEFAULT 'clienta'`, `created_at timestamptz` | `auth_id` → Supabase Auth `auth.users.id` (lógica) |
| `clientes` | `id bigint PK`, `nombre text NOT NULL`, `telefono text?`, `email text?`, `estado text DEFAULT 'activo'`, `foto text?`, `created_at timestamptz` | 1:N con `citas`, `ventas`, `resenas`, `lista_espera` |
| `empleados` | `id bigint PK`, `nombre text`, `cargo text`, `telefono text`, `imagen text`, `especialidad text`, `activo boolean DEFAULT true`, `estado text` | 1:N con `citas`, `ventas`, `resenas`, `turnos_empleadas`, `lista_espera` |
| `servicios` | `id bigint PK`, `nombre text NOT NULL`, `descripcion text`, `precio integer`, `duracion text`, `duracion_minutos integer DEFAULT 60`, `imagen text`, `categoria text`, `activo boolean DEFAULT true` | 1:N con `citas`, `ventas_detalle`, `lista_espera` |
| `productos` | `id bigint PK`, `nombre text NOT NULL`, `precio integer NOT NULL`, `imagen text`, `categoria text`, `stock integer DEFAULT 10`, `stock_minimo integer DEFAULT 0`, `activo boolean DEFAULT true`, `created_at timestamptz` | 1:N con `ventas_detalle` |

### Citas y atención

| Tabla | Columnas clave | Relaciones (inferidas) |
|---|---|---|
| `citas` | `id bigint PK`, `cliente_id bigint FK?`, `empleado_id bigint FK?`, `servicio_id bigint FK?`, `nombre`, `telefono`, `email`, `servicio`, `fecha date`, `hora text`, `estado text DEFAULT 'Pendiente'`, `pago_estado text DEFAULT 'No requerido'`, `pago_referencia text?`, `pago_monto numeric DEFAULT 0`, `pago_wompi_id text?`, `created_at` | `cliente_id → clientes.id`, `empleado_id → empleados.id`, `servicio_id → servicios.id` |
| `citas_historial_clientes` | `id bigint PK`, `cita_id bigint FK?`, `cliente_id uuid?`, `servicio_id bigint FK?`, `trabajadora_id uuid?`, `cliente_*`, `trabajadora_nombre`, `servicio_nombre`, `fecha`, `hora`, `estado`, `precio numeric`, `notas`, `created_at` | Snapshot histórico de cita; `cita_id → citas.id` (lógica) |
| `turnos_empleadas` | `id bigint PK`, `empleado_id bigint FK?`, `empleada_id bigint FK?`, `nombre_empleada`, `dia_semana`, `fecha date`, `hora_inicio/hora_fin`, `hora_apertura/hora_cierre`, `activo boolean`, `estado text` | `empleado_id/empleada_id → empleados.id` |
| `lista_espera` | `id bigint PK`, `cliente_id bigint FK?`, `empleado_id bigint FK?`, `servicio_id bigint FK?`, `nombre`, `telefono`, `servicio`, `fecha date`, `created_at` | `cliente_id → clientes.id`, `empleado_id → empleados.id`, `servicio_id → servicios.id` |

### Ventas / pagos

| Tabla | Columnas clave | Relaciones (inferidas) |
|---|---|---|
| `ventas` | `id bigint PK`, `cliente_id bigint FK?`, `empleado_id bigint FK?`, `servicio_id bigint FK?`, `total numeric DEFAULT 0`, `metodo_pago text`, `estado text DEFAULT 'completada'`, `estado_pago text DEFAULT 'Pendiente'`, `referencia_pago text? UNIQUE`, `wompi_id text?`, `estado_envio text DEFAULT 'Empaquetado'`, `numero_guia text?`, `cliente_*`, `direccion`, `cedula`, `ciudad`, `fecha/created_at/creado_en` | `cliente_id → clientes.id`, `empleado_id → empleados.id`, `servicio_id → servicios.id` |
| `ventas_detalle` | `id bigint PK`, `venta_id bigint FK?`, `servicio_id bigint FK?`, `producto_id bigint FK?`, `servicio_nombre`, `producto_nombre`, `nombre`, `cantidad integer DEFAULT 1`, `precio_unitario numeric DEFAULT 0`, `created_at` | `venta_id → ventas.id`, `servicio_id → servicios.id`, `producto_id → productos.id` |

### Reseñas y configuración

| Tabla | Columnas clave | Relaciones (inferidas) |
|---|---|---|
| `resenas` | `id bigint PK`, `cliente_id bigint FK?`, `empleado_id bigint FK?`, `nombre text`, `comentario text`, `calificacion integer DEFAULT 5`, `created_at`, `creado_en` | `cliente_id → clientes.id`, `empleado_id → empleados.id` |
| `configuracion_negocio` | `id bigint PK`, datos del negocio, `wompi_*`, `anticipo_*`, `fidelidad_*`, `mensajes_*`, `pago_*`, `updated_at` | Tabla de configuración (singleton lógico, `id=1`) |
| `horarios_negocio` | `id bigint PK`, `dia_semana`, `hora_apertura`, `hora_cierre`, `activo boolean` | Configuración de horario general |

### Tablas auxiliares / legado (presentes en BD)

| Tabla | Propósito probable |
|---|---|
| `auditoria` | Registro de acciones del sistema |
| `categorias` | Categorías (legado/genérica) |
| `configuracion` | Configuración antigua/simple |
| `contacto` | Mensajes de contacto |
| `detalle_pedido`, `pedidos`, `pedido_items` | Flujo de pedidos (legado/paralelo a ventas) |
| `horarios` | Horarios (variante/legado) |
| `notificaciones` | Notificaciones por usuario (`usuario_id uuid`) |
| `perfiles` | Perfiles (legado/paralelo a `usuarios`) |
| `testimonios` | Testimonios públicos |

## 3) Notas de normalización / observaciones

- **Redundancia controlada**: `citas` y `ventas` guardan datos denormalizados (`nombre`, `telefono`, `servicio`, `cliente_nombre`, etc.) para histórico/rapidez de consulta; las FKs (`cliente_id`, `empleado_id`, `servicio_id`) son la relación relacional.
- **Integridad**: varias relaciones son lógicas (por convención de columnas) y no todas tienen `FOREIGN KEY` declarada en BD; conviene añadir FKs donde aplique.
- **Claves primarias**: en `information_schema` no se detectaron PK formales en la consulta usada; el diseño esperado usa `id` como PK en cada tabla.
- **Pagos reales**: `ventas.referencia_pago` (única por índice parcial), `ventas.estado_pago/wompi_id` y `citas.pago_*` se integran con Wompi mediante RPCs (`wompi_firma_checkout`, `estado_pago_publico`, `confirmar_pago_referencia`).
- **Fuente**: estructura observada en `supabase/schema_completo.sql` (generado desde la BD real) y uso en `frontend/public/*.html`.