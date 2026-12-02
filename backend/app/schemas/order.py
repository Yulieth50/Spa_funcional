from pydantic import BaseModel, ConfigDict, Field


class OrderLineCreate(BaseModel):
    producto_id: int
    cantidad: int = Field(ge=1, le=20)


class OrderCreate(BaseModel):
    cliente_nombre: str = Field(min_length=2, max_length=160)
    cliente_email: str = Field(min_length=5, max_length=254)
    cliente_telefono: str = Field(min_length=7, max_length=30)
    items: list[OrderLineCreate] = Field(min_length=1, max_length=30)


class OrderItemRead(BaseModel):
    producto_id: int
    nombre_producto: str
    precio_unitario: int
    cantidad: int

    model_config = ConfigDict(from_attributes=True)


class OrderRead(BaseModel):
    id: int
    cliente_nombre: str
    total: int
    estado: str
    items: list[OrderItemRead]

    model_config = ConfigDict(from_attributes=True)
