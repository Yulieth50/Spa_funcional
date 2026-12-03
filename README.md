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
- Carrito persistente y checkout con métodos de pago.
- Registro e inicio de sesión de clientas.
- Panel de clienta: citas, compras, favoritos, fidelidad, lista de espera, notificaciones y perfil.
- Agendamiento con calendario, disponibilidad, estilista y anticipo.
- Panel de administración: dashboard, citas, lista de espera, clientes, empleadas, horarios, servicios, productos, ventas, reportes, auditoría y configuración.
- Panel de trabajadoras: dashboard, citas, clientes, servicios, productos, horario, reseñas y perfil.
- Botones flotantes de WhatsApp y asistente virtual.

## Compilación de la migración React

```powershell
npm.cmd run build
```
