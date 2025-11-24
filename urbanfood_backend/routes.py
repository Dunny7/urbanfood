from flask import Blueprint, request, jsonify, send_file
from extensions import db
from models import Product, Sale, SaleItem
from datetime import datetime
from reportlab.lib.pagesizes import letter
from reportlab.pdfgen import canvas
import io

main = Blueprint('main', __name__)

@main.route('/')
def home():
    return jsonify({"message": "Urban Food Backend activo"})

# --- Mostrar todos los productos ---
@main.route('/products', methods=['GET'])
def get_products():
    products = Product.query.all()
    return jsonify([
        {"id": p.id, "name": p.name, "price": p.price}
        for p in products
    ])

# --- Registrar una venta y generar comanda (PDF) ---
@main.route('/sales', methods=['POST'])
def create_sale():
    data = request.get_json()
    items = data.get('items', [])
    payment_method = data.get('payment_method', 'efectivo')

    if not items:
        return jsonify({"error": "No hay productos en la venta"}), 400

    total = 0
    sale = Sale(total=0, payment_method=payment_method)
    db.session.add(sale)
    db.session.flush()  # Obtener ID antes del commit

    comanda_items = []

    for item in items:
        product = Product.query.get(item['product_id'])
        if not product:
            return jsonify({"error": f"Producto ID {item['product_id']} no existe"}), 404

        quantity = int(item['quantity'])
        price = product.price  # ✅ Obtener precio del producto
        subtotal = price * quantity
        total += subtotal

        sale_item = SaleItem(
            sale_id=sale.id,
            product_id=product.id,
            quantity=quantity,
            price=price,
            subtotal=subtotal
        )
        db.session.add(sale_item)

        comanda_items.append({
            "producto": product.name,
            "cantidad": quantity,
            "subtotal": subtotal
        })

    sale.total = total
    db.session.commit()

    # 🧾 Generar PDF de la comanda en memoria
    buffer = io.BytesIO()
    p = canvas.Canvas(buffer, pagesize=letter)
    p.setFont("Helvetica", 12)

    p.drawString(230, 750, "URBAN FOOD")
    p.drawString(210, 735, "Comanda de Venta")
    p.line(30, 730, 580, 730)

    p.drawString(50, 710, f"ID Venta: {sale.id}")
    p.drawString(50, 695, f"Fecha: {datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S')}")
    p.drawString(50, 670, "Producto")
    p.drawString(250, 670, "Cant.")
    p.drawString(350, 670, "Subtotal")
    p.line(30, 665, 580, 665)

    y = 650
    for item in comanda_items:
        p.drawString(50, y, item['producto'])
        p.drawString(260, y, str(item['cantidad']))
        p.drawString(350, y, f"${item['subtotal']}")
        y -= 20

    p.line(30, y - 5, 580, y - 5)
    p.drawString(300, y - 25, f"TOTAL: ${total}")
    p.drawString(200, y - 60, "¡Gracias por su compra!")
    p.save()
    buffer.seek(0)

       # 💾 Enviar el PDF como descarga forzada
    response = send_file(
        buffer,
        as_attachment=True,
        download_name=f"comanda_{sale.id}.pdf",
        mimetype='application/pdf'
    )
    response.headers["Content-Disposition"] = f"attachment; filename=comanda_{sale.id}.pdf"
    return response

