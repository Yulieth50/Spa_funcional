from sqlalchemy import select

from app.db.base import Base
from app.db.session import SessionLocal, engine
from app.models import Product, Service

SERVICES = [
    ("Alisado Brasileño", "cabello", 120_000, 210, "Keratina para un cabello liso y libre de frizz."),
    ("Coloración & Mechas", "cabello", 80_000, 150, "Color y mechas personalizados para tu cabello."),
    ("Manicure & Pedicure", "manos-pies", 35_000, 45, "Cuidado y esmaltado para manos y pies."),
    ("Corte & Estilo", "cabello", 30_000, 45, "Corte moderno y asesoría de imagen."),
    ("Tratamientos Capilares", "cabello", 55_000, 60, "Hidratación profunda y reconstrucción capilar."),
    ("Spa Facial", "facial", 70_000, 60, "Limpieza, hidratación premium y masaje relajante."),
]

PRODUCTS = [
    ("Shampoo Keratina Profesional", "TIGI Bed Head", "Capilar", "750 ml", "/img/Productos/Shampoo.png", 38_000),
    ("Mascarilla Capilar Nutritiva", "Schwarzkopf", "Tratamiento", "500 ml", "/img/Productos/Mascarilla.png", 57_000),
    ("Sérum Anti-frizz Perfector", "Redken", "Anti-frizz", "150 ml", "/img/Productos/Serumn.png", 40_000),
    ("Esmalte Gel Permanente", "OPI", "Nail art", "15 ml", "/img/Productos/Esmalte.png", 23_000),
    ("Aceite Capilar Marroquí", "Moroccanoil", "Capilar", "100 ml", "/img/Productos/Aceite.png", 62_000),
    ("Crema Hidratante Facial SPF 50", "La Roche-Posay", "Facial", "40 ml", "/img/Productos/Crema.png", 78_000),
    ("Tónico Anticaída Capilar", "Kérastase", "Capilar", "90 ml", "/img/Productos/Tonico.png", 85_000),
    ("Kit Manicure Profesional", "Essie", "Nail care", "Set de esmaltes", "/img/Productos/Set-Pedicure.png", 95_000),
]


def initialize_database() -> None:
    Base.metadata.create_all(bind=engine)
    with SessionLocal.begin() as db:
        existing_services = set(db.scalars(select(Service.nombre)))
        for name, category, price, duration, description in SERVICES:
            if name not in existing_services:
                db.add(Service(
                    nombre=name,
                    categoria=category,
                    precio=price,
                    duracion_minutos=duration,
                    descripcion=description,
                ))

        existing_products = set(db.scalars(select(Product.nombre)))
        for name, brand, category, size, image, price in PRODUCTS:
            if name not in existing_products:
                db.add(Product(
                    nombre=name,
                    marca=brand,
                    categoria=category,
                    presentacion=size,
                    imagen=image,
                    precio=price,
                    stock=10,
                ))


if __name__ == "__main__":
    initialize_database()
