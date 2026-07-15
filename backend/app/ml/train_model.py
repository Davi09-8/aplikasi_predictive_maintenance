import os
import sys
import urllib.request
import pandas as pd
import numpy as np
import joblib

from sklearn.model_selection import train_test_split
from sklearn.ensemble import ExtraTreesClassifier
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, confusion_matrix, classification_report

# Ensure backend root is in path to import database/models
sys.path.append(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
try:
    from app.database import SessionLocal
    from app.models import ModelMetric
    HAS_DB = True
except ImportError as err:
    print(f"Import error details: {err}")
    HAS_DB = False

# Paths for saving models and files
ML_DIR = os.path.dirname(os.path.abspath(__file__))
DATASET_DIR = os.path.join(os.path.dirname(os.path.dirname(ML_DIR)), "dataset")
DATASET_PATH = os.path.join(DATASET_DIR, "predictive_maintenance.csv")

MODEL_TARGET_PATH = os.path.join(ML_DIR, "model_target.pkl")
MODEL_FAILURE_PATH = os.path.join(ML_DIR, "model_failure_type.pkl")
ENCODER_TYPE_PATH = os.path.join(ML_DIR, "encoder_type.pkl")
LABEL_ENCODER_FAILURE_PATH = os.path.join(ML_DIR, "label_encoder_failure.pkl")

def download_dataset_if_missing():
    """Mengunduh dataset jika belum ada di direktori lokal."""
    if os.path.exists(DATASET_PATH):
        print(f"Dataset ditemukan di: {DATASET_PATH}")
        return True
    
    os.makedirs(DATASET_DIR, exist_ok=True)
    url = "https://raw.githubusercontent.com/ayush-agarwal-0502/Machine-Predictive-Maintainence-Anomaly-Detection/main/predictive_maintenance.csv"
    print("Dataset tidak ditemukan. Mengunduh dataset...")
    try:
        urllib.request.urlretrieve(url, DATASET_PATH)
        print("Unduhan dataset berhasil!")
        return True
    except Exception as e:
        print(f"Gagal mengunduh dataset: {e}")
        return False

def save_metrics_to_db(model_name: str, acc: float, prec: float, rec: float, f1: float):
    if not HAS_DB:
        print("Warning: Database components not found. Skipping saving metrics to database.")
        return
    try:
        db = SessionLocal()
        # Remove previous metrics for the same model name to keep it clean
        db.query(ModelMetric).filter(ModelMetric.model_name == model_name).delete()
        
        metric = ModelMetric(
            model_name=model_name,
            accuracy=float(acc),
            precision_score=float(prec),
            recall_score=float(rec),
            f1_score=float(f1)
        )
        db.add(metric)
        db.commit()
        db.close()
        print(f"Metrik untuk '{model_name}' berhasil disimpan ke database.")
    except Exception as e:
        print(f"Warning: Gagal menyimpan metrik ke database: {e}")

def run_ml_pipeline():
    if not download_dataset_if_missing():
        print("Dataset gagal dimuat. Proses training dihentikan.")
        return
    
    # 1. Load Dataset
    print("\n[1] Membaca Dataset...")
    df = pd.read_csv(DATASET_PATH)
    
    # Standardize nama kolom (menghilangkan spasi berlebih)
    df.columns = [col.strip() for col in df.columns]
    
    # 2. Tampilkan Info Dataset
    print("\n[2] Menampilkan Informasi Dataset:")
    print("-" * 50)
    print("5 Data Pertama:")
    print(df.head())
    print("\nJumlah Data & Kolom:", df.shape)
    print("-" * 50)
    
    # 3 & 7. Memilih Fitur & Mengabaikan UDI dan Product ID
    feature_cols = [
        'Type', 
        'Air temperature [K]', 
        'Process temperature [K]', 
        'Rotational speed [rpm]', 
        'Torque [Nm]', 
        'Tool wear [min]'
    ]
    
    X = df[feature_cols].copy()
    y_target = df['Target']
    y_failure = df['Failure Type']
    
    # 4. Encode Fitur Type (L, M, H) menggunakan LabelEncoder
    print("\n[4] Encoding Fitur 'Type'...")
    encoder_type = LabelEncoder()
    X['Type'] = encoder_type.fit_transform(X['Type'])
    # Simpan encoder Type
    joblib.dump(encoder_type, ENCODER_TYPE_PATH)
    print("encoder_type.pkl berhasil disimpan.")
    
    # 8. Split Data Train & Test untuk Target Utama
    X_train_t, X_test_t, y_train_t, y_test_t = train_test_split(
        X, y_target, test_size=0.2, random_state=42, stratify=y_target
    )
    
    # 9. Menggunakan SMOTE untuk mengatasi Imbalance Data pada Target
    print("\n[9] Menerapkan SMOTE pada data training Target...")
    try:
        from imblearn.over_sampling import SMOTE
        smote = SMOTE(random_state=42)
        X_train_res, y_train_res = smote.fit_resample(X_train_t, y_train_t)
        print(f"Sebelum SMOTE: {y_train_t.value_counts().to_dict()}")
        print(f"Setelah SMOTE: {pd.Series(y_train_res).value_counts().to_dict()}")
    except ImportError:
        print("Warning: library 'imbalanced-learn' tidak terinstal. Training dilanjutkan tanpa SMOTE.")
        X_train_res, y_train_res = X_train_t, y_train_t
        
    # 10. Training Model ExtraTreesClassifier Pertama (Prediksi Target Biner)
    print("\n[10] Training Model Target Utama (Normal vs Failure)...")
    model_target = ExtraTreesClassifier(n_estimators=100, random_state=42, n_jobs=-1)
    model_target.fit(X_train_res, y_train_res)
    
    # Evaluasi Model Target
    y_pred_t = model_target.predict(X_test_t)
    acc_t = accuracy_score(y_test_t, y_pred_t)
    prec_t = precision_score(y_test_t, y_pred_t, zero_division=0)
    rec_t = recall_score(y_test_t, y_pred_t, zero_division=0)
    f1_t = f1_score(y_test_t, y_pred_t, zero_division=0)
    
    print("\n--- Evaluasi Model Target Utama ---")
    print(f"Accuracy Score  : {acc_t:.4f}")
    print(f"Precision Score : {prec_t:.4f}")
    print(f"Recall Score    : {rec_t:.4f}")
    print(f"F1 Score        : {f1_t:.4f}")
    
    # Simpan Model Target
    joblib.dump(model_target, MODEL_TARGET_PATH)
    print("model_target.pkl berhasil disimpan.")
    save_metrics_to_db("ExtraTreesClassifier (Binary Target)", acc_t, prec_t, rec_t, f1_t)
    
    # 11. Training Model ExtraTreesClassifier Kedua (Prediksi Failure Type)
    print("\n[11] Training Model Failure Type (Multiclass)...")
    df_failure = df[df['Failure Type'] != 'No Failure'].copy()
    
    X_fail = df_failure[feature_cols].copy()
    X_fail['Type'] = encoder_type.transform(X_fail['Type'])
    y_fail = df_failure['Failure Type']
    
    # Encode label Failure Type
    label_encoder_failure = LabelEncoder()
    y_fail_encoded = label_encoder_failure.fit_transform(y_fail)
    joblib.dump(label_encoder_failure, LABEL_ENCODER_FAILURE_PATH)
    print("label_encoder_failure.pkl berhasil disimpan.")
    
    # Split Data Failure
    X_train_f, X_test_f, y_train_f, y_test_f = train_test_split(
        X_fail, y_fail_encoded, test_size=0.2, random_state=42, stratify=y_fail_encoded
    )
    
    # Latih model multiclass
    model_failure_type = ExtraTreesClassifier(n_estimators=100, random_state=42, n_jobs=-1)
    model_failure_type.fit(X_train_f, y_train_f)
    
    # Evaluasi Model Failure Type
    y_pred_f = model_failure_type.predict(X_test_f)
    acc_f = accuracy_score(y_test_f, y_pred_f)
    prec_f = precision_score(y_test_f, y_pred_f, average='weighted', zero_division=0)
    rec_f = recall_score(y_test_f, y_pred_f, average='weighted', zero_division=0)
    f1_f = f1_score(y_test_f, y_pred_f, average='weighted', zero_division=0)
    
    print("\n--- Evaluasi Model Failure Type (Multiclass) ---")
    print(f"Accuracy Score  : {acc_f:.4f}")
    print(f"Precision Score : {prec_f:.4f}")
    print(f"Recall Score    : {rec_f:.4f}")
    print(f"F1 Score        : {f1_f:.4f}")
    
    # Simpan Model Failure Type
    joblib.dump(model_failure_type, MODEL_FAILURE_PATH)
    print("model_failure_type.pkl berhasil disimpan.")
    save_metrics_to_db("ExtraTreesClassifier (Multiclass Failure Type)", acc_f, prec_f, rec_f, f1_f)
    
    print("\n=== Proses Pelatihan Model Sukses Selesai ===")

if __name__ == "__main__":
    run_ml_pipeline()
