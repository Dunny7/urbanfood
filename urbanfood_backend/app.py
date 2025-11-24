from flask import Flask
from flask_cors import CORS  # ✅ Permitir peticiones desde otros orígenes
from extensions import db
from flask_socketio import SocketIO
from routes import main  # ✅ Blueprint con las rutas principales
from routes_auth import auth

socketio = SocketIO(cors_allowed_origins="*")

def create_app():
    app = Flask(__name__)
    CORS(app)  # ✅ Habilitar CORS

    # 🔧 Configuración de la base de datos
    app.config['SQLALCHEMY_DATABASE_URI'] = 'mysql+pymysql://root:218160190Boby%23@localhost/urbanfood'
    app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False

    # 🔗 Inicializar extensiones
    db.init_app(app)
    socketio.init_app(app)

    # 🧭 Registrar rutas
    app.register_blueprint(main)
    app.register_blueprint(auth, url_prefix='/auth')

    # 🧾 Mostrar rutas disponibles (opcional, útil para depurar)
    print("\n✅ Flask loaded routes:")
    for rule in app.url_map.iter_rules():
        print("-", rule)

    return app


# 🚀 Inicialización del servidor
app = create_app()
if __name__ == "__main__":
    socketio.run(app, host="0.0.0.0", port=5000, debug=True)
    

