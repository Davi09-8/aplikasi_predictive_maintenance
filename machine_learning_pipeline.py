import os
import urllib.request
import pandas as pd
import numpy as np
import joblib

from sklearn.model_selection import train_test_split
from sklearn.ensemble import ExtraTreesClassifier
from sklearn.preprocessing import LabelEncoder
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, confusion_matrix, classification_report

# Paths for saving models and files
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATASET_DIR = os.path.join(BASE_DIR, "backend", "dataset")
DATASET_PATH = os.path.join(DATASET_DIR, "predictive_maintenance.csv")

MODEL_TARGET_PATH = os.path.join(BASE_DIR, "backend", "app", "ml", "model_target.pkl")
MODEL_FAILURE_PATH = os.path.join(BASE_DIR, "backend", "app", "ml", "model_failure_type.pkl")
ENCODER_TYPE_PATH = os.path.join(BASE_DIR, "backend", "app", "ml", "encoder_type.pkl")
LABEL_ENCODER_FAILURE_PATH = os.path.join(BASE_DIR, "backend", "app", "ml", "label_encoder_failure.pkl")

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

def get_recommendation(failure_type: str) -> str:
    """Mengembalikan rekomendasi perbaikan sesuai jenis kerusakan."""
    recommendations = {
        "No Failure": "Mesin dalam kondisi normal. Tetap lakukan monitoring berkala.",
        "Power Failure": "Indikasi Power Failure. Periksa daya, motor, dan beban kerja mesin.",
        "Tool Wear Failure": "Indikasi Tool Wear Failure. Periksa tingkat keausan alat dan jadwalkan penggantian komponen.",
        "Overstrain Failure": "Indikasi Overstrain Failure. Kurangi beban kerja mesin dan periksa torsi.",
        "Heat Dissipation Failure": "Indikasi Heat Dissipation Failure. Periksa sistem pendinginan dan suhu proses.",
        "Random Failures": "Indikasi Random Failure. Lakukan inspeksi menyeluruh pada mesin."
    }
    return recommendations.get(failure_type, "Kondisi tidak diketahui. Lakukan inspeksi menyeluruh.")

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
    print("\nInformasi Tipe Data Kolom:")
    print(df.info())
    print("\nDistribusi Target (0 = Normal, 1 = Failure):")
    print(df['Target'].value_counts())
    print("\nDistribusi Failure Type:")
    print(df['Failure Type'].value_counts())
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
    print("\nConfusion Matrix:")
    print(confusion_matrix(y_test_t, y_pred_t))
    print("\nClassification Report:")
    print(classification_report(y_test_t, y_pred_t))
    
    # Simpan Model Target
    joblib.dump(model_target, MODEL_TARGET_PATH)
    print("model_target.pkl berhasil disimpan.")
    
    # 11. Training Model ExtraTreesClassifier Kedua (Prediksi Failure Type)
    # Melatih model hanya pada subset baris yang terdeteksi sebagai Failure (Failure Type != 'No Failure')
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
    print("\nClassification Report:")
    target_names = [str(cls) for cls in label_encoder_failure.classes_]
    print(classification_report(y_test_f, y_pred_f, target_names=target_names, zero_division=0))
    
    # Simpan Model Failure Type
    joblib.dump(model_failure_type, MODEL_FAILURE_PATH)
    print("model_failure_type.pkl berhasil disimpan.")
    print("\n=== Proses Pelatihan Model Sukses Selesai ===")

# 14 & 15. Fungsi Prediksi predict_machine_failure
def predict_machine_failure(
    machine_type: str,
    air_temperature: float,
    process_temperature: float,
    rotational_speed: int,
    torque: float,
    tool_wear: int
):
    """
    Fungsi prediksi kondisi kegagalan mesin berbasis sensor.
    Mengembalikan dictionary berisi prediction_result, failure_type, probability, dan recommendation.
    """
    # Load model & encoder
    try:
        model_target = joblib.load(MODEL_TARGET_PATH)
        model_failure_type = joblib.load(MODEL_FAILURE_PATH)
        encoder_type = joblib.load(ENCODER_TYPE_PATH)
        label_encoder_failure = joblib.load(LABEL_ENCODER_FAILURE_PATH)
    except FileNotFoundError as e:
        return {
            "error": f"Gagal memuat model. Jalankan training terlebih dahulu. Detail: {e}"
        }
        
    # Preprocessing: Encoding Type L/M/H
    try:
        encoded_type = encoder_type.transform([machine_type])[0]
    except Exception:
        # Fallback jika input tipe tidak sesuai L/M/H
        mapping = {'L': 0, 'M': 1, 'H': 2}
        encoded_type = mapping.get(machine_type, 0)
        
    # Buat DataFrame Input
    input_df = pd.DataFrame([{
        'Type': encoded_type,
        'Air temperature [K]': air_temperature,
        'Process temperature [K]': process_temperature,
        'Rotational speed [rpm]': rotational_speed,
        'Torque [Nm]': torque,
        'Tool wear [min]': tool_wear
    }])
    
    # Prediksi Target Utama
    pred_target = model_target.predict(input_df)[0]
    probs_target = model_target.predict_proba(input_df)[0]
    
    if pred_target == 0:
        prediction_result = "Normal"
        failure_type = "No Failure"
        probability = float(probs_target[0]) # Probabilitas normal
    else:
        prediction_result = "Failure"
        # Prediksi jenis kegagalan dengan model kedua
        pred_fail_encoded = model_failure_type.predict(input_df)[0]
        failure_type = label_encoder_failure.inverse_transform([pred_fail_encoded])[0]
        
        # Pengaman jika model biner memprediksi failure tetapi model multi-class mengembalikan No Failure
        if failure_type == "No Failure":
            failure_type = "Random Failures"
            
        probability = float(probs_target[1]) # Probabilitas kegagalan
        
    recommendation = get_recommendation(failure_type)
    
    return {
        "prediction_result": prediction_result,
        "failure_type": failure_type,
        "probability": probability,
        "recommendation": recommendation
    }

if __name__ == "__main__":
    # Jalankan training pipeline lengkap
    run_ml_pipeline()
    
    # Demonstrasi Penggunaan Fungsi predict_machine_failure()
    print("\n--- Uji Coba Fungsi predict_machine_failure() ---")
    
    # Uji Coba 1: Data Normal
    sample_normal = predict_machine_failure(
        machine_type="M",
        air_temperature=298.1,
        process_temperature=308.2,
        rotational_speed=1500,
        torque=40.0,
        tool_wear=30
    )
    print("\nSampel 1 (Kondisi Normal):")
    for k, v in sample_normal.items():
        print(f"- {k}: {v}")
        
    # Uji Coba 2: Data Indikasi Kerusakan (Torsi tinggi & putaran rendah/tinggi dengan tool wear tinggi)
    sample_failure = predict_machine_failure(
        machine_type="L",
        air_temperature=298.9,
        process_temperature=309.1,
        rotational_speed=2800,
        torque=15.0,
        tool_wear=220
    )
    print("\nSampel 2 (Kondisi Terdeteksi Failure):")
    for k, v in sample_failure.items():
        print(f"- {k}: {v}")
