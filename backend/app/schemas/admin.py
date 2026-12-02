from datetime import date, time

from pydantic import BaseModel, Field


class AppointmentAdminRead(BaseModel):
    id: int
    servicio_id: int
    servicio_nombre: str
    empleado_id: int | None
    cliente_nombre: str
    cliente_email: str | None
    cliente_telefono: str
    fecha: date
    hora: time
    estado: str


class AppointmentUpdate(BaseModel):
    estado: str = Field(pattern="^(Pendiente|Confirmada|En curso|Completada|Cancelada)$")
    empleado_id: int | None = None


class OverviewRead(BaseModel):
    servicios: int
    productos: int
    empleados: int
    citas_pendientes: int
    pedidos_pendientes: int


class EmployeeCreate(BaseModel):
    nombre: str = Field(min_length=2, max_length=160)
    especialidad: str = Field(min_length=2, max_length=120)
    email: str = Field(min_length=5, max_length=254)
    password: str = Field(min_length=10, max_length=128)
