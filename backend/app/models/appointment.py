from datetime import date, time

from sqlalchemy import Date, ForeignKey, Integer, String, Time
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base


class Appointment(Base):
    __tablename__ = "citas"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    servicio_id: Mapped[int] = mapped_column(ForeignKey("servicios.id"), nullable=False, index=True)
    empleado_id: Mapped[int | None] = mapped_column(
        ForeignKey("empleados.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    cliente_nombre: Mapped[str] = mapped_column(String(160), nullable=False)
    cliente_email: Mapped[str | None] = mapped_column(String(254))
    cliente_telefono: Mapped[str] = mapped_column(String(30), nullable=False)
    fecha: Mapped[date] = mapped_column(Date, nullable=False, index=True)
    hora: Mapped[time] = mapped_column(Time, nullable=False)
    estado: Mapped[str] = mapped_column(String(40), nullable=False, default="Pendiente")
