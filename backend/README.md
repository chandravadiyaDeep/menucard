# ScanWise Local AI Service

This service adds contextual question answering without a hosted AI API key. It runs Ollama locally and uses the Qwen3 1.7B model by default.

## Requirements

- Docker Desktop with Docker Compose.
- Enough RAM and disk space for the model. The Qwen3 1.7B Ollama quantization is approximately 1.4 GB, with additional runtime memory required.
- For faster answers, use a machine with supported GPU acceleration.

## Start the service

From the repository root:

```powershell
docker compose up -d --build
docker compose exec ollama ollama pull qwen3:1.7b
```

Check the API:

```powershell
Invoke-RestMethod http://127.0.0.1:8000/health
```

API documentation is available locally at `http://127.0.0.1:8000/docs`.

## Connect the mobile app

Android emulator:

```powershell
flutter run --dart-define=SCANWISE_AI_BASE_URL=http://10.0.2.2:8000
```

iOS simulator (run on macOS):

```bash
flutter run --dart-define=SCANWISE_AI_BASE_URL=http://127.0.0.1:8000
```

For a physical phone, use the computer's LAN IP address and make the API port reachable on that trusted network. The default Compose binding is localhost-only. If you change it to a LAN binding, use a trusted private network and firewall rules; do not expose this unauthenticated development API to the public internet.

## API

`POST /api/v1/ask`

Request:

```json
{
  "scan_type": "TEXT",
  "scan_content": "Text decoded from a QR code",
  "question": "Explain this in simple terms."
}
```

Response:

```json
{
  "answer": "The decoded content says ...",
  "model": "qwen3:1.7b"
}
```

## Security and limitations

- Scan content is treated as untrusted data in the system prompt.
- The mobile app sends content only after the user explicitly submits a question.
- Wi-Fi QR passwords are masked before the app passes scan context to the AI service.
- This API has no user authentication, quotas, or abuse controls. It is for local development only.
- Do not deploy it publicly until authentication, HTTPS, rate limits, request logging policy, monitoring, and privacy disclosures are implemented.
- Small models can hallucinate. Answers are explanations, not proof of authenticity, safety, or correctness.
- The model weights are identified as Apache-2.0 by the Qwen model card; verify the exact distributed model and Ollama artifact terms before redistribution.
