from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import List
from datetime import datetime, timedelta
from app.database import get_db
from app import models, schemas, auth

router = APIRouter(prefix='/dashboard', tags=['Dashboard'])

@router.get('/summary', response_model=schemas.DashboardSummary)
def get_dashboard_summary(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    total_users = db.query(models.User).count()
    total_machines = db.query(models.Machine).count()
    
    pred_query = db.query(models.PredictionLog)
    if current_user.role != 'admin':
        pred_query = pred_query.filter(models.PredictionLog.user_id == current_user.id)
        
    total_predictions = pred_query.count()
    total_failures = pred_query.filter(models.PredictionLog.prediction_result == 'Failure').count()
    total_normal = pred_query.filter(models.PredictionLog.prediction_result == 'Normal').count()
    
    return {
        'total_users': total_users,
        'total_machines': total_machines,
        'total_predictions': total_predictions,
        'total_failures': total_failures,
        'total_normal': total_normal
    }

@router.get('/chart', response_model=schemas.DashboardChartData)
def get_dashboard_chart(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    dist_query = db.query(
        models.PredictionLog.failure_type,
        func.count(models.PredictionLog.id).label('count')
    )
    if current_user.role != 'admin':
        dist_query = dist_query.filter(models.PredictionLog.user_id == current_user.id)
        
    distributions = dist_query.group_by(models.PredictionLog.failure_type).all()
    
    failure_type_distribution = [
        {'failure_type': item.failure_type, 'count': item.count}
        for item in distributions
    ]
    
    daily_predictions = []
    today = datetime.utcnow().date()
    
    for i in range(6, -1, -1):
        target_date = today - timedelta(days=i)
        start_time = datetime.combine(target_date, datetime.min.time())
        end_time = datetime.combine(target_date, datetime.max.time())
        
        day_query = db.query(models.PredictionLog).filter(
            models.PredictionLog.created_at >= start_time,
            models.PredictionLog.created_at <= end_time
        )
        if current_user.role != 'admin':
            day_query = day_query.filter(models.PredictionLog.user_id == current_user.id)
            
        count = day_query.count()
        failures = day_query.filter(models.PredictionLog.prediction_result == 'Failure').count()
        
        daily_predictions.append({
            'date': target_date.strftime('%d/%m'),
            'count': count,
            'failures': failures
        })
        
    return {
        'failure_type_distribution': failure_type_distribution,
        'daily_predictions': daily_predictions
    }

@router.get('/model-metrics', response_model=List[schemas.ModelMetricResponse])
def get_model_metrics(
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    return db.query(models.ModelMetric).order_by(models.ModelMetric.created_at.desc()).all()
