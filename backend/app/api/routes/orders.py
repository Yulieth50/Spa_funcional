from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.db.session import get_db
from app.models.order import Order, OrderItem
from app.models.product import Product
from app.schemas.order import OrderCreate, OrderRead

router = APIRouter(prefix="/orders", tags=["orders"])


@router.post("", response_model=OrderRead, status_code=status.HTTP_201_CREATED)
def create_order(order: OrderCreate, db: Session = Depends(get_db)) -> Order:
    quantities: dict[int, int] = {}
    for item in order.items:
        quantities[item.producto_id] = quantities.get(item.producto_id, 0) + item.cantidad
    if any(quantity > 20 for quantity in quantities.values()):
        raise HTTPException(status_code=422, detail="La cantidad máxima por producto es 20.")

    products = list(
        db.scalars(
            select(Product)
            .where(Product.id.in_(quantities), Product.activo.is_(True))
            .with_for_update()
        )
    )
    by_id = {product.id: product for product in products}
    if len(by_id) != len(quantities):
        raise HTTPException(status_code=404, detail="Uno o más productos ya no están disponibles.")
    for product_id, quantity in quantities.items():
        if by_id[product_id].stock < quantity:
            raise HTTPException(
                status_code=409,
                detail=f"Stock insuficiente para {by_id[product_id].nombre}.",
            )

    lines = [
        OrderItem(
            producto_id=product_id,
            nombre_producto=by_id[product_id].nombre,
            precio_unitario=by_id[product_id].precio,
            cantidad=quantity,
        )
        for product_id, quantity in quantities.items()
    ]
    record = Order(
        cliente_nombre=order.cliente_nombre,
        cliente_email=order.cliente_email,
        cliente_telefono=order.cliente_telefono,
        total=sum(line.precio_unitario * line.cantidad for line in lines),
        items=lines,
    )
    for product_id, quantity in quantities.items():
        by_id[product_id].stock -= quantity

    db.add(record)
    db.commit()
    db.refresh(record)
    return record
