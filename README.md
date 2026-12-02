# Spa Funcional — migración a React y FastAPI

La migración se está realizando de forma gradual para mantener las páginas actuales disponibles mientras se trasladan sus flujos. El objetivo es una SPA de React y un API FastAPI con PostgreSQL, organizado por rutas, servicios, repositorios y modelos.

## Estructura objetivo

- `frontend/`: React + TypeScript + Vite; rutas de la SPA y componentes de interfaz.
- `backend/app/api/`: endpoints HTTP.
- `backend/app/services/`: lógica de aplicación.
- `backend/app/repositories/`: acceso a datos.
- `backend/app/models/` y `backend/app/schemas/`: persistencia y contratos de API.

El catálogo de servicios es el primer flujo conectado de extremo a extremo. Las interfaces antiguas (`inicio.html`, `carrito.html`, `checkout.html`, `admin.html` y `trabajadora.html`) se conservan durante la migración; las rutas aún no migradas no reemplazan silenciosamente su funcionalidad.

## Desarrollo local

### Backend

1. Crear un entorno virtual e instalar `backend/requirements.txt`.
2. Copiar `backend/.env.example` como `backend/.env` y configurar `DATABASE_URL` para PostgreSQL.
3. Desde `backend`, inicializar las tablas del modelo actual con `python -m app.db.init`.
4. Iniciar FastAPI con `uvicorn app.main:app --reload`.

La inicialización crea únicamente las tablas que ya estén definidas en los modelos; no importa los datos existentes de Supabase.

### Frontend

Desde la raíz del proyecto, ejecutar `npm.cmd install --prefix frontend` y luego `npm.cmd run dev`. En PowerShell se usa `npm.cmd` para evitar el bloqueo de `npm.ps1` por la política de ejecución. Vite reenvía `/api` a `http://localhost:8000`. También puedes ejecutar `npm.cmd run build` desde la raíz para verificar la compilación.

## Pendiente de migrar

La conversión de autenticación y roles, reservas y disponibilidad, perfiles, carrito y compras, pago Wompi, panel de administración, panel de trabajadora, reportes, reseñas, lista de espera, configuración, asistente y fidelidad requiere trasladar cada flujo a endpoints y componentes dedicados. No se debe cambiar el tráfico de producción hasta completar y validar esos módulos y definir la migración de datos de Supabase.
