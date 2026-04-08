# core/utils/format.py

def currency(amount, symbol="$"):
    return f"{symbol}{float(amount):,.2f}"

def bytes_to_mb(size):
    return f"{size / (1024 * 1024):.2f}MB"

def number_compact(num):
    for unit in ["", "K", "M", "B", "T"]:
        if abs(num) < 1000:
            return f"{num:.1f}{unit}"
        num /= 1000
