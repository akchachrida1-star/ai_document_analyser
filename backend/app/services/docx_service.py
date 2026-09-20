"""
Extracts raw text from .docx files using python-docx.
"""

from docx import Document as DocxDocument


def extract_text(file_path: str) -> str:
    """
    Reads a .docx file and returns its text content as a single string,
    paragraphs joined by newlines. Also pulls text out of tables, since
    those are easy to miss otherwise.
    """
    doc = DocxDocument(file_path)

    parts = []

    for paragraph in doc.paragraphs:
        if paragraph.text.strip():
            parts.append(paragraph.text)

    for table in doc.tables:
        for row in table.rows:
            row_text = " | ".join(cell.text.strip() for cell in row.cells)
            if row_text.strip(" |"):
                parts.append(row_text)

    return "\n".join(parts).strip()