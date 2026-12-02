# Spa Lili Stilo

Aplicación web para la gestión del spa: catálogo de servicios y productos, carrito, pedidos, citas, cuentas de clientas y paneles de administración y trabajadoras.

## Stack

- **Frontend:** React 19 + TypeScript + Vite + React Router.
- **Backend:** FastAPI + SQLAlchemy 2 + PostgreSQL.
- **Autenticación:** JWT con contraseñas cifradas mediante Argon2.

## Estructura

```text
frontend/
  public/            Imágenes de productos y favicon
  src/
    api/             Cliente HTTP y llamadas al backend
    auth/            Sesión y autenticación
    cart/            Carrito persistente en localStorage
    components/      Componentes reutilizables
    pages/           Vistas de la SPA
backend/
  app/
    api/routes/      Endpoints HTTP
    core/            Configuración y seguridad
    db/              Sesión, inicialización y creación de administradora
    models/          Modelos SQLAlchemy
    repositories/    Consultas de datos
    schemas/         Contratos Pydantic
    services/        Lógica de aplicación
  .env.example
  requirements.txt
```

## Desarrollo local

### Backend

1. Crear un entorno virtual dentro de `backend` e instalar `backend/requirements.txt`.
2. Copiar `backend/.env.example` como `backend/.env`, configurar `DATABASE_URL` y reemplazar `JWT_SECRET` por un secreto privado.
3. Desde `backend`, inicializar las tablas y el catálogo:
   `.venv\Scripts\python.exe -m app.db.init`
4. Crear la primera cuenta administrativa:
   `.venv\Scripts\python.exe -m app.db.create_admin`
5. Iniciar FastAPI:
   `.venv\Scripts\python.exe -m uvicorn app.main:app --reload`

La API queda disponible en `http://127.0.0.1:8000` y su documentación en `/docs`.

### Frontend

Desde la raíz del proyecto:

```powershell
npm.cmd install --prefix frontend
npm.cmd run dev
```

También se puede ejecutar `npm.cmd run build` para comprobar la compilación. Vite reenvía `/api` a `http://127.0.0.1:8000`.

## Rutas de la SPA

- `/` — Inicio
- `/servicios` — Catálogo de servicios
- `/tienda` — Productos
- `/carrito` — Carrito y registro de pedido
- `/reservas` — Solicitud de cita
- `/login` — Inicio de sesión y registro
- `/cuenta` — Citas de la clienta
- `/admin` — Panel de administración
- `/trabajadora` — Panel de empleada

## Funcionalidad incluida

- Catálogo público de servicios y productos.
- Carrito persistente y registro de pedidos con validación de stock.
- Solicitud de citas con selección de servicio, fecha y hora.
- Registro e inicio de sesión con roles `cliente`, `admin` y `empleada`.
- Panel de administración para servicios, productos, empleadas y citas.
- Panel de trabajadora con sus citas asignadas.
- Panel de clienta con su historial de citas.

## Pendiente

- Pago en línea con Wompi.
- Disponibilidad avanzada y reprogramación de citas.
- Reportes, reseñas, lista de espera, fidelidad, notificaciones y configuración del negocio.
- Migración de datos existentes y módulos restantes.
