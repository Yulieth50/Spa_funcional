from app.db.base import Base
from app.db.session import engine
from app.models import Service


def initialize_database() -> None:
    Base.metadata.create_all(bind=engine)


if __name__ == "__main__":
    initialize_database()
