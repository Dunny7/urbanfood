from flask import Blueprint, request, jsonify
from extensions import db
from models import User

auth = Blueprint('auth', __name__, url_prefix='/auth')

# 🧾 Registrar usuarios (solo para pruebas)
@auth.route('/register', methods=['POST'])
def register():
    data = request.get_json()
    name = data.get('name')
    email = data.get('email')
    password = data.get('password')
    role = data.get('role', 'employee')  # 'owner' o 'employee'

    if not all([name, email, password]):
        return jsonify({'error': 'Faltan datos'}), 400

    if User.query.filter_by(email=email).first():
        return jsonify({'error': 'El correo ya existe'}), 400

    user = User(name=name, email=email, role=role)
    user.set_password(password)
    db.session.add(user)
    db.session.commit()

    return jsonify({'message': f'Usuario {name} creado con rol {role}'}), 201


# 🔐 Login
@auth.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    email = data.get('email')
    password = data.get('password')

    user = User.query.filter_by(email=email).first()

    if not user or not user.check_password(password):
        return jsonify({'error': 'Credenciales inválidas'}), 401

    return jsonify({
        'message': f'Bienvenido {user.name}',
        'role': user.role
    })
