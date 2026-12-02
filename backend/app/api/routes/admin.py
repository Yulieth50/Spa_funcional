from fastapi import APIRouter, Depends, HTTPException, Response, status
from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.api.dependencies import require_roles
from app.core.security import hash_password
from app.db.session import get_db
from app.models.appointment import Appointment
from app.models.employee import Employee
from app.models.order import Order
from app.models.product import Product
from app.models.service import Service
from app.models.user import User
from app.schemas.admin import (
    AppointmentAdminRead,
    AppointmentUpdate,
    EmployeeCreate,
    OverviewRead,
    ProductCreate,
    ProductUpdate,
    ServiceCreate,
    ServiceUpdate,
)
from app.schemas.product import ProductRead
from app.schemas.service import ServiceRead

router = APIRouter(prefix="/admin", tags=["administration"])
admin_only = require_roles("admin", "administrador")


@router.get("/services", response_model=list[ServiceRead])
def list_services(
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> list[Service]:
    return list(db.scalars(select(Service).order_by(Service.nombre)))


@router.post("/services", response_model=ServiceRead, status_code=status.HTTP_201_CREATED)
def create_service(
    payload: ServiceCreate,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> Service:
    service = Service(**payload.model_dump())
    db.add(service)
    db.commit()
    db.refresh(service)
    return service


@router.patch("/services/{service_id}", response_model=ServiceRead)
def update_service(
    service_id: int,
    payload: ServiceUpdate,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> Service:
    service = db.get(Service, service_id)
    if service is None:
        raise HTTPException(status_code=404, detail="No se encontró el servicio.")
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(service, field, value)
    db.commit()
    db.refresh(service)
    return service


@router.delete("/services/{service_id}", status_code=status.HTTP_204_NO_CONTENT)
def archive_service(
    service_id: int,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> Response:
    service = db.get(Service, service_id)
    if service is None:
        raise HTTPException(status_code=404, detail="No se encontró el servicio.")
    service.activo = False
    db.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/products", response_model=list[ProductRead])
def list_products(
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> list[Product]:
    return list(db.scalars(select(Product).order_by(Product.nombre)))


@router.post("/products", response_model=ProductRead, status_code=status.HTTP_201_CREATED)
def create_product(
    payload: ProductCreate,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> Product:
    product = Product(**payload.model_dump())
    db.add(product)
    db.commit()
    db.refresh(product)
    return product


@router.patch("/products/{product_id}", response_model=ProductRead)
def update_product(
    product_id: int,
    payload: ProductUpdate,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> Product:
    product = db.get(Product, product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="No se encontró el producto.")
    for field, value in payload.model_dump(exclude_unset=True).items():
        setattr(product, field, value)
    db.commit()
    db.refresh(product)
    return product


@router.delete("/products/{product_id}", status_code=status.HTTP_204_NO_CONTENT)
def archive_product(
    product_id: int,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> Response:
    product = db.get(Product, product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="No se encontró el producto.")
    product.activo = False
    db.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)


@router.get("/overview", response_model=OverviewRead)
def overview(db: Session = Depends(get_db), _user: User = Depends(admin_only)) -> OverviewRead:
    return OverviewRead(
        servicios=db.scalar(
            select(func.count()).select_from(Service).where(Service.activo.is_(True))
        ) or 0,
        productos=db.scalar(
            select(func.count()).select_from(Product).where(Product.activo.is_(True))
        ) or 0,
        empleados=db.scalar(
            select(func.count()).select_from(Employee).where(Employee.activo.is_(True))
        ) or 0,
        citas_pendientes=db.scalar(
            select(func.count()).select_from(Appointment).where(Appointment.estado == "Pendiente")
        ) or 0,
        pedidos_pendientes=db.scalar(
            select(func.count()).select_from(Order).where(Order.estado == "Pendiente de pago")
        ) or 0,
    )


@router.get("/appointments", response_model=list[AppointmentAdminRead])
def list_appointments(
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> list[AppointmentAdminRead]:
    rows = db.execute(
        select(Appointment, Service.nombre)
        .join(Service, Appointment.servicio_id == Service.id)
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


@router.get("/employees")
def list_employees(
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> list[dict[str, int | str | bool]]:
    employees = db.scalars(select(Employee).order_by(Employee.nombre))
    return [
        {
            "id": employee.id,
            "nombre": employee.nombre,
            "especialidad": employee.especialidad or "",
            "activo": employee.activo,
        }
        for employee in employees
    ]


@router.patch("/appointments/{appointment_id}", response_model=AppointmentAdminRead)
def update_appointment(
    appointment_id: int,
    payload: AppointmentUpdate,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> AppointmentAdminRead:
    appointment = db.get(Appointment, appointment_id)
    if appointment is None:
        raise HTTPException(status_code=404, detail="No se encontró la cita.")
    if "empleado_id" in payload.model_fields_set and payload.empleado_id is not None:
        employee = db.get(Employee, payload.empleado_id)
        if employee is None or not employee.activo:
            raise HTTPException(status_code=422, detail="La empleada seleccionada no está disponible.")
        appointment.empleado_id = employee.id
    elif "empleado_id" in payload.model_fields_set:
        appointment.empleado_id = None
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


@router.post("/employees", status_code=status.HTTP_201_CREATED)
def create_employee(
    payload: EmployeeCreate,
    db: Session = Depends(get_db),
    _user: User = Depends(admin_only),
) -> dict[str, int | str]:
    email = payload.email.strip().lower()
    employee = Employee(nombre=payload.nombre.strip(), especialidad=payload.especialidad.strip())
    db.add(employee)
    db.flush()
    user = User(
        nombre=employee.nombre,
        email=email,
        password_hash=hash_password(payload.password),
        rol="empleada",
        empleado_id=employee.id,
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Ya existe una cuenta con ese correo.") from None
    return {"id": employee.id, "nombre": employee.nombre, "email": user.email}
