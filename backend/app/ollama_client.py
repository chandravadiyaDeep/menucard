import httpx

from .config import (
    OLLAMA_BASE_URL,
    OLLAMA_MODEL,
    OLLAMA_TIMEOUT_SECONDS,
)
from .prompts import build_messages


class OllamaUnavailable(Exception):
    """Raised when the local model service cannot answer a request."""


async def ask_model(
    *, scan_type: str, scan_content: str, question: str
) -> str:
    payload = {
        "model": OLLAMA_MODEL,
        "stream": False,
        "think": False,
        "messages": build_messages(
            scan_type=scan_type,
            scan_content=scan_content,
            question=question,
        ),
        "options": {
            "temperature": 0.2,
            "num_predict": 450,
        },
    }

    try:
        async with httpx.AsyncClient(
            timeout=OLLAMA_TIMEOUT_SECONDS
        ) as client:
            response = await client.post(
                f"{OLLAMA_BASE_URL}/api/chat",
                json=payload,
            )
            response.raise_for_status()
            data = response.json()
    except (httpx.HTTPError, ValueError) as error:
        raise OllamaUnavailable(
            "The local AI model is unavailable. Check that Ollama is running and the model has been downloaded."
        ) from error

    answer = data.get("message", {}).get("content", "")
    if not isinstance(answer, str) or not answer.strip():
        raise OllamaUnavailable("The local AI model returned an empty answer.")

    return answer.strip()
