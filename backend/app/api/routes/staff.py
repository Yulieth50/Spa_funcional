from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.dependencies import require_roles
from app.db.session import get_db
from app.models.appointment import Appointment
from app.models.service import Service
from app.models.user import User
from app.schemas.admin import AppointmentAdminRead, AppointmentUpdate

router = APIRouter(prefix="/staff", tags=["staff"])
staff_only = require_roles("empleada", "trabajadora", "trabajador")
ALLOWED_STAFF_STATUSES = {"Confirmada", "En curso", "Completada", "Cancelada"}


@router.get("/appointments", response_model=list[AppointmentAdminRead])
def list_my_appointments(
    db: Session = Depends(get_db),
    user: User = Depends(staff_only),
) -> list[AppointmentAdminRead]:
    if user.empleado_id is None:
        raise HTTPException(status_code=403, detail="La cuenta no está asociada a una empleada.")
    rows = db.execute(
        select(Appointment, Service.nombre)
        .join(Service, Appointment.servicio_id == Service.id)
        .where(Appointment.empleado_id == user.empleado_id)
        .order_by(Appointment.fecha, Appointment.hora)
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


@router.patch("/appointments/{appointment_id}", response_model=AppointmentAdminRead)
def update_my_appointment(
    appointment_id: int,
    payload: AppointmentUpdate,
    db: Session = Depends(get_db),
    user: User = Depends(staff_only),
) -> AppointmentAdminRead:
    if user.empleado_id is None:
        raise HTTPException(status_code=403, detail="La cuenta no está asociada a una empleada.")
    if payload.estado not in ALLOWED_STAFF_STATUSES or "empleado_id" in payload.model_fields_set:
        raise HTTPException(status_code=403, detail="No puedes cambiar ese estado o asignación.")
    appointment = db.scalar(
        select(Appointment).where(
            Appointment.id == appointment_id,
            Appointment.empleado_id == user.empleado_id,
        )
    )
    if appointment is None:
        raise HTTPException(status_code=404, detail="No se encontró una cita asignada a tu cuenta.")
    appointment.estado = payload.estado
    db.commit()
    db.refresh(appointment)
    service = db.get(Service, appointment.servicio_id)
    if service is None:
        raise HTTPException(status_code=404, detail="No se encontró el servicio de la cita.")
    return AppointmentAdminRead(
        id=appointment.id,
        servicio_id=appointment.servicio_id,
        servicio_nombre=service.nombre,
        empleado_id=appointment.empleado_id,
        cliente_nombre=appointment.cliente_nombre,
        cliente_email=appointment.cliente_email,
        cliente_telefono=appointment.cliente_telefono,
        fecha=appointment.fecha,
        hora=appointment.hora,
        estado=appointment.estado,
    )
