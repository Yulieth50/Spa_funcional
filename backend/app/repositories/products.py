from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.product import Product


def list_available_products(db: Session) -> list[Product]:
    statement = (
        select(Product)
        .where(Product.activo.is_(True), Product.stock > 0)
        .order_by(Product.nombre)
    )
    return list(db.scalars(statement))
