# Modelos de datos — Spa Lili Stilo

> Generado desde la BD real (`public`, proyecto `balohzjwgempafuengzs`) el 2026-12-03.
>
> **Diferencia:** el **modelo E-R** es conceptual (entidades, atributos, relaciones, cardinalidad). El **modelo relacional** es su implementación lógica/física (tablas, columnas, claves primarias y foráneas).

## 1) Modelo Entidad-Relación (E-R) — conceptual

> Nivel conceptual: representa **entidades**, **atributos** y **relaciones** con cardinalidad. No define tablas físicas, tipos SQL ni claves foráneas.

```mermaid
erDiagram
    CLIENTE {
        string nombre
        string telefono
        string email
        string estado
        string foto
    }
    EMPLEADO {
        string nombre
        string cargo
        string especialidad
        string telefono
        boolean activo
    }
    SERVICIO {
        string nombre
        string descripcion
        decimal precio
        int duracion_minutos
        string categoria
        boolean activo
    }
    PRODUCTO {
        string nombre
        decimal precio
        string categoria
        int stock
        boolean activo
    }
    CITA {
        date fecha
        string hora
        string estado
        string estado_pago
        decimal monto_pago
    }
    RESENA {
        string nombre_autor
        string comentario
        int calificacion
        date fecha
    }
    VENTA {
        decimal total
        string metodo_pago
        string estado
        string estado_pago
        string referencia_pago
        string estado_envio
        date fecha
    }
    DETALLE_VENTA {
        string item
        int cantidad
        decimal precio_unitario
    }
    TURNO {
        string dia_semana
        date fecha
        string hora_inicio
        string hora_fin
        boolean activo
    }
    LISTA_ESPERA {
        date fecha_solicitada
        string nombre
        string telefono
    }
    HORARIO_NEGOCIO {
        string dia_semana
        string hora_apertura
        string hora_cierre
        boolean activo
    }
    CONFIGURACION_NEGOCIO {
        string nombre_negocio
        string telefono
        string direccion
        boolean wompi_activo
        boolean anticipo_activo
    }
    USUARIO {
        string nombre
        string email
        string rol
    }

    CLIENTE ||--o{ CITA : "agenda"
    EMPLEADO ||--o{ CITA : "atiende"
    SERVICIO ||--o{ CITA : "es reservado en"
    CLIENTE ||--o{ RESENA : "escribe"
    EMPLEADO ||--o{ RESENA : "recibe"
    CLIENTE ||--o{ VENTA : "realiza"
    EMPLEADO ||--o{ VENTA : "registra"
    VENTA ||--|{ DETALLE_VENTA : "contiene"
    SERVICIO ||--o{ DETALLE_VENTA : "puede incluir"
    PRODUCTO ||--o{ DETALLE_VENTA : "puede incluir"
    EMPLEADO ||--o{ TURNO : "tiene"
    CLIENTE ||--o{ LISTA_ESPERA : "se inscribe en"
    EMPLEADO ||--o{ LISTA_ESPERA : "es solicitada para"
    SERVICIO ||--o{ LISTA_ESPERA : "es solicitado"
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