# core/utils/hashing.py
import bcrypt
import hashlib

def sha256(text: str):
    return hashlib.sha256(text.encode()).hexdigest()

def md5(text: str):
    return hashlib.md5(text.encode()).hexdigest()

def hash_password(password: str):
    return bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()

def verify_password(password: str, hashed: str):
    return bcrypt.checkpw(password.encode(), hashed.encode())
