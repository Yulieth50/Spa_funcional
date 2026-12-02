# Spa Funcional — migración a React y FastAPI

El frontend React es una SPA y el backend FastAPI usa PostgreSQL mediante SQLAlchemy. La migración del sitio existente continúa por etapas para no eliminar funciones antes de que su reemplazo esté implementado.

## Estructura objetivo

- `frontend/`: React + TypeScript + Vite; rutas de la SPA y componentes de interfaz.
- `backend/app/api/`: endpoints HTTP.
- `backend/app/services/`: lógica de aplicación.
- `backend/app/repositories/`: acceso a datos.
- `backend/app/models/` y `backend/app/schemas/`: persistencia y contratos de API.

La SPA incluye inicio, catálogo, carrito, registro de pedidos, solicitudes de cita, cuentas de clientas, acceso por roles y paneles iniciales para administración y trabajadoras. Los pedidos quedan pendientes de pago: Wompi todavía no está conectado. Los paneles cubren solo operaciones principales; aún no sustituyen todas las vistas, reportes y configuraciones de las páginas originales.

## Desarrollo local

### Backend

1. Crear un entorno virtual e instalar `backend/requirements.txt`.
2. Copiar `backend/.env.example` como `backend/.env`, configurar `DATABASE_URL` y reemplazar `JWT_SECRET` por un secreto aleatorio privado.
3. Desde `backend`, inicializar las tablas y el catálogo con `.venv\\Scripts\\python.exe -m app.db.init`.
4. Crear la primera cuenta administrativa con `.venv\\Scripts\\python.exe -m app.db.create_admin`; el comando solicita correo, nombre y contraseña.
5. Iniciar FastAPI con `.venv\\Scripts\\python.exe -m uvicorn app.main:app --reload`.

La inicialización crea las tablas de los modelos y carga el catálogo inicial si está vacío. No importa cuentas ni datos existentes de Supabase. Los endpoints administrativos y de trabajadoras requieren token; no existe una cuenta inicial con credenciales predeterminadas.

### Frontend

Desde la raíz del proyecto, ejecutar `npm.cmd install --prefix frontend` y luego `npm.cmd run dev`. En PowerShell se usa `npm.cmd` para evitar el bloqueo de `npm.ps1` por la política de ejecución. Vite reenvía `/api` a `http://localhost:8000`. También puedes ejecutar `npm.cmd run build` desde la raíz para verificar la compilación.

## Pendiente de migrar

Faltan disponibilidad avanzada y reprogramación de reservas, pago Wompi, CRUD completo de catálogos, reportes, reseñas, lista de espera, configuración, asistente, fidelidad y otras operaciones de los paneles. No borres las páginas originales ni migres tráfico de producción hasta trasladar y probar esos flujos y planificar los datos existentes.
