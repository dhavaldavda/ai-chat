# flutter-ai-starter

A Flutter chat screen that calls a local FastAPI backend, which calls Gemini and returns the reply. Built as Week 1 of a mobile-plus-AI learning plan.

## What it does

- A text field and a scrolling message list, with your messages on the right and replies on the left.
- Sends `{"message": "..."}` to `POST /chat` and shows the `reply` from the backend.
- Shows "Thinking…" while waiting, a 60-second timeout, and a message in the chat if the backend cannot be reached or returns an error.

## Backend (required)

This app does nothing on its own. Run the backend first: `ai-backend`, a FastAPI app with `POST /chat` (Gemini) and `POST /summarize`.

```bash
git clone https://github.com/dhavaldavda/ai-backend.git
cd ai-backend
python3 -m venv venv
source venv/bin/activate
pip install fastapi uvicorn google-genai python-dotenv
