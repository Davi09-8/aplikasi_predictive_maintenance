from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.database import engine, Base
from app.routes import auth_routes, user_routes, machine_routes, prediction_routes, dashboard_routes

try:
    Base.metadata.create_all(bind=engine)
except Exception as e:
    print(f"Warning: Gagal inisialisasi tabel database otomatis. Error: {e}")

app = FastAPI(
    title='Sistem Prediksi Kegagalan Mesin untuk Predictive Maintenance',
    description='Backend API untuk mendeteksi kegagalan mesin menggunakan Extra Trees Classifier',
    version='1.0.0'
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*']
)

app.include_router(auth_routes.router)
app.include_router(user_routes.router)
app.include_router(machine_routes.router)
app.include_router(prediction_routes.router)
app.include_router(dashboard_routes.router)

@app.get('/')
def read_root():
    return {
        'status': 'online',
        'message': 'Sistem API Predictive Maintenance Aktif',
        'docs_url': '/docs'
    }
