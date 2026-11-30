# Penny AI

Mobile expense tracker (Flutter + Firebase) with a small Python backend for receipt scanning and AI quick add. ICS26011, 3CSB Group 1.

Scan a receipt or type a sentence like `lunch 180 at Jollibee` and Penny logs the transaction.

- `app/` - Flutter app (BLoC/Cubit + repositories)
- `functions/` - Python Cloud Functions (`scan_receipt`, `parse_quick_add`), AI through OpenRouter
- Firebase project: `pennyai-39ea6` (Auth, Firestore, Storage, Functions in `asia-southeast1`)

## Set up on your machine

### 1. Install
| Tool | Version | Notes |
|---|---|---|
| Flutter | 3.47+ | `flutter doctor` must show no issues |
| Android Studio | any | Android SDK + one emulator (AVD) |
| Node.js | 20+ | for the Firebase CLI |
| Firebase CLI | 15+ | `npm install -g firebase-tools` |
| Java | **21 or newer** | needed by the Firebase emulators. Check `java -version` |
| Python | 3.12 or 3.13 | for the functions |
| FlutterFire CLI | any | only the project owner needs it (`dart pub global activate flutterfire_cli`) |

### 2. Get the code
```bash
git clone https://github.com/W4sp24/Penny-AI.git
cd Penny-AI
```

### 3. Add the Firebase config files (sent to you privately)
These two files are gitignored, so they are **not** in the repo. The project owner sends them to you privately. Do not commit or post them anywhere public.

| File you receive | Put it here |
|---|---|
| `firebase_options.dart` | `app/lib/firebase_options.dart` |
| `google-services.json` | `app/android/app/google-services.json` |

> **Placeholder:** `[PRIVATE LINK / CHAT MESSAGE FROM PROJECT OWNER: add where to get both files]`

Then install the app dependencies:
```bash
cd app
flutter pub get
```
Without these two files the app will not compile.

You only need your own Firebase login (`firebase login`) and Editor access to the project if you will **deploy** or use the Firebase console. Running the app does not need it.

### 4. Backend (Python functions)
```bash
cd functions
python -m venv venv
venv\Scripts\pip install -r requirements.txt     # Windows
venv\Scripts\python -m pytest                    # 8 tests should pass
```

## Run the app

### Against the real Firebase project (default)
```bash
cd app
flutter run
```

### Against the local Firebase emulators (free, no deploy)
1. Create `functions/.secret.local` from `functions/.secret.local.example` and paste your OpenRouter key (one line: `OPENROUTER_API_KEY=...`). It is gitignored, never commit it.
2. From the repo root start the emulators (needs Java 21+):
   ```bash
   firebase emulators:start --project pennyai-39ea6
   ```
   If the functions do not load on Windows, give them longer to start: PowerShell `$env:FUNCTIONS_DISCOVERY_TIMEOUT="90"` first.
3. In another terminal:
   ```bash
   cd app
   flutter run --dart-define=USE_EMULATORS=true
   ```
Emulator data is wiped when the emulators stop. UI at http://localhost:4000.

## Deploy (project owner / whoever has Editor access)
Needs `firebase login` with an account that has access to `pennyai-39ea6`. Always pass `--project` and run from the repo root (not from `app/`):
```bash
firebase functions:secrets:set OPENROUTER_API_KEY --project pennyai-39ea6   # once, or when the key changes
firebase deploy --only firestore:rules,firestore:indexes,storage --project pennyai-39ea6
firebase deploy --only functions --project pennyai-39ea6
```
- Paste the key **once** when prompted. After changing the secret, redeploy the functions so they use the new version.
- To change the AI model, edit `OPENROUTER_MODEL` in `functions/.env` and redeploy. The model must support images.
- Daily AI limit per user is `AI_DAILY_LIMIT` in `functions/.env` (default 30).

## Test
```bash
cd app && flutter analyze && flutter test
cd functions && venv\Scripts\python -m pytest
```

## Build an Android APK for testers
```bash
cd app
flutter build apk --release
```
Output: `app/build/app/outputs/flutter-apk/app-release.apk`. Testers must allow "install unknown apps".

## Team rules
- Ownership is per feature folder under `app/lib/features/`. `app/lib/data/` is the shared contract: do not change a model or repository interface without telling the others.
- Shared files (one person edits at a time): `pubspec.yaml`, `main.dart`, `app.dart`, `app_router.dart`, `core/theme/`, `firebase.json`, `firestore.rules`, `storage.rules`, `README.md`.
- One branch per feature. Pull `main` before each session.
- Secrets stay out of git: `functions/.secret.local`, `firebase_options.dart`, `google-services.json`. The last two are shared privately by the project owner.
- Only the project owner runs `flutterfire configure`, so extra apps are not registered in the Firebase project by accident.
- Money is stored as integer centavos (`Money`), PHP only.

## Troubleshooting
| Problem | Fix |
|---|---|
| `firebase-tools no longer supports Java version before 21` | Install JDK 21+ and put it first in `PATH` / `JAVA_HOME` |
| `Project 'projects/default' not found` | You ran a Firebase command inside `app/`. Run it from the repo root with `--project pennyai-39ea6` |
| App will not compile: missing `firebase_options.dart` | Add the two private config files (step 3). Android also fails without `google-services.json` |
| Emulator run: `Cleartext HTTP traffic to 10.0.2.2 not permitted` | Debug manifest already allows it. Do a full rebuild, not a hot reload |
| AI says "Needs an internet connection" on the real project | The deployed `OPENROUTER_API_KEY` is wrong (for example pasted twice). Re-set it and redeploy functions |
| Functions do not load in the emulator | Set `FUNCTIONS_DISCOVERY_TIMEOUT=90`, then start the emulators again |
| `flutterfire` not recognized | Use `dart pub global run flutterfire_cli:flutterfire ...` or add `%LOCALAPPDATA%\Pub\Cache\bin` to `PATH` |

## Known limits
- Only PHP is supported. A foreign-currency receipt is saved as the number it shows, labelled PHP.
- Demo mode (`kDemoMode` in `app/lib/core/dev/demo_mode.dart`) is off. Set it to `true` only to click through the screens with fake data and no Firebase.
