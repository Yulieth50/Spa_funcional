from pydantic import BaseModel, ConfigDict


class ServiceRead(BaseModel):
    id: int
    nombre: str
    descripcion: str | None
    categoria: str | None
    precio: int
    duracion_minutos: int
    activo: bool

    model_config = ConfigDict(from_attributes=True)
