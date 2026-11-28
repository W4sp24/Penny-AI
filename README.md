# Penny AI

Mobile expense tracker (Flutter + Firebase) with a small Python backend for receipt scanning and quick add. ICS26011, 3CSB Group 1.

- `app/` - Flutter app
- `functions/` - Python Cloud Functions (AI via OpenRouter)

## Run

```bash
# backend (first time)
cd functions && py -3.12 -m venv venv && venv\Scripts\pip install -r requirements.txt

# start Firebase emulators (from repo root)
firebase emulators:start

# run the app
cd app && flutter run
```
