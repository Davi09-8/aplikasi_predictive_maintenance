import io
import pandas as pd
from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app import models, schemas, auth
from app.ml.predict import predict_maintenance

router = APIRouter(tags=['Predictions'])

@router.post('/predict/manual', response_model=schemas.PredictionLogResponse)
def predict_manual(
    input_data: schemas.PredictionInputManual,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    machine = db.query(models.Machine).filter(models.Machine.id == input_data.machine_id).first()
    if not machine:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Mesin tidak ditemukan'
        )
        
    try:
        pred = predict_maintenance(
            machine_type=input_data.type,
            air_temp=input_data.air_temperature,
            process_temp=input_data.process_temperature,
            rotational_speed=input_data.rotational_speed,
            torque=input_data.torque,
            tool_wear=input_data.tool_wear
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f'Error prediksi ML: {str(e)}'
        )
        
    log = models.PredictionLog(
        user_id=current_user.id,
        machine_id=machine.id,
        type=input_data.type,
        air_temperature=input_data.air_temperature,
        process_temperature=input_data.process_temperature,
        rotational_speed=input_data.rotational_speed,
        torque=input_data.torque,
        tool_wear=input_data.tool_wear,
        prediction_result=pred['prediction_result'],
        failure_type=pred['failure_type'],
        probability=pred['probability'],
        recommendation=pred['recommendation']
    )
    db.add(log)
    db.commit()
    db.refresh(log)
    
    return {
        'id': log.id,
        'user_id': log.user_id,
        'user_name': current_user.nama_lengkap,
        'machine_id': log.machine_id,
        'machine_name': machine.nama_mesin,
        'type': log.type,
        'air_temperature': log.air_temperature,
        'process_temperature': log.process_temperature,
        'rotational_speed': log.rotational_speed,
        'torque': log.torque,
        'tool_wear': log.tool_wear,
        'prediction_result': log.prediction_result,
        'failure_type': log.failure_type,
        'probability': log.probability,
        'recommendation': log.recommendation,
        'created_at': log.created_at
    }

@router.post('/predict/upload-csv', response_model=List[schemas.PredictionLogResponse])
def predict_upload_csv(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    if not file.filename.endswith('.csv'):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='File harus berformat CSV'
        )
        
    try:
        contents = file.file.read()
        df = pd.read_csv(io.BytesIO(contents))
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f'Gagal membaca file CSV: {e}'
        )
        
    df.columns = [col.strip() for col in df.columns]
    
    required_cols = ['Type', 'Air temperature [K]', 'Process temperature [K]', 'Rotational speed [rpm]', 'Torque [Nm]', 'Tool wear [min]']
    missing = [col for col in required_cols if col not in df.columns]
    if missing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Kolom CSV tidak lengkap. Kolom berikut tidak ditemukan: {', '.join(missing)}"
        )
        
    results = []
    max_rows = min(len(df), 100)
    
    for idx, row in df.head(max_rows).iterrows():
        try:
            product_id = str(row.get('Product ID', f"GEN-{idx}"))
            m_type = str(row['Type'])
            
            machine = db.query(models.Machine).filter(models.Machine.product_id == product_id).first()
            if not machine:
                machine = models.Machine(
                    product_id=product_id,
                    type=m_type if m_type in ['L', 'M', 'H'] else 'L',
                    nama_mesin=f"Mesin {product_id}",
                    lokasi_lini='Lini CSV'
                )
                db.add(machine)
                db.commit()
                db.refresh(machine)
                
            pred = predict_maintenance(
                machine_type=machine.type,
                air_temp=float(row['Air temperature [K]']),
                process_temp=float(row['Process temperature [K]']),
                rotational_speed=int(row['Rotational speed [rpm]']),
                torque=float(row['Torque [Nm]']),
                tool_wear=int(row['Tool wear [min]'])
            )
            
            log = models.PredictionLog(
                user_id=current_user.id,
                machine_id=machine.id,
                type=machine.type,
                air_temperature=float(row['Air temperature [K]']),
                process_temperature=float(row['Process temperature [K]']),
                rotational_speed=int(row['Rotational speed [rpm]']),
                torque=float(row['Torque [Nm]']),
                tool_wear=int(row['Tool wear [min]']),
                prediction_result=pred['prediction_result'],
                failure_type=pred['failure_type'],
                probability=pred['probability'],
                recommendation=pred['recommendation']
            )
            db.add(log)
            db.commit()
            db.refresh(log)
            
            results.append({
                'id': log.id,
                'user_id': log.user_id,
                'user_name': current_user.nama_lengkap,
                'machine_id': log.machine_id,
                'machine_name': machine.nama_mesin,
                'type': log.type,
                'air_temperature': log.air_temperature,
                'process_temperature': log.process_temperature,
                'rotational_speed': log.rotational_speed,
                'torque': log.torque,
                'tool_wear': log.tool_wear,
                'prediction_result': log.prediction_result,
                'failure_type': log.failure_type,
                'probability': log.probability,
                'recommendation': log.recommendation,
                'created_at': log.created_at
            })
        except Exception:
            continue
            
    return results

@router.get('/predictions/history', response_model=List[schemas.PredictionLogResponse])
def get_prediction_history(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    if current_user.role == 'admin':
        logs = db.query(models.PredictionLog).order_by(models.PredictionLog.created_at.desc()).all()
    else:
        logs = db.query(models.PredictionLog).filter(models.PredictionLog.user_id == current_user.id).order_by(models.PredictionLog.created_at.desc()).all()
        
    response_list = []
    for log in logs:
        user_name = log.user.nama_lengkap if log.user else 'Unknown'
        machine_name = log.machine.nama_mesin if log.machine else 'Unknown'
        
        response_list.append({
            'id': log.id,
            'user_id': log.user_id,
            'user_name': user_name,
            'machine_id': log.machine_id,
            'machine_name': machine_name,
            'type': log.type,
            'air_temperature': log.air_temperature,
            'process_temperature': log.process_temperature,
            'rotational_speed': log.rotational_speed,
            'torque': log.torque,
            'tool_wear': log.tool_wear,
            'prediction_result': log.prediction_result,
            'failure_type': log.failure_type,
            'probability': log.probability,
            'recommendation': log.recommendation,
            'created_at': log.created_at
        })
        
    return response_list

@router.get('/predictions/{id}', response_model=schemas.PredictionLogResponse)
def get_prediction_detail(
    id: int,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    log = db.query(models.PredictionLog).filter(models.PredictionLog.id == id).first()
    if not log:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Log prediksi tidak ditemukan'
        )
        
    if current_user.role != 'admin' and log.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail='Akses ditolak untuk melihat log ini'
        )
        
    user_name = log.user.nama_lengkap if log.user else 'Unknown'
    machine_name = log.machine.nama_mesin if log.machine else 'Unknown'
    
    return {
        'id': log.id,
        'user_id': log.user_id,
        'user_name': user_name,
        'machine_id': log.machine_id,
        'machine_name': machine_name,
        'type': log.type,
        'air_temperature': log.air_temperature,
        'process_temperature': log.process_temperature,
        'rotational_speed': log.rotational_speed,
        'torque': log.torque,
        'tool_wear': log.tool_wear,
        'prediction_result': log.prediction_result,
        'failure_type': log.failure_type,
        'probability': log.probability,
        'recommendation': log.recommendation,
        'created_at': log.created_at
    }
