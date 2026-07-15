from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from sqlalchemy.orm import Session
from app.database import get_db
from app import models, schemas, auth

router = APIRouter(prefix='/auth', tags=['Authentication'])

class UserLogin(BaseModel):
    username: str
    password: str

@router.post('/register', response_model=schemas.UserResponse)
def register(user_in: schemas.UserCreate, db: Session = Depends(get_db)):
    # 1. Validasi Username
    db_user = db.query(models.User).filter(models.User.username == user_in.username).first()
    if db_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Username sudah terdaftar'
        )
        
    # 2. Validasi Email Terdaftar
    db_email = db.query(models.User).filter(models.User.email == user_in.email).first()
    if db_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Email sudah terdaftar'
        )
        
    total_users = db.query(models.User).count()
    if total_users == 0:
        assigned_role = 'admin'
    else:
        assigned_role = user_in.role
        
    hashed_pwd = auth.get_password_hash(user_in.password)
    new_user = models.User(
        username=user_in.username,
        email=user_in.email,
        password=hashed_pwd,
        nama_lengkap=user_in.nama_lengkap,
        role=assigned_role
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@router.post('/login', response_model=schemas.Token)
def login(login_data: UserLogin, db: Session = Depends(get_db)):
    user = db.query(models.User).filter(models.User.username == login_data.username).first()
    if not user or not auth.verify_password(login_data.password, user.password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail='Username atau password salah'
        )
        
    access_token = auth.create_access_token(
        data={'sub': user.username, 'role': user.role}
    )
    return {
        'access_token': access_token,
        'token_type': 'bearer',
        'role': user.role,
        'username': user.username,
        'nama_lengkap': user.nama_lengkap
    }

@router.put('/profile', response_model=schemas.UserResponse)
def update_profile(
    profile_in: schemas.ProfileUpdate,
    db: Session = Depends(get_db),
    current_user: models.User = Depends(auth.get_current_user)
):
    if profile_in.nama_lengkap is not None:
        current_user.nama_lengkap = profile_in.nama_lengkap.strip()
    if profile_in.password is not None and profile_in.password.strip() != '':
        current_user.password = auth.get_password_hash(profile_in.password)
        
    db.commit()
    db.refresh(current_user)
    return current_user

@router.get('/profile', response_model=schemas.UserResponse)
def get_profile(current_user: models.User = Depends(auth.get_current_user)):
    return current_user

