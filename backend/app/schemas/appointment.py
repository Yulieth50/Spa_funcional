from datetime import date, time

from pydantic import BaseModel, ConfigDict, Field


class AppointmentCreate(BaseModel):
    servicio_id: int
    cliente_nombre: str = Field(min_length=2, max_length=160)
    cliente_email: str | None = Field(default=None, max_length=254)
    cliente_telefono: str = Field(min_length=7, max_length=30)
    fecha: date
    hora: time


class AppointmentRead(BaseModel):
    id: int
    servicio_id: int
    cliente_nombre: str
    cliente_email: str | None
    cliente_telefono: str
    fecha: date
    hora: time
    estado: str

    model_config = ConfigDict(from_attributes=True)
