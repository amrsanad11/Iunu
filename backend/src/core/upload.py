# core/upload.py
import os
import uuid
from datetime import datetime
from typing import List, Optional
from fastapi import UploadFile, HTTPException
from PIL import Image
import io

# Allowed file extensions
ALLOWED_IMAGE_EXTENSIONS = {"jpg", "jpeg", "png", "gif", "webp"}
ALLOWED_DOCUMENT_EXTENSIONS = {"pdf", "doc", "docx", "txt"}

# Max file sizes (in bytes)
MAX_IMAGE_SIZE = 5 * 1024 * 1024  # 5MB
MAX_DOCUMENT_SIZE = 10 * 1024 * 1024  # 10MB

# Upload base directory
UPLOAD_DIR = "images"


def get_file_extension(filename: str) -> str:
    """Get file extension"""
    return filename.rsplit(".", 1)[1].lower() if "." in filename else ""


def is_allowed_file(filename: str, allowed_extensions: set) -> bool:
    """Check if file extension is allowed"""
    ext = get_file_extension(filename)
    return ext in allowed_extensions


def generate_unique_filename(original_filename: str) -> str:
    """Generate unique filename"""
    ext = get_file_extension(original_filename)
    unique_name = f"{uuid.uuid4().hex}.{ext}"
    return unique_name


def get_upload_path(file_type: str = "general") -> str:
    """Get upload path with date-based subdirectories"""
    today = datetime.now()
    year = today.strftime("%Y")
    month = today.strftime("%m")

    path = os.path.join(UPLOAD_DIR, file_type, year, month)
    os.makedirs(path, exist_ok=True)
    return path


async def save_upload_file(file: UploadFile, file_type: str = "general") -> str:
    """Save uploaded file and return relative path"""
    # Read file content
    content = await file.read()

    # Generate unique filename
    unique_filename = generate_unique_filename(file.filename) #type: ignore


    # Get upload path
    upload_path = get_upload_path(file_type)

    # Full file path
    file_path = os.path.join(upload_path, unique_filename)

    # Save file
    with open(file_path, "wb") as f:
        f.write(content)

    # Return relative path
    return file_path.replace("\\", "/")


async def save_image(
    file: UploadFile,
    max_size: int = MAX_IMAGE_SIZE,
    resize: Optional[tuple] = None
) -> str:
    """Save image file with optional resizing"""
    # Validate extension
    if not is_allowed_file(file.filename, ALLOWED_IMAGE_EXTENSIONS): #type: ignore
        raise HTTPException(
            status_code=400,
            detail=f"Invalid file type. Allowed: {', '.join(ALLOWED_IMAGE_EXTENSIONS)}"
        )

    # Read file content
    content = await file.read()

    # Check file size
    if len(content) > max_size:
        raise HTTPException(
            status_code=400,
            detail=f"File too large. Max size: {max_size / (1024 * 1024):.1f}MB"
        )

    # Open image
    try:
        image = Image.open(io.BytesIO(content))

        # Resize if needed
        if resize:
            image.thumbnail(resize, Image.Resampling.LANCZOS)

        # Generate unique filename
        unique_filename = generate_unique_filename(file.filename) #type: ignore

        # Get upload path
        upload_path = get_upload_path("images")

        # Full file path
        file_path = os.path.join(upload_path, unique_filename)

        # Save image
        image.save(file_path, optimize=True, quality=85)

        # Return relative path
        return file_path.replace("\\", "/")

    except Exception as e:
        raise HTTPException(
            status_code=400, detail=f"Invalid image file: {str(e)}")


async def save_document(file: UploadFile, max_size: int = MAX_DOCUMENT_SIZE) -> str:
    """Save document file"""
    # Validate extension
    if not is_allowed_file(file.filename, ALLOWED_DOCUMENT_EXTENSIONS): #type: ignore
        raise HTTPException(
            status_code=400,
            detail=f"Invalid file type. Allowed: {', '.join(ALLOWED_DOCUMENT_EXTENSIONS)}"
        )

    # Read file content
    content = await file.read()

    # Check file size
    if len(content) > max_size:
        raise HTTPException(
            status_code=400,
            detail=f"File too large. Max size: {max_size / (1024 * 1024):.1f}MB"
        )

    # Generate unique filename
    unique_filename = generate_unique_filename(file.filename) #type: ignore

    # Get upload path
    upload_path = get_upload_path("documents")

    # Full file path
    file_path = os.path.join(upload_path, unique_filename)

    # Save file
    with open(file_path, "wb") as f:
        f.write(content)

    # Return relative path
    return file_path.replace("\\", "/")


async def save_multiple_images(files: List[UploadFile]) -> List[str]:
    """Save multiple image files"""
    paths = []
    for file in files:
        path = await save_image(file)
        paths.append(path)
    return paths


def delete_file(file_path: str) -> bool:
    """Delete file"""
    try:
        if os.path.exists(file_path):
            os.remove(file_path)
            return True
        return False
    except Exception:
        return False
