"""
Feature-level AI logic. This is where prompts live, and where we deal
with documents being longer than the model's context window. Talks to
Ollama only through ollama_service — never calls requests/HTTP directly.
"""

from app.services import ollama_service

# Rough chars-per-token guess to keep chunks safely inside context limits.
# Conservative on purpose — local models often have smaller context
# windows than you'd expect, and going over silently truncates input.
CHUNK_CHAR_LIMIT = 6000

# How many prior turns to fold into the prompt as transcript text.
CHAT_MAX_HISTORY_MESSAGES = 10


def _chunk_text(text: str, chunk_size: int = CHUNK_CHAR_LIMIT) -> list[str]:
    """Splits text into chunks, breaking on paragraph boundaries where possible."""
    if len(text) <= chunk_size:
        return [text]

    chunks = []
    current = []
    current_len = 0

    for paragraph in text.split("\n"):
        para_len = len(paragraph) + 1
        if current_len + para_len > chunk_size and current:
            chunks.append("\n".join(current))
            current = []
            current_len = 0
        current.append(paragraph)
        current_len += para_len

    if current:
        chunks.append("\n".join(current))

    return chunks


def summarize_text(text: str) -> str:
    """
    Returns a summary of the given text. Short documents get summarized
    directly; long ones are chunked, each chunk summarized, then those
    partial summaries are combined into one final summary (map-reduce).
    """
    text = text.strip()
    if not text:
        return ""

    chunks = _chunk_text(text)

    if len(chunks) == 1:
        return _summarize_single(chunks[0])

    # Map step: summarize each chunk independently
    partial_summaries = [_summarize_single(chunk) for chunk in chunks]

    # Reduce step: summarize the summaries into one coherent result
    combined = "\n\n".join(partial_summaries)
    return _summarize_single(combined, is_combining=True)


def _summarize_single(text: str, is_combining: bool = False) -> str:
    if is_combining:
        prompt = (
            "The following are summaries of different sections of the same document. "
            "Combine them into a single, coherent summary (3-6 sentences). "
            "Do not mention that it was combined from sections.\n\n"
            f"{text}\n\nCombined summary:"
        )
    else:
        prompt = (
            "Summarize the following text in 3-6 sentences. "
            "Be concise and factual, do not add information that isn't in the text.\n\n"
            f"{text}\n\nSummary:"
        )

    return ollama_service.generate(prompt)


def translate_text(text: str, target_language: str = "Arabic") -> str:
    text = text.strip()
    if not text:
        return ""

    chunks = _chunk_text(text)

    if len(chunks) == 1:
        return _translate_single(chunks[0], target_language)

    # Long doc -> translate chunk by chunk, then join
    # (no "reduce" step needed here, unlike summarize — translation
    # doesn't need to be condensed, just stitched back together)
    translated_chunks = [_translate_single(chunk, target_language) for chunk in chunks]
    return "\n\n".join(translated_chunks)


def _translate_single(text: str, target_language: str) -> str:
    prompt = (
        f"Translate the following text into {target_language}. "
        "Preserve the meaning and tone. Return only the translation, "
        "with no explanation or commentary.\n\n"
        f"{text}\n\nTranslation:"
    )
    return ollama_service.generate(prompt)


# ---------------------------------------------------------------------------
# Chat / Q&A
# ---------------------------------------------------------------------------
#
# Same shape of problem as summarize_text: the document may not fit in one
# prompt. Truncating would silently hide content the user might be asking
# about, so instead we do a map-reduce specific to answering:
#
#   short doc  -> answer directly against the full text
#   long doc   -> map: ask each chunk "does this help answer the question,
#                 and if so what's the relevant excerpt?"
#              -> reduce: answer using only the relevant excerpts gathered
#
# This is a cheap stand-in for real retrieval (embeddings/vector search).
# It costs one extra Ollama call per chunk on long documents, but keeps
# answers grounded without needing new infra.

_NOT_RELEVANT = "NOT_RELEVANT"


def _format_history(history: list) -> str:
    """
    history: list of objects with .role ("user"/"assistant") and .content,
    e.g. ChatMessage model instances. Skips assistant turns that errored.
    """
    recent = history[-CHAT_MAX_HISTORY_MESSAGES:] if history else []
    lines = []
    for msg in recent:
        if msg.role == "assistant" and getattr(msg, "error_message", None):
            continue
        speaker = "User" if msg.role == "user" else "Assistant"
        lines.append(f"{speaker}: {msg.content}")
    return "\n".join(lines)


def _extract_relevant(chunk: str, question: str) -> str | None:
    prompt = (
        "You are given one section of a document and a question about the document.\n"
        f'If this section contains information relevant to answering "{question}", '
        "quote or closely paraphrase the relevant part (a few sentences max).\n"
        f'If it contains nothing relevant, reply with exactly: {_NOT_RELEVANT}\n\n'
        f"Section:\n{chunk}\n\nRelevant excerpt:"
    )
    result = ollama_service.generate(prompt, temperature=0.0).strip()
    if result == _NOT_RELEVANT or _NOT_RELEVANT in result:
        return None
    return result


def answer_question(*, document_text: str, document_title: str, question: str, history: list = None) -> str:
    """
    Answers a question about a document, grounded only in its content.

    document_text: full extracted_text of the document
    document_title: shown to the model for context, not used for retrieval
    question: the user's current message
    history: prior ChatMessage-like objects for this session (optional)
    """
    document_text = (document_text or "").strip()
    history_block = _format_history(history or [])

    if not document_text:
        return "I don't have any extracted text for this document yet, so I can't answer questions about it."

    chunks = _chunk_text(document_text)

    if len(chunks) == 1:
        context = chunks[0]
    else:
        # Map step: pull relevant excerpts only
        excerpts = [_extract_relevant(chunk, question) for chunk in chunks]
        excerpts = [e for e in excerpts if e]
        context = "\n\n".join(excerpts) if excerpts else (
            "(No section of the document appeared relevant to this question.)"
        )

    history_section = f"Conversation so far:\n{history_block}\n\n" if history_block else ""

    prompt = (
        "You are a helpful assistant answering questions about ONE specific document. "
        "Only use the document content below to answer. If the answer isn't in it, "
        "say so clearly instead of guessing.\n\n"
        f"Document title: {document_title}\n\n"
        "--- RELEVANT DOCUMENT CONTENT ---\n"
        f"{context}\n"
        "--- END DOCUMENT CONTENT ---\n\n"
        f"{history_section}"
        f"User: {question}\n"
        "Assistant:"
    )

    return ollama_service.generate(prompt, temperature=0.3)