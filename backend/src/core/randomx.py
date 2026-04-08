# core/utils/randomx.py
import string, random, uuid

def uuid4():
    return str(uuid.uuid4())

def random_string(n=12):
    return ''.join(random.choices(string.ascii_letters + string.digits, k=n))

def random_digits(n=6):
    return ''.join(random.choices(string.digits, k=n))

def otp():
    return random_digits(6)
