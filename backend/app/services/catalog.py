from sqlalchemy.orm import Session

from app.models.service import Service
from app.repositories.services import list_active_services


def list_services(db: Session) -> list[Service]:
    return list_active_services(db)
