import os
import sys
from dotenv import load_dotenv

# Load database configuration from backend/.env
load_dotenv('backend/.env')

# Force use of 127.0.0.1 to avoid IPv6 localhost resolution issues
db_url = os.getenv('DATABASE_URL')
if db_url and 'localhost' in db_url:
    os.environ['DATABASE_URL'] = db_url.replace('localhost', '127.0.0.1')

# Add backend directory to system path
sys.path.append(os.path.abspath('backend'))

try:
    from app.database import SessionLocal
    from app.models import User
    from app.auth import get_password_hash
    import pymysql
except ImportError as e:
    print(f"Error importing modules: {e}")
    print("Please make sure the virtual environment is activated or use the correct python interpreter.")
    sys.exit(1)

def main():
    print("Connecting to the database...")
    db = SessionLocal()
    try:
        # Search for user davi098
        user = db.query(User).filter(User.username == 'davi098').first()
        
        # New password hash for 'password123'
        new_hash = get_password_hash('password123')
        
        if user:
            print(f"User '{user.username}' found. Resetting password...")
            user.password = new_hash
            db.commit()
            print("====================================================")
            print("BERHASIL: Password untuk 'davi098' telah di-reset!")
            print("Username : davi098")
            print("Password : password123")
            print("====================================================")
        else:
            print("User 'davi098' not found. Creating a new user...")
            new_user = User(
                username='davi098',
                email='davi098@example.com',
                password=new_hash,
                nama_lengkap='Davi Pratama',
                role='admin'  # Set as admin by default
            )
            db.add(new_user)
            db.commit()
            print("====================================================")
            print("BERHASIL: User baru 'davi098' telah dibuat!")
            print("Username : davi098")
            print("Password : password123")
            print("====================================================")
    except Exception as e:
        print("\nGagal menyambung ke database MySQL!")
        print("Detail Error:", e)
        print("\nSilakan periksa:")
        print("1. Apakah MySQL di XAMPP/Laragon sudah berstatus START?")
        print("2. Apakah port 3306 sudah benar dan tidak bentrok?")
    finally:
        db.close()

if __name__ == "__main__":
    main()
