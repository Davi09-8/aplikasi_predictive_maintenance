import os
import joblib
import pandas as pd
from app.utils.recommendation import get_recommendation

ML_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_TARGET_PATH = os.path.join(ML_DIR, 'model_target.pkl')
MODEL_FAILURE_PATH = os.path.join(ML_DIR, 'model_failure_type.pkl')
ENCODER_TYPE_PATH = os.path.join(ML_DIR, 'encoder_type.pkl')
LABEL_ENCODER_FAILURE_PATH = os.path.join(ML_DIR, 'label_encoder_failure.pkl')

_models = {}

def load_ml_models():
    global _models
    if _models:
        return _models
        
    if not (os.path.exists(MODEL_TARGET_PATH) and 
            os.path.exists(MODEL_FAILURE_PATH) and 
            os.path.exists(ENCODER_TYPE_PATH) and 
            os.path.exists(LABEL_ENCODER_FAILURE_PATH)):
        raise FileNotFoundError(
            'Model machine learning belum lengkap. Silakan jalankan training model terlebih dahulu dengan menjalankan perintah: python app/ml/train_model.py'
        )
        
    try:
        _models['model_target'] = joblib.load(MODEL_TARGET_PATH)
        _models['model_failure'] = joblib.load(MODEL_FAILURE_PATH)
        _models['encoder_type'] = joblib.load(ENCODER_TYPE_PATH)
        _models['label_encoder_failure'] = joblib.load(LABEL_ENCODER_FAILURE_PATH)
        return _models
    except Exception as e:
        raise RuntimeError(f'Gagal memuat file pkl model: {e}')

def predict_maintenance(
    machine_type: str,
    air_temp: float,
    process_temp: float,
    rotational_speed: int,
    torque: float,
    tool_wear: int
) -> dict:
    models_dict = load_ml_models()
    model_target = models_dict['model_target']
    model_failure = models_dict['model_failure']
    encoder_type = models_dict['encoder_type']
    label_encoder_failure = models_dict['label_encoder_failure']
    
    try:
        encoded_type = encoder_type.transform([machine_type])[0]
    except Exception:
        mapping = {'L': 0, 'M': 1, 'H': 2}
        encoded_type = mapping.get(machine_type, 0)
        
    input_data = pd.DataFrame([{
        'Type': encoded_type,
        'Air temperature [K]': air_temp,
        'Process temperature [K]': process_temp,
        'Rotational speed [rpm]': rotational_speed,
        'Torque [Nm]': torque,
        'Tool wear [min]': tool_wear
    }])
    
    target_pred = model_target.predict(input_data)[0]
    target_probs = model_target.predict_proba(input_data)[0]
    
    if target_pred == 0:
        prediction_result = 'Normal'
        failure_type = 'No Failure'
        probability = float(target_probs[0])
    else:
        prediction_result = 'Failure'
        failure_pred_encoded = model_failure.predict(input_data)[0]
        failure_type = label_encoder_failure.inverse_transform([failure_pred_encoded])[0]
        
        if failure_type == 'No Failure':
            failure_type = 'Random Failures'
            
        probability = float(target_probs[1])
        
    recommendation = get_recommendation(failure_type)
    
    return {
        'prediction_result': prediction_result,
        'failure_type': failure_type,
        'probability': probability,
        'recommendation': recommendation
    }
