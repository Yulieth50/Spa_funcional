from pydantic import BaseModel, ConfigDict


class ProductRead(BaseModel):
    id: int
    nombre: str
    marca: str | None
    categoria: str | None
    presentacion: str | None
    imagen: str | None
    precio: int
    stock: int
    activo: bool

    model_config = ConfigDict(from_attributes=True)
