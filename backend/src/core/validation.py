# core/utils/validation.py
import re

def is_email(value): return bool(re.match(r"^[\w\.-]+@[\w\.-]+\.\w+$", value))
def is_phone(value): return bool(re.match(r"^(01)[0-9]{9}$", value))
def is_password_strong(p): return len(p) >= 8 and re.search(r"\d", p)
def is_username(v): return bool(re.match(r"^[a-zA-Z0-9_]{3,20}$", v))
def not_empty(v): return v not in (None, "", [], {})
def is_int(v): return str(v).isdigit()

def is_url(x): return bool(re.match(r"^https?:\/\/", x))
def is_name(x): return bool(re.match(r"^[a-zA-Z\s]{2,50}$", x))
def is_float(x): return bool(re.match(r"^[0-9]*\.[0-9]+$", str(x)))
def max_len(x, n): return len(x) <= n
def min_len(x, n): return len(x) >= n
