# Spa Lili Stilo

Sitio web del spa con catálogo de servicios y productos, carrito, compras, citas, cuentas de clientas y paneles de administración y trabajadoras.

El proyecto conserva dos versiones:

- **Sitio original completo** en `frontend/public/` (HTML, CSS y JavaScript con Supabase). Es la versión que se sirve por defecto y la que tiene todas las funciones: imágenes, modo día/noche, mapa, WhatsApp, asistente virtual, carrito, checkout, panel de administración y panel de trabajadoras.
- **Migración nueva** en `frontend/src/` (React + TypeScript) y `backend/` (FastAPI + SQLAlchemy + PostgreSQL). Está disponible para seguir migrando funciones por etapas.

## Desarrollo local

Desde la raíz del proyecto:

```powershell
npm.cmd install --prefix frontend
npm.cmd run dev
```

Abre `http://127.0.0.1:5173/inicio.html`.

| Página | URL |
|---|---|
| Inicio / clientas | `http://127.0.0.1:5173/inicio.html` |
| Carrito | `http://127.0.0.1:5173/carrito.html` |
| Checkout | `http://127.0.0.1:5173/checkout.html` |
| Resultado del pago | `http://127.0.0.1:5173/pago-resultado.html` |
| Administración | `http://127.0.0.1:5173/admin.html` |
| Trabajadoras | `http://127.0.0.1:5173/trabajadora.html` |

### Accesos de prueba

| Rol | Correo | Contraseña |
|---|---|---|
| Administradora | `Lilistilo@admin.com` | `liliana1234` |
| Trabajadora — Laura Gomez | `laura.gomez@lilistilo.com` | `TrabajoLili2026!` |
| Trabajadora — Ana Torres | `ana.torres@lilistilo.com` | `TrabajoLili2026!` |
| Trabajadora — Camila Diaz | `camila.diaz@lilistilo.com` | `TrabajoLili2026!` |
| Trabajadora — Andrea Morales | `andrea.morales@lilistilo.com` | `TrabajoLili2026!` |

Cada trabajadora tiene turnos de lunes a sábado (10:30 AM – 8:00 PM), por lo que aparece en el selector de estilista al agendar. Las citas que elige la clienta se guardan con el `empleado_id` seleccionado y aparecen en el panel de esa trabajadora y en el panel de administración.

### Migración React + FastAPI

Para ejecutar la SPA de la migración:

```powershell
npm.cmd run dev:react
```

Para el backend:

```powershell
cd backend
.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload
```

La API queda en `http://127.0.0.1:8000` y su documentación en `/docs`.

## Estructura

```text
frontend/
  public/              Sitio original completo + imágenes en public/img/
  src/                 SPA de la migración (React + TypeScript)
  vite.legacy.config.ts
  vite.config.ts
supabase/
  actualizacion_resenas_pagos.sql    Migración SQL para reseñas públicas y pagos reales
  actualizacion_fotos_perfil.sql     Migración SQL para fotos de perfil y equipo (Storage)
  functions/wompi-webhook/           Edge Function que confirma pagos de Wompi
backend/
  app/
    api/routes/        Endpoints HTTP
    core/              Configuración y seguridad
    db/                Sesión, inicialización y creación de administradora
    models/            Modelos SQLAlchemy
    repositories/      Consultas de datos
    schemas/           Contratos Pydantic
    services/          Lógica de aplicación
  .env.example
  requirements.txt
```

## Funciones del sitio original

- Inicio con hero, espacios, servicios, productos, equipo, testimonios, FAQ, contacto y mapa.
- Modo día/noche compartido por todas las páginas.
- Carrito persistente y checkout con métodos de pago (efectivo en tienda o pago real con Wompi).
- Registro e inicio de sesión con **un solo formulario**: el sistema detecta el perfil (clienta, trabajadora o administradora) y abre el panel que corresponde.
- Panel de clienta: citas, compras, favoritos, fidelidad, lista de espera, notificaciones, perfil y **foto de perfil real** (se guarda en Supabase, nunca simulada).
- Sección "Nuestro equipo" con la foto real de cada trabajadora; la administradora no aparece en esa lista pública.
- Agendamiento con calendario, disponibilidad, estilista y anticipo.
- Reseñas abiertas a todas las personas desde la página de inicio (sin necesitar una cita).
- Panel de administración: dashboard, citas, lista de espera, clientes, reseñas, empleadas, horarios, servicios, productos, ventas, reportes, auditoría y configuración.
- Panel de trabajadoras: dashboard, citas, clientes, servicios, productos, horario, reseñas y perfil.
- Citas en vivo: los cambios de estado (Pendiente / Confirmada / Cancelada) se actualizan solos en admin, panel de trabajadora y panel de clienta.
- Botones flotantes de WhatsApp y asistente virtual.

## Reseñas y pagos reales

### 1. Migración SQL (una vez)

En Supabase → **SQL Editor**, ejecuta el archivo completo:

```text
supabase/actualizacion_resenas_pagos.sql
```

Esto habilita:

- Lectura pública de `resenas` e inserción pública para cualquier persona.
- Columnas de estado de pago y guía en `ventas`, y anticipo en `citas`.
- Llaves de Wompi (`wompi_integrity_key`, `wompi_events_key`, `wompi_activo`, `wompi_modo`).
- La función `wompi_firma_checkout`, que firma el checkout sin exponer la llave secreta.
- La función `confirmar_pago_referencia`, reservada para el service role.

### 2. Configurar Wompi (admin → Configuración)

1. En Wompi toma la **llave pública**, la **llave de integridad** y la **llave de eventos**.
2. En Admin → Configuración activa **Aceptar pagos en línea con Wompi** y pega las llaves.
3. El checkout de la tienda y el anticipo de citas usan el checkout real de Wompi. Los pagos no se simulan: si Wompi no está configurado, los métodos en línea quedan ocultos.

### 3. Confirmación automática de pagos (opcional, recomendado)

Despliega la Edge Function que recibe los eventos de Wompi:

```powershell
supabase functions deploy wompi-webhook --no-verify-jwt
supabase secrets set WOMPI_EVENTS_SECRET=events_prod_...
```

En Wompi configura la URL del evento:

```text
https://TU-PROYECTO.supabase.co/functions/v1/wompi-webhook
```

Sin esta función, el pedido queda en **Pendiente / En verificación** hasta que un admin confirme el pago manualmente.

## Fotos de perfil y equipo

### Migración SQL (una vez)

En Supabase → **SQL Editor**, ejecuta el archivo completo:

```text
supabase/actualizacion_fotos_perfil.sql
```

Esto habilita:

- Columna `clientes.foto` para guardar la foto real de la clienta.
- Rutas reales de cada foto en `empleados.imagen` (incluida la admin, que usa `img/Rol/logo2.png`).
- Bucket público `fotos-perfil` de Supabase Storage con permisos de lectura pública y subida solo con sesión iniciada.

Si la migración no está ejecutada, la web lo indica con un mensaje claro al subir la foto (no se simula el guardado).

### Comportamiento

- **Login único**: un solo formulario en `inicio.html`; tras entrar, se lee `usuarios.rol` y se abre `admin.html`, `trabajadora.html` o el panel de clienta.
- **Equipo**: "Nuestro equipo" muestra a las 8 trabajadoras con su foto (Lili/admin queda oculta de esa lista).
- **Foto de la clienta**: se comprime en el navegador (máx. 480 px), se sube al bucket `fotos-perfil` y se guarda la URL en `clientes.foto`; si el bucket aún no existe, se guarda la imagen comprimida en la misma columna como respaldo.

## Compilación de la migración React

```powershell
npm.cmd run build
```
