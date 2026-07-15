from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app import models, schemas, auth

router = APIRouter(prefix='/users', tags=['Users'])

@router.get('', response_model=List[schemas.UserResponse])
def get_users(db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    return db.query(models.User).all()

@router.get('/{id}', response_model=schemas.UserResponse)
def get_user_by_id(id: int, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    user = db.query(models.User).filter(models.User.id == id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='User tidak ditemukan'
        )
    return user

@router.post('', response_model=schemas.UserResponse, status_code=status.HTTP_201_CREATED)
def create_user(user_in: schemas.UserCreate, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    db_user = db.query(models.User).filter(models.User.username == user_in.username).first()
    if db_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Username sudah terdaftar'
        )
        
    hashed_pwd = auth.get_password_hash(user_in.password)
    new_user = models.User(
        username=user_in.username,
        email=user_in.email if user_in.email else f"{user_in.username}@example.com",
        password=hashed_pwd,
        nama_lengkap=user_in.nama_lengkap,
        role=user_in.role
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@router.put('/{id}', response_model=schemas.UserResponse)
def update_user(id: int, user_in: schemas.UserUpdate, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    user = db.query(models.User).filter(models.User.id == id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='User tidak ditemukan'
        )
        
    if user_in.nama_lengkap is not None:
        user.nama_lengkap = user_in.nama_lengkap
    if user_in.role is not None:
        user.role = user_in.role
    if user_in.password is not None and user_in.password.strip() != '':
        user.password = auth.get_password_hash(user_in.password)
        
    db.commit()
    db.refresh(user)
    return user

@router.delete('/{id}')
def delete_user(id: int, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    user = db.query(models.User).filter(models.User.id == id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='User tidak ditemukan'
        )
        
    if user.id == current_admin.id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail='Tidak dapat menghapus akun Anda sendiri'
        )
        
    db.delete(user)
    db.commit()
    return {'detail': 'User berhasil dihapus'}
