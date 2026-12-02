from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.dependencies import require_roles
from app.db.session import get_db
from app.models.appointment import Appointment
from app.models.service import Service
from app.models.user import User
from app.schemas.admin import AppointmentAdminRead

router = APIRouter(prefix="/account", tags=["customer account"])
customer_only = require_roles("cliente", "clienta")


@router.get("/appointments", response_model=list[AppointmentAdminRead])
def list_customer_appointments(
    db: Session = Depends(get_db),
    user: User = Depends(customer_only),
) -> list[AppointmentAdminRead]:
    rows = db.execute(
        select(Appointment, Service.nombre)
        .join(Service, Appointment.servicio_id == Service.id)
        .where(Appointment.cliente_email == user.email)
        .order_by(Appointment.fecha.desc(), Appointment.hora.desc())
    ).all()
    return [
        AppointmentAdminRead(
            id=appointment.id,
            servicio_id=appointment.servicio_id,
            servicio_nombre=service_name,
            empleado_id=appointment.empleado_id,
            cliente_nombre=appointment.cliente_nombre,
            cliente_email=appointment.cliente_email,
            cliente_telefono=appointment.cliente_telefono,
            fecha=appointment.fecha,
            hora=appointment.hora,
            estado=appointment.estado,
        )
        for appointment, service_name in rows
    ]
