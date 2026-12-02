from datetime import date

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.models.appointment import Appointment
from app.models.service import Service
from app.schemas.appointment import AppointmentCreate, AppointmentRead

router = APIRouter(prefix="/appointments", tags=["appointments"])


@router.post("", response_model=AppointmentRead, status_code=status.HTTP_201_CREATED)
def create_appointment(
    appointment: AppointmentCreate,
    db: Session = Depends(get_db),
) -> Appointment:
    service = db.scalar(
        select(Service).where(
            Service.id == appointment.servicio_id,
            Service.activo.is_(True),
        )
    )
    if service is None:
        raise HTTPException(status_code=404, detail="El servicio seleccionado no está disponible.")
    if appointment.fecha < date.today():
        raise HTTPException(status_code=422, detail="La fecha de la cita debe ser hoy o posterior.")

    record = Appointment(**appointment.model_dump())
    db.add(record)
    db.commit()
    db.refresh(record)
    return record
