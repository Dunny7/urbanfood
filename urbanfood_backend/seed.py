from app import app, db
from models import Product

def seed():
    products = [
        {"name": "Mini H", "price": 5500},
        {"name": "H sin T", "price": 10000},
        {"name": "H con T", "price": 11000},
        {"name": "H doble", "price": 18000},
        {"name": "P sin T", "price": 8000},
        {"name": "P con T", "price": 9000},
        {"name": "Coca-Cola", "price": 3000},
        {"name": "Cuatro", "price": 3000},
        {"name": "Jugos", "price": 2000},
        {"name": "Té", "price": 2000},
        {"name": "Agua", "price": 2000},
        {"name": "A Queso", "price": 1000},
        {"name": "A Tocino", "price": 1000},
        {"name": "Caja Llevar", "price": 500},
    ]

    with app.app_context():
        db.drop_all()
        db.create_all()

        for item in products:
            db.session.add(Product(name=item["name"], price=item["price"]))

        db.session.commit()
        print("✅ Productos iniciales insertados correctamente.")

if __name__ == "__main__":
    seed()
