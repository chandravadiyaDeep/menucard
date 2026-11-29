from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from .config import OLLAMA_MODEL
from .ollama_client import OllamaUnavailable, ask_model
from .schemas import AskRequest, AskResponse

app = FastAPI(
    title="ScanWise AI Service",
    version="0.1.0",
    description="Local, self-hostable question answering for scan context.",
)

# Native mobile clients do not rely on browser CORS. These local origins support
# optional browser-based development tools; this is not an authentication layer.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["Content-Type"],
)


@app.get("/health")
async def health() -> dict[str, str]:
    return {"status": "ok", "model": OLLAMA_MODEL}


@app.post("/api/v1/ask", response_model=AskResponse)
async def ask(request: AskRequest) -> AskResponse:
    try:
        answer = await ask_model(
            scan_type=request.scan_type,
            scan_content=request.scan_content,
            question=request.question,
        )
    except OllamaUnavailable as error:
        raise HTTPException(status_code=503, detail=str(error)) from error

    return AskResponse(answer=answer, model=OLLAMA_MODEL)
