from sqlalchemy import Boolean, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base


class Service(Base):
    __tablename__ = "servicios"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    nombre: Mapped[str] = mapped_column(String(160), nullable=False, index=True)
    descripcion: Mapped[str | None] = mapped_column(Text)
    categoria: Mapped[str | None] = mapped_column(String(80))
    precio: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    duracion_minutos: Mapped[int] = mapped_column(Integer, nullable=False, default=60)
    activo: Mapped[bool] = mapped_column(Boolean, nullable=False, default=True)
