# core/utils/mathx.py

def percent(part, whole):
    if whole == 0: return 0
    return (part / whole) * 100

def discount(price, percent):
    return round(price - (price * (percent / 100)), 2)

def average(values):
    return sum(values) / len(values) if values else 0

def median(values):
    values = sorted(values)
    n = len(values)
    mid = n // 2
    return (values[mid] + values[~mid]) / 2
