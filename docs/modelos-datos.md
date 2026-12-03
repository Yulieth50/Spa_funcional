# Modelos de datos — Spa Lili Stilo

> Generado desde la BD real (`public`, proyecto `balohzjwgempafuengzs`) el 2026-12-03.
>
> **Diferencia:** el **modelo E-R** es conceptual (entidades, atributos, relaciones, cardinalidad). El **modelo relacional** es su implementación lógica/física (tablas, columnas, claves primarias y foráneas).

## 1) Modelo Entidad-Relación (E-R) — conceptual (notación Chen)

> Nivel conceptual: **entidades** (rectángulos), **atributos** (elipses), **relaciones** (rombos) y **cardinalidad**. No define tablas físicas ni claves foráneas.

```mermaid
flowchart TB
  %% Entidades
  CLIENTE[CLIENTE]
  EMPLEADO[EMPLEADO]
  SERVICIO[SERVICIO]
  PRODUCTO[PRODUCTO]
  CITA[CITA]
  RESENA[RESENA]
  VENTA[VENTA]
  DETALLE_VENTA[DETALLE_VENTA]
  TURNO[TURNO]
  LISTA_ESPERA[LISTA_ESPERA]

  %% Atributos principales
  c_nom((nombre)) --- CLIENTE
  c_tel((telefono)) --- CLIENTE
  c_email((email)) --- CLIENTE
  e_nom((nombre)) --- EMPLEADO
  e_cargo((cargo)) --- EMPLEADO
  e_esp((especialidad)) --- EMPLEADO
  s_nom((nombre)) --- SERVICIO
  s_pre((precio)) --- SERVICIO
  s_dur((duracion)) --- SERVICIO
  p_nom((nombre)) --- PRODUCTO
  p_pre((precio)) --- PRODUCTO
  p_stock((stock)) --- PRODUCTO
  ci_fecha((fecha)) --- CITA
  ci_hora((hora)) --- CITA
  ci_est((estado)) --- CITA
  r_cal((calificacion)) --- RESENA
  r_com((comentario)) --- RESENA
  v_total((total)) --- VENTA
  v_est((estado_pago)) --- VENTA
  v_ref((referencia_pago)) --- VENTA
  dv_cant((cantidad)) --- DETALLE_VENTA
  dv_pre((precio_unitario)) --- DETALLE_VENTA
  t_dia((dia_semana)) --- TURNO
  t_hi((hora_inicio)) --- TURNO
  t_hf((hora_fin)) --- TURNO
  le_fecha((fecha)) --- LISTA_ESPERA

  %% Relaciones
  R_AGENDA{agenda}
  R_ATIENDE{atiende}
  R_RESERVA{se_reserva}
  R_ESCRIBE{escribe}
  R_RECIBE{recibe}
  R_COMPRA{realiza}
  R_REGISTRA{registra}
  R_CONTIENE{contiene}
  R_INC_S{incluye_servicio}
  R_INC_P{incluye_producto}
  R_TURNO{tiene}
  R_ESPERA{solicita}
  R_ASIGNA{se_asigna}
  R_ESP_S{para_servicio}

  CLIENTE -- "1" --- R_AGENDA -- "N" --- CITA
  EMPLEADO -- "1" --- R_ATIENDE -- "N" --- CITA
  SERVICIO -- "1" --- R_RESERVA -- "N" --- CITA
  CLIENTE -- "1" --- R_ESCRIBE -- "N" --- RESENA
  EMPLEADO -- "1" --- R_RECIBE -- "N" --- RESENA
  CLIENTE -- "1" --- R_COMPRA -- "N" --- VENTA
  EMPLEADO -- "1" --- R_REGISTRA -- "N" --- VENTA
  VENTA -- "1" --- R_CONTIENE -- "N" --- DETALLE_VENTA
  SERVICIO -- "1" --- R_INC_S -- "N" --- DETALLE_VENTA
  PRODUCTO -- "1" --- R_INC_P -- "N" --- DETALLE_VENTA
  EMPLEADO -- "1" --- R_TURNO -- "N" --- TURNO
  CLIENTE -- "1" --- R_ESPERA -- "N" --- LISTA_ESPERA
  EMPLEADO -- "1" --- R_ASIGNA -- "N" --- LISTA_ESPERA
  SERVICIO -- "1" --- R_ESP_S -- "N" --- LISTA_ESPERA
```

## 2) Modelo Relacional (diagrama)

Muestra tablas, claves primarias (**PK**), claves foráneas inferidas (**FK**) y cardinalidades. El detalle completo de columnas/defaults está en `supabase/schema_completo.sql`.

```mermaid
erDiagram
    USUARIOS {
        uuid id PK
        uuid auth_id FK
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
        text especialidad
        text imagen
        boolean activo
    }
    SERVICIOS {
        bigint id PK
        text nombre
        integer precio
        integer duracion_minutos
        text categoria
        boolean activo
    }
    PRODUCTOS {
        bigint id PK
        text nombre
        integer precio
        integer stock
        integer stock_minimo
        boolean activo
    }
    CITAS {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        bigint servicio_id FK
        date fecha
        text hora
        text estado
        text pago_estado
        text pago_referencia
        numeric pago_monto
    }
    RESENAS {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        integer calificacion
        text comentario
        timestamp created_at
    }
    VENTAS {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        bigint servicio_id FK
        numeric total
        text estado
        text estado_pago
        text referencia_pago
        text wompi_id
        text estado_envio
        timestamptz created_at
    }
    VENTAS_DETALLE {
        bigint id PK
        bigint venta_id FK
        bigint servicio_id FK
        bigint producto_id FK
        integer cantidad
        numeric precio_unitario
    }
    TURNOS_EMPLEADAS {
        bigint id PK
        bigint empleado_id FK
        text dia_semana
        date fecha
        text hora_inicio
        text hora_fin
        boolean activo
    }
    LISTA_ESPERA {
        bigint id PK
        bigint cliente_id FK
        bigint empleado_id FK
        bigint servicio_id FK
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
        boolean wompi_activo
        text wompi_modo
        boolean anticipo_activo
        numeric anticipo_porcentaje
    }

    CLIENTES ||--o{ CITAS : cliente_id
    EMPLEADOS ||--o{ CITAS : empleado_id
    SERVICIOS ||--o{ CITAS : servicio_id
    CLIENTES ||--o{ RESENAS : cliente_id
    EMPLEADOS ||--o{ RESENAS : empleado_id
    CLIENTES ||--o{ VENTAS : cliente_id
    EMPLEADOS ||--o{ VENTAS : empleado_id
    VENTAS ||--|{ VENTAS_DETALLE : venta_id
    SERVICIOS ||--o{ VENTAS_DETALLE : servicio_id
    PRODUCTOS ||--o{ VENTAS_DETALLE : producto_id
    EMPLEADOS ||--o{ TURNOS_EMPLEADAS : empleado_id
    CLIENTES ||--o{ LISTA_ESPERA : cliente_id
    EMPLEADOS ||--o{ LISTA_ESPERA : empleado_id
    SERVICIOS ||--o{ LISTA_ESPERA : servicio_id
```

### Tablas auxiliares / legado (presentes en BD)

- `auditoria` — registro de acciones
- `categorias` — categorías (legado)
- `configuracion` — configuración antigua/simple
- `contacto` — mensajes de contacto
- `detalle_pedido`, `pedidos`, `pedido_items` — flujo de pedidos (legado/paralelo a ventas)
- `horarios` — horarios (variante/legado)
- `notificaciones` — notificaciones por usuario (`usuario_id uuid`)
- `perfiles` — perfiles (legado/paralelo a `usuarios`)
- `testimonios` — testimonios públicos

## 3) Notas de normalización / observaciones

- **Redundancia controlada**: `citas` y `ventas` guardan datos denormalizados (`nombre`, `telefono`, `servicio`, `cliente_nombre`, etc.) para histórico/rapidez de consulta; las FKs (`cliente_id`, `empleado_id`, `servicio_id`) son la relación relacional.
- **Integridad**: varias relaciones son lógicas (por convención de columnas) y no todas tienen `FOREIGN KEY` declarada en BD; conviene añadir FKs donde aplique.
- **Claves primarias**: en `information_schema` no se detectaron PK formales en la consulta usada; el diseño esperado usa `id` como PK en cada tabla.
- **Pagos reales**: `ventas.referencia_pago` (única por índice parcial), `ventas.estado_pago/wompi_id` y `citas.pago_*` se integran con Wompi mediante RPCs (`wompi_firma_checkout`, `estado_pago_publico`, `confirmar_pago_referencia`).
- **Fuente**: estructura observada en `supabase/schema_completo.sql` (generado desde la BD real) y uso en `frontend/public/*.html`.