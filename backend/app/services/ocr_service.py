"""
Extracts text from images and scanned (image-only) PDFs using pytesseract.

Requires the Tesseract OCR *binary* to be installed on the system
(this is separate from the pytesseract Python package):

    Ubuntu/Debian:  sudo apt-get install tesseract-ocr
    macOS:          brew install tesseract
    Windows:        https://github.com/UB-Mannheim/tesseract/wiki

For scanned PDFs, this also needs poppler (for pdf2image to rasterize pages):

    Ubuntu/Debian:  sudo apt-get install poppler-utils
    macOS:          brew install poppler
"""

import pytesseract
from PIL import Image
from pdf2image import convert_from_path


def extract_text_from_image(file_path: str) -> str:
    """
    OCRs a single image file (png, jpg, etc) and returns the text found.
    """
    image = Image.open(file_path)
    return pytesseract.image_to_string(image).strip()


def extract_text_from_scanned_pdf(file_path: str) -> str:
    """
    Rasterizes each page of a PDF to an image, then OCRs each page.
    Use this when pdf_service.extract_text() comes back empty —
    that's the signal the PDF has no embedded text layer.
    """
    pages = convert_from_path(file_path)

    text_parts = []
    for i, page_image in enumerate(pages, start=1):
        page_text = pytesseract.image_to_string(page_image).strip()
        if page_text:
            text_parts.append(page_text)

    return "\n\n".join(text_parts).strip()


def extract_text(file_path: str) -> str:
    """
    Convenience entry point: routes to the image or PDF OCR path based
    on file extension. Mirrors the extract_text(path) -> str shape of
    pdf_service and docx_service.
    """
    ext = file_path.lower().rsplit(".", 1)[-1]

    if ext == "pdf":
        return extract_text_from_scanned_pdf(file_path)
    elif ext in {"png", "jpg", "jpeg", "tiff", "bmp"}:
        return extract_text_from_image(file_path)
    else:
        raise ValueError(f"Unsupported file type for OCR: .{ext}")