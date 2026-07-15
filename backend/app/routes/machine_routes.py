from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from app.database import get_db
from app import models, schemas, auth

router = APIRouter(prefix='/machines', tags=['Machines'])

@router.get('', response_model=List[schemas.MachineResponse])
def get_machines(db: Session = Depends(get_db), current_user: models.User = Depends(auth.get_current_user)):
    return db.query(models.Machine).all()

@router.get('/{id}', response_model=schemas.MachineResponse)
def get_machine(id: int, db: Session = Depends(get_db), current_user: models.User = Depends(auth.get_current_user)):
    machine = db.query(models.Machine).filter(models.Machine.id == id).first()
    if not machine:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Mesin tidak ditemukan'
        )
    return machine

@router.post('', response_model=schemas.MachineResponse, status_code=status.HTTP_201_CREATED)
def create_machine(machine_in: schemas.MachineCreate, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    new_machine = models.Machine(
        product_id=machine_in.product_id,
        type=machine_in.type,
        nama_mesin=machine_in.nama_mesin,
        lokasi_lini=machine_in.lokasi_lini
    )
    db.add(new_machine)
    db.commit()
    db.refresh(new_machine)
    return new_machine

@router.put('/{id}', response_model=schemas.MachineResponse)
def update_machine(id: int, machine_in: schemas.MachineUpdate, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    machine = db.query(models.Machine).filter(models.Machine.id == id).first()
    if not machine:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Mesin tidak ditemukan'
        )
        
    for key, value in machine_in.model_dump(exclude_unset=True).items():
        setattr(machine, key, value)
        
    db.commit()
    db.refresh(machine)
    return machine

@router.delete('/{id}')
def delete_machine(id: int, db: Session = Depends(get_db), current_admin: models.User = Depends(auth.get_current_admin)):
    machine = db.query(models.Machine).filter(models.Machine.id == id).first()
    if not machine:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail='Mesin tidak ditemukan'
        )
        
    db.delete(machine)
    db.commit()
    return {'detail': 'Mesin berhasil dihapus'}
