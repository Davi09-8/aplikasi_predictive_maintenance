# Sistem Prediksi Kegagalan Mesin untuk Predictive Maintenance

Projek ini adalah sistem lengkap (*end-to-end*) untuk melakukan prediksi kegagalan mesin berbasis sensor menggunakan Machine Learning. Projek dirancang dengan arsitektur modern yang memisahkan Backend API, Machine Learning Engine, Database Relasional, dan Frontend Mobile App. Cocok untuk tugas akhir/projek capstone mahasiswa.

---

## 📁 Struktur Folder Projek
```
aplikasi/
├── database.sql                  # Script inisialisasi database MySQL
├── backend/                      # Python FastAPI Backend & Machine Learning
│   ├── app/
│   │   ├── ml/
│   │   │   ├── train_model.py    # Pipeline training & evaluasi model ML
│   │   │   ├── predict.py        # Logic klasifikasi model target & failure
│   │   │   ├── model_target.pkl  # Binary model deteksi failure (Extra Trees)
│   │   │   ├── model_failure_type.pkl # Binary model jenis kerusakan (Extra Trees)
│   │   │   ├── encoder_type.pkl  # Encoder tipe mesin L/M/H
│   │   │   └── label_encoder_failure.pkl # Encoder jenis kerusakan string
│   │   ├── routes/
│   │   │   ├── auth_routes.py    # Registrasi & Login JWT
│   │   │   ├── user_routes.py    # CRUD User (Admin Only)
│   │   │   ├── machine_routes.py # CRUD Mesin
│   │   │   ├── prediction_routes.py # Endpoint sensor manual & upload CSV
│   │   │   └── dashboard_routes.py # API analitik grafik & metrik
│   │   ├── utils/
│   │   │   └── recommendation.py # Pemetaan saran perbaikan mekanikal
│   │   ├── main.py               # Entry point FastAPI & CORS
│   │   ├── database.py           # Inisialisasi koneksi SQLAlchemy ORM
│   │   ├── models.py             # Schema tabel database SQLAlchemy
│   │   ├── schemas.py            # Validasi input & output Pydantic
│   │   └── auth.py               # Token JWT & Bcrypt password hasher
│   ├── dataset/
│   │   └── predictive_maintenance.csv # Dataset AI4I 2020 (diunduh otomatis)
│   ├── .env                      # Variabel lingkungan database & JWT
│   └── requirements.txt          # Library Python
└── frontend/                     # Flutter Mobile Application
    ├── pubspec.yaml              # Dependensi Flutter (http, provider, fl_chart, dll)
    └── lib/
        ├── main.dart             # Konfigurasi Provider & ThemeData
        ├── config/
        │   └── api_config.dart   # URL Endpoint API
        ├── models/
        │   ├── user_model.dart
        │   ├── machine_model.dart
        │   └── prediction_model.dart
        ├── services/
        │   ├── auth_service.dart
        │   ├── machine_service.dart
        │   ├── prediction_service.dart
        │   └── dashboard_service.dart
        ├── providers/
        │   ├── auth_provider.dart
        │   ├── machine_provider.dart
        │   └── prediction_provider.dart
        ├── screens/
        │   ├── splash_screen.dart
        │   ├── login_screen.dart
        │   ├── register_screen.dart
        │   ├── admin_dashboard_screen.dart
        │   ├── user_dashboard_screen.dart
        │   ├── machine_list_screen.dart
        │   ├── user_management_screen.dart
        │   ├── prediction_form_screen.dart
        │   ├── upload_csv_screen.dart
        │   ├── prediction_result_screen.dart
        │   ├── prediction_history_screen.dart
        │   └── prediction_detail_screen.dart
        └── widgets/
            ├── custom_button.dart
            ├── custom_textfield.dart
            ├── status_card.dart
            └── chart_widget.dart
```

---

## 🛠️ Cara Menjalankan Backend FastAPI & Machine Learning

### 1. Prasyarat Database MySQL
1. Pastikan XAMPP atau MySQL Server Anda aktif.
2. Buat database bernama `predictive_maintenance_db` (Anda juga dapat mengimpor file `database.sql` di MySQL client seperti phpMyAdmin/DBeaver, namun backend akan otomatis membuat database dan seluruh tabelnya jika belum ada).

### 2. Setup Virtual Environment & Install Library
Buka terminal/PowerShell di folder `backend/`:
```bash
# Membuat Virtual Environment (Opsional)
python -m venv venv
venv\Scripts\activate

# Menginstal Dependensi
pip install -r requirements.txt
```

### 3. Training Machine Learning Model
Jalankan script training untuk mengunduh dataset Kaggle secara otomatis, melatih Extra Trees Classifiers, dan menyimpannya:
```bash
python app/ml/train_model.py
```
*Script ini akan memproses dataset, menerapkan SMOTE untuk mengatasi ketimpangan kelas, menghasilkan 4 file pickle (`.pkl`), dan menyimpan metrik evaluasi model di tabel database.*

### 4. Jalankan Server FastAPI
Mulai server backend menggunakan Uvicorn:
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
*Server akan berjalan di `http://localhost:8000`. Dokumentasi interaktif Swagger UI dapat diakses di `http://localhost:8000/docs`.*

---

## 📱 Cara Menjalankan Frontend Flutter

### 1. Konfigurasi Endpoint API
Buka file `frontend/lib/config/api_config.dart` dan sesuaikan IP backend:
- Untuk emulator Android default: `http://10.0.2.2:8000` (sudah diset sebagai default).
- Untuk web browser / desktop: `http://127.0.0.1:8000`.
- Untuk HP Fisik: Hubungkan HP dan Laptop ke Wi-Fi yang sama, lalu ganti dengan IP lokal laptop Anda (misal: `http://192.168.1.15:8000`).

### 2. Install Package & Jalankan Aplikasi
Buka terminal baru di folder `frontend/`:
```bash
# Mengambil Package/Dependensi
flutter pub get

# Menjalankan Aplikasi
flutter run
```

---

## 🚀 Panduan Pengujian API Menggunakan Postman / Swagger UI

### 1. Autentikasi

#### Register Akun Baru
- **Endpoint**: `POST /auth/register`
- **Body (JSON)**:
```json
{
  "username": "teknisi_budi",
  "password": "password123",
  "nama_lengkap": "Budi Santoso",
  "role": "teknisi"
}
```
*(Catatan: Akun pertama kali yang didaftarkan ke sistem otomatis diset sebagai **admin** agar mempermudah evaluasi projek).*

#### Login Akun
- **Endpoint**: `POST /auth/login`
- **Body (JSON)**:
```json
{
  "username": "teknisi_budi",
  "password": "password123"
}
```
- **Response**: Mengembalikan token JWT (`access_token`) dan detail role. Masukkan token ini ke tab **Authorization (Bearer Token)** di Postman untuk mengakses endpoint terproteksi.

---

### 2. CRUD Mesin (Memerlukan Token Admin)

#### Tambah Mesin Baru
- **Endpoint**: `POST /machines`
- **Headers**: `Authorization: Bearer <TOKEN_ADMIN>`
- **Body (JSON)**:
```json
{
  "product_id": "M14860",
  "type": "M",
  "nama_mesin": "CNC Milling Machine 01",
  "lokasi_lini": "Lini Assembly A"
}
```

#### Ambil Semua Mesin (Bisa diakses Teknisi & Admin)
- **Endpoint**: `GET /machines`
- **Headers**: `Authorization: Bearer <TOKEN>`

---

### 3. Prediksi Kegagalan Mesin

#### Input Telemetry Manual (Single Prediction)
- **Endpoint**: `POST /predict/manual`
- **Headers**: `Authorization: Bearer <TOKEN>`
- **Body (JSON)**:
```json
{
  "machine_id": 1,
  "type": "M",
  "air_temperature": 298.2,
  "process_temperature": 308.6,
  "rotational_speed": 1400,
  "torque": 46.5,
  "tool_wear": 120
}
```
- **Response**:
```json
{
  "prediction_result": "Normal",
  "failure_type": "No Failure",
  "probability": 0.99,
  "recommendation": "Mesin dalam kondisi normal. Tetap lakukan monitoring berkala.",
  "id": 1,
  "user_id": 2,
  "machine_id": 1,
  "type": "M",
  "created_at": "2026-06-02T20:55:00"
}
```

#### Prediksi Batch (Upload CSV)
- **Endpoint**: `POST /predict/upload-csv`
- **Headers**: `Authorization: Bearer <TOKEN>`
- **Body (form-data)**:
  - Key: `file` (pilih file `predictive_maintenance.csv` dari folder dataset atau CSV sensor yang disesuaikan).
- **Response**: Mengembalikan array of JSON hasil klasifikasi dan rekomendasi untuk setiap baris sensor yang diproses.

---

### 4. Dashboard (Mendukung Hak Akses)

#### Ringkasan Dashboard (Summary)
- **Endpoint**: `GET /dashboard/summary`
- **Headers**: `Authorization: Bearer <TOKEN>`
- *Admin akan menerima total statistik seluruh sistem, sedangkan Teknisi hanya menerima data statistik prediksi pribadi mereka.*

#### Grafik Analitik (Chart)
- **Endpoint**: `GET /dashboard/chart`
- **Headers**: `Authorization: Bearer <TOKEN>`
- *Mengembalikan dataset distribusi kegagalan (Pie Chart) dan tren harian (Line Chart).*

#### Performa Model Machine Learning (Model Metrics)
- **Endpoint**: `GET /dashboard/model-metrics`
- **Headers**: `Authorization: Bearer <TOKEN>`
- *Mengembalikan metrik akurasi, presisi, recall, dan f1-score model Extra Trees yang tersimpan di database.*
