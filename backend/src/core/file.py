# core/utils/file.py
import os, shutil

def delete_if_exists(path):
    if os.path.exists(path):
        os.remove(path)
        return True
    return False


def file_exists(path): return os.path.isfile(path)
def dir_exists(path): return os.path.isdir(path)

def ensure_dir(path):
    os.makedirs(path, exist_ok=True)

def copy(src, dst):
    ensure_dir(os.path.dirname(dst))
    shutil.copy(src, dst)

def move(src, dst):
    ensure_dir(os.path.dirname(dst))
    shutil.move(src, dst)
