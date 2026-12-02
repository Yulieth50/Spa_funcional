from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.schemas.service import ServiceRead
from app.services.catalog import list_services

router = APIRouter(prefix="/services", tags=["services"])


@router.get("", response_model=list[ServiceRead])
def get_services(db: Session = Depends(get_db)) -> list[ServiceRead]:
    return list_services(db)
