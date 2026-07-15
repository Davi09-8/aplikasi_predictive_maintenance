from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime

class Token(BaseModel):
    access_token: str
    token_type: str
    role: str
    username: str
    nama_lengkap: str

class TokenData(BaseModel):
    username: Optional[str] = None
    role: Optional[str] = None

class UserBase(BaseModel):
    username: str
    email: str
    nama_lengkap: str
    role: str = 'teknisi'

class UserCreate(UserBase):
    password: str
    otp_code: Optional[str] = None

class UserUpdate(BaseModel):
    nama_lengkap: Optional[str] = None
    password: Optional[str] = None
    role: Optional[str] = None

class ProfileUpdate(BaseModel):
    nama_lengkap: Optional[str] = None
    password: Optional[str] = None

class UserResponse(UserBase):
    id: int
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class ForgotPasswordRequest(BaseModel):
    email: str

class ResetPasswordRequest(BaseModel):
    email: str
    otp_code: str
    new_password: str

class MachineBase(BaseModel):
    product_id: str
    type: str
    nama_mesin: str
    lokasi_lini: str

class MachineCreate(MachineBase):
    pass

class MachineUpdate(BaseModel):
    product_id: Optional[str] = None
    type: Optional[str] = None
    nama_mesin: Optional[str] = None
    lokasi_lini: Optional[str] = None

class MachineResponse(MachineBase):
    id: int
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True

class PredictionInputManual(BaseModel):
    machine_id: int
    type: str = Field(..., description="Machine Type (L, M, H)")
    air_temperature: float = Field(..., description="Air temperature in Kelvin")
    process_temperature: float = Field(..., description="Process temperature in Kelvin")
    rotational_speed: int = Field(..., description="Rotational speed in rpm")
    torque: float = Field(..., description="Torque in Nm")
    tool_wear: int = Field(..., description="Tool wear in minutes")

class PredictionResponse(BaseModel):
    prediction_result: str
    failure_type: str
    probability: float
    recommendation: str
    created_at: datetime

class PredictionLogResponse(PredictionResponse):
    id: int
    user_id: int
    user_name: Optional[str] = None
    machine_id: int
    machine_name: Optional[str] = None
    type: str
    air_temperature: float
    process_temperature: float
    rotational_speed: int
    torque: float
    tool_wear: int

    class Config:
        from_attributes = True

class DashboardSummary(BaseModel):
    total_users: int
    total_machines: int
    total_predictions: int
    total_failures: int
    total_normal: int

class FailureTypeDistribution(BaseModel):
    failure_type: str
    count: int

class DailyPredictionCount(BaseModel):
    date: str
    count: int
    failures: int

class DashboardChartData(BaseModel):
    failure_type_distribution: List[FailureTypeDistribution]
    daily_predictions: List[DailyPredictionCount]

class ModelMetricResponse(BaseModel):
    id: int
    model_name: str
    accuracy: float
    precision_score: float
    recall_score: float
    f1_score: float
    created_at: datetime

    class Config:
        from_attributes = True
