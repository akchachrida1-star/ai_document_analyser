"""
Thin wrapper around the local Ollama HTTP API. Knows nothing about
summarization, Q&A, or any specific feature — just "send a prompt,
get text back." Higher-level logic (prompting, chunking, etc.)
belongs in ai_service.py, not here.

Requires Ollama running locally with a model already pulled, e.g.:
    ollama pull llama3.1
    ollama serve   (usually starts automatically on install)
"""

import requests

from app.core.config import settings

OLLAMA_BASE_URL = settings.OLLAMA_BASE_URL
OLLAMA_MODEL = settings.OLLAMA_MODEL
OLLAMA_TIMEOUT = settings.OLLAMA_TIMEOUT  # seconds — local LLMs can be slow


class OllamaError(Exception):
    """Raised when Ollama is unreachable or returns an unexpected response."""
    pass


def generate(prompt: str, model: str = OLLAMA_MODEL, temperature: float = 0.3) -> str:
    """
    Sends a single prompt to Ollama and returns the model's text response.
    Not conversational — no message history, just prompt in, text out.
    """
    try:
        response = requests.post(
            f"{OLLAMA_BASE_URL}/api/generate",
            json={
                "model": model,
                "prompt": prompt,
                "stream": False,
                "options": {"temperature": temperature},
            },
            timeout=OLLAMA_TIMEOUT,
        )
        response.raise_for_status()
    except requests.exceptions.ConnectionError:
        raise OllamaError(
            f"Could not reach Ollama at {OLLAMA_BASE_URL}. "
            "Is it running? (try: ollama serve)"
        )
    except requests.exceptions.Timeout:
        raise OllamaError(f"Ollama did not respond within {OLLAMA_TIMEOUT}s.")
    except requests.exceptions.HTTPError as exc:
        raise OllamaError(f"Ollama returned an error: {exc}")

    data = response.json()
    text = data.get("response")
    if text is None:
        raise OllamaError(f"Unexpected Ollama response shape: {data}")

    return text.strip()