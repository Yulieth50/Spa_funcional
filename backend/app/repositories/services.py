from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.service import Service


def list_active_services(db: Session) -> list[Service]:
    statement = select(Service).where(Service.activo.is_(True)).order_by(Service.nombre)
    return list(db.scalars(statement))
