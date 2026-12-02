import getpass

from sqlalchemy import select

from app.core.security import hash_password
from app.db.session import SessionLocal
from app.models.user import User


def main() -> None:
    email = input("Correo de administradora: ").strip().lower()
    name = input("Nombre: ").strip()
    password = getpass.getpass("Contraseña (mínimo 10 caracteres): ")
    if len(password) < 10:
        raise SystemExit("La contraseña debe tener al menos 10 caracteres.")
    with SessionLocal.begin() as db:
        if db.scalar(select(User.id).where(User.email == email)) is not None:
            raise SystemExit("Ya existe una cuenta con ese correo.")
        db.add(
            User(
                nombre=name,
                email=email,
                password_hash=hash_password(password),
                rol="admin",
            )
        )
    print("Cuenta de administradora creada.")


if __name__ == "__main__":
    main()
