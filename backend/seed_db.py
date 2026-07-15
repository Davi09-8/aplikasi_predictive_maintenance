import os
import sys
import datetime
from sqlalchemy.orm import Session

# Tambahkan root backend ke path agar bisa import modul app
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from app.database import SessionLocal, engine, Base
from app import models, auth

def seed():
    # Pastikan semua tabel database terbuat
    Base.metadata.create_all(bind=engine)
    
    db = SessionLocal()
    try:
        # 1. Cek apakah sudah ada data User
        if db.query(models.User).count() > 0:
            print("Database sudah berisi data. Proses seeding dibatalkan.")
            return

        print("=== Memulai Seeding Database ===")

        # 2. Tambah Data User
        print("Menambahkan data user default...")
        admin_pwd = auth.get_password_hash("password123")
        teknisi_pwd = auth.get_password_hash("password123")

        admin_user = models.User(
            username="admin",
            email="admin@example.com",
            password=admin_pwd,
            nama_lengkap="Administrator Utama",
            role="admin"
        )
        teknisi_user = models.User(
            username="teknisi",
            email="teknisi@example.com",
            password=teknisi_pwd,
            nama_lengkap="Teknisi Lapangan",
            role="teknisi"
        )
        db.add_all([admin_user, teknisi_user])
        db.commit()

        # 3. Tambah Data Mesin
        print("Menambahkan data mesin default...")
        m1 = models.Machine(
            product_id="M12345",
            type="L",
            nama_mesin="Mesin Bubut CNC Lathe-A",
            lokasi_lini="Lini Produksi A"
        )
        m2 = models.Machine(
            product_id="M67890",
            type="M",
            nama_mesin="Mesin Milling CNC-B",
            lokasi_lini="Lini Produksi B"
        )
        m3 = models.Machine(
            product_id="H54321",
            type="H",
            nama_mesin="Mesin Press Hidrolik High-Load",
            lokasi_lini="Lini Perakitan"
        )
        db.add_all([m1, m2, m3])
        db.commit()

        # Refresh objects to get IDs
        db.refresh(admin_user)
        db.refresh(teknisi_user)
        db.refresh(m1)
        db.refresh(m2)
        db.refresh(m3)

        # 4. Tambah Model Metrics Mock
        print("Menambahkan metrik model default...")
        metric_target = models.ModelMetric(
            model_name="model_target",
            accuracy=0.985,
            precision_score=0.972,
            recall_score=0.965,
            f1_score=0.968
        )
        metric_failure = models.ModelMetric(
            model_name="model_failure_type",
            accuracy=0.923,
            precision_score=0.905,
            recall_score=0.898,
            f1_score=0.901
        )
        db.add_all([metric_target, metric_failure])

        # 5. Tambah Prediction Logs untuk visualisasi grafik
        print("Menambahkan histori pengujian sensor (log prediksi)...")
        now = datetime.datetime.utcnow()
        
        # Buat daftar data histori pengujian 7 hari terakhir
        logs = []
        
        # Hari ini - 6 hari lalu
        log_data = [
            # Hari ini - 6
            {"days_ago": 6, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.99},
            {"days_ago": 6, "machine": m2, "result": "Normal", "fail_type": "No Failure", "prob": 0.98},
            # Hari ini - 5
            {"days_ago": 5, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.99},
            {"days_ago": 5, "machine": m3, "result": "Failure", "fail_type": "Power Failure", "prob": 0.92},
            # Hari ini - 4
            {"days_ago": 4, "machine": m2, "result": "Normal", "fail_type": "No Failure", "prob": 0.97},
            {"days_ago": 4, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.99},
            # Hari ini - 3
            {"days_ago": 3, "machine": m3, "result": "Normal", "fail_type": "No Failure", "prob": 0.96},
            {"days_ago": 3, "machine": m2, "result": "Failure", "fail_type": "Heat Dissipation Failure", "prob": 0.89},
            {"days_ago": 3, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.99},
            # Hari ini - 2
            {"days_ago": 2, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.99},
            {"days_ago": 2, "machine": m3, "result": "Normal", "fail_type": "No Failure", "prob": 0.95},
            # Hari ini - 1
            {"days_ago": 1, "machine": m2, "result": "Failure", "fail_type": "Tool Wear Failure", "prob": 0.94},
            {"days_ago": 1, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.98},
            # Hari ini
            {"days_ago": 0, "machine": m1, "result": "Normal", "fail_type": "No Failure", "prob": 0.99},
            {"days_ago": 0, "machine": m2, "result": "Normal", "fail_type": "No Failure", "prob": 0.97},
            {"days_ago": 0, "machine": m3, "result": "Failure", "fail_type": "Overstrain Failure", "prob": 0.91},
        ]

        # Rekomendasi berdasarkan jenis kerusakan
        recommendations = {
            "No Failure": "Mesin berada dalam kondisi aman. Lanjutkan pemantauan rutin terjadwal.",
            "Power Failure": "Terdeteksi kegagalan daya. Periksa koneksi catu daya utama dan kestabilan tegangan input mesin segera.",
            "Heat Dissipation Failure": "Suhu proses mesin melebihi batas pelepasan panas. Bersihkan sistem pendingin/radiator mesin dan periksa laju pelumas pendingin.",
            "Tool Wear Failure": "Masa pakai pahat (tool wear) kritis. Jadwalkan penggantian mata pisau bubut/milling untuk menghindari cacat benda kerja.",
            "Overstrain Failure": "Beban torsi/kecepatan berlebih. Kurangi kecepatan umpan potong (feed rate) atau turunkan torsi beban operasi mesin."
        }

        for item in log_data:
            dt = now - datetime.timedelta(days=item["days_ago"])
            log = models.PredictionLog(
                user_id=teknisi_user.id if item["days_ago"] % 2 == 0 else admin_user.id,
                machine_id=item["machine"].id,
                type=item["machine"].type,
                air_temperature=298.5 + item["days_ago"],
                process_temperature=308.8 + item["days_ago"],
                rotational_speed=1450 + (item["days_ago"] * 10),
                torque=40.5 - item["days_ago"],
                tool_wear=10 + (item["days_ago"] * 15),
                prediction_result=item["result"],
                failure_type=item["fail_type"],
                probability=item["prob"],
                recommendation=recommendations.get(item["fail_type"], "Lakukan kalibrasi sensor mesin secara berkala."),
                created_at=dt
            )
            logs.append(log)

        db.add_all(logs)
        db.commit()

        print("=== Seeding Berhasil Diselesaikan! ===")
        print("Akun Uji Coba:")
        print("  - Role Admin   : Username: admin    | Password: password123")
        print("  - Role Teknisi : Username: teknisi  | Password: password123")
        print(f"Data ditambahkan: {db.query(models.Machine).count()} Mesin, {db.query(models.PredictionLog).count()} Log Uji.")
    except Exception as e:
        db.rollback()
        print(f"Gagal melakukan seeding: {e}")
    finally:
        db.close()

if __name__ == "__main__":
    seed()
