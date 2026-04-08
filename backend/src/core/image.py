# core/utils/image.py
from PIL import Image
import os

def resize(path, w, h):
    img = Image.open(path)
    img = img.resize((w, h))
    img.save(path)
    return True

def to_webp(path):
    img = Image.open(path)
    new = path.rsplit('.', 1)[0] + ".webp"
    img.save(new, "webp")
    return new

def compress(path, quality=70):
    img = Image.open(path)
    img.save(path, optimize=True, quality=quality)
    return True
