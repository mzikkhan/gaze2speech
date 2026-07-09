# Gaze2Speech

**Letting people spell with their eyes and hear their words spoken aloud.**

Gaze2Speech is a real-time, gaze-controlled communication system for people who have lost most or all voluntary movement except control of their eyes (e.g., individuals living with ALS, locked-in syndrome, or other severe motor impairments). A user "traces" a letter shape in the air with their eyes while looking into a camera; the app tracks that gaze trajectory, classifies it as a written character, and speaks it aloud — no touch, switch, or external hardware required beyond a standard camera.

This project was built for [Hack the North](https://hackthenorth.com/) and is inspired directly by my grandmother, who lives with ALS and can no longer communicate through movement or speech, but who can still move her eyes.

---

## Table of Contents

- [How It Works](#how-it-works)
- [Tech Stack](#tech-stack)
- [Repository Structure](#repository-structure)
- [Prerequisites](#prerequisites)
- [Setup & Installation](#setup--installation)
  - [1. Clone the repository](#1-clone-the-repository)
  - [2. Backend setup](#2-backend-setup)
  - [3. Python AI pipeline setup](#3-python-ai-pipeline-setup)
  - [4. Frontend (Flutter) setup](#4-frontend-flutter-setup)
- [Environment Variables](#environment-variables)
- [Running the App](#running-the-app)
- [API Reference](#api-reference)
- [The AI Pipeline](#the-ai-pipeline)
- [Known Limitations & Notes for Contributors](#known-limitations--notes-for-contributors)
- [Roadmap](#roadmap)
- [License](#license)
- [Acknowledgments](#acknowledgments)

---

## How It Works

1. **Capture** — The Flutter app records a short video of the user's face while they trace a letter shape with their eyes.
2. **Upload** — The video is sent from the mobile app to the Node.js/Express backend.
3. **Track** — The backend hands the video off to a Python subprocess, which uses **MediaPipe FaceMesh** to locate the iris/pupil landmarks in every frame and plots the pupil's movement path over time.
4. **Classify** — The resulting gaze-trajectory image is preprocessed (resized, grayscaled, thresholded) and passed to a trained **scikit-learn RandomForestClassifier** that predicts which letter of the alphabet the trajectory represents.
5. **Speak** — The predicted letter is converted to speech using **Google Text-to-Speech (gTTS)**.
6. **Respond** — The letter, the base64-encoded audio, and a base64-encoded image of the traced path are returned to the app, where the letter is spoken aloud and appended to a running message the user is building.

```
Flutter App  →  Express API  →  Python (MediaPipe + OpenCV + RandomForest + gTTS)  →  MongoDB / Google Drive
   (capture)      (auth, routing,        (gaze tracking, classification,                (user data,
                   file handling)          text-to-speech)                               image archive)
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Frontend** | Flutter (Dart), Dio (HTTP client), `camera`, `audioplayers` / `just_audio`, `shared_preferences`, Firebase Auth |
| **Backend** | Node.js, Express, Mongoose (MongoDB), JWT auth, Nodemailer (email verification), Multer (file uploads), `python-shell` (Node ⇄ Python bridge) |
| **AI / CV Pipeline** | Python, OpenCV, MediaPipe (FaceMesh), NumPy, Pillow, Matplotlib, scikit-learn (RandomForestClassifier), gTTS |
| **Database / Storage** | MongoDB (user accounts), Google Drive API (traced-letter image archive) |
| **Auth** | JWT (backend sessions), bcrypt (password hashing), email verification flow |

---

## Repository Structure

```
gaze2speech/
├── LICENSE
├── README.md                  ← you are here
├── backend/
│   ├── server.js              # Express app entry point
│   ├── ai_pipeline.py         # Gaze tracking + letter classification + TTS
│   ├── config/
│   │   └── db.js              # MongoDB connection
│   ├── controllers/
│   │   ├── userController.js  # Auth, video/image upload, audio retrieval
│   │   └── gdrive.js          # Google Drive OAuth helper
│   ├── middlewares/
│   │   └── authMiddleware.js  # JWT verification
│   ├── models/
│   │   ├── userModels.js
│   │   └── imageModels.js
│   ├── routes/
│   │   └── userRoutes.js
│   ├── .env                   # Local environment config (NOT committed — see below)
│   └── package.json
└── frontend/
    ├── lib/
    │   ├── main.dart
    │   ├── main_layout.dart
    │   ├── components/        # Reusable widgets (buttons, app bar, sign-up form)
    │   ├── models/             # Auth data model
    │   ├── providers/
    │   │   └── dio_provider.dart  # All API calls to the backend
    │   ├── screens/
    │   │   ├── auth/           # Login / signup
    │   │   ├── homepage/       # Core capture + playback experience
    │   │   └── splash_screen.dart
    │   └── utils/
    │       ├── config.dart     # App constants, host URL, theming
    │       └── text.dart
    └── pubspec.yaml
```

---

## Prerequisites

Make sure the following are installed before setting up the project:

- **Node.js** ≥ 16.x and npm
- **Python** ≥ 3.9
- **Flutter SDK** ≥ 3.x (`flutter doctor` should pass with no blocking issues)
- **MongoDB** (local instance or a hosted cluster, e.g. MongoDB Atlas)
- A **Google Cloud** project with the Drive API enabled (only required if you want image archiving to work)
- A **Gmail account with an App Password** (for the Nodemailer email-verification flow)

---

## Setup & Installation

### 1. Clone the repository

```bash
git clone https://github.com/<your-username>/gaze2speech.git
cd gaze2speech
```

### 2. Backend setup

```bash
cd backend
npm install
```

Create a `.env` file inside `backend/` (see [Environment Variables](#environment-variables) below for the full list).

### 3. Python AI pipeline setup

The backend shells out to `ai_pipeline.py` via `python-shell`, so Python and its dependencies must be available on the same machine as the Node server.

```bash
cd backend
python -m venv venv
source venv/bin/activate        # Windows: venv\Scripts\activate

pip install opencv-python mediapipe numpy pillow matplotlib scikit-learn gTTS pyautogui
```

> **Model file:** `ai_pipeline.py` expects a trained classifier at `backend/hcr.pkl` (a pickled scikit-learn `RandomForestClassifier` trained to recognize hand-traced alphabet characters from a 28×28 grayscale image, in the spirit of an MNIST-style character classifier). This file is intentionally excluded from version control (see `.gitignore`) — you will need to either train your own model on a labeled handwritten-character dataset and place it at `backend/hcr.pkl`, or request the pretrained weights from the author.

> **Google credentials:** `userController.js` and `gdrive.js` reference local service-account / OAuth client JSON files (also gitignored) for uploading traced-letter images to Google Drive. To enable this feature, create a service account in Google Cloud Console, enable the Drive API, download the credentials JSON, and place it in `backend/controllers/` under the filename referenced in `userController.js`. This step is optional — the app will still work without it, but image archiving to Drive will fail.

### 4. Frontend (Flutter) setup

```bash
cd frontend
flutter pub get
```

Update the backend host address in `frontend/lib/utils/config.dart`:

```dart
static const hostUrl = "192.168.0.145"; // ← replace with your machine's local IP or deployed backend URL
```

> Because the app uses direct IP-based requests (`http://$hostUrl:5559/...`) rather than a configurable base URL/environment file, your phone/simulator and backend server need to be reachable on the same network during local development.

---

## Environment Variables

Create `backend/.env` with the following keys:

| Variable | Description |
|---|---|
| `NODE_MODE` | Environment name (e.g., `development`, `production`) |
| `PORT` | Port the Express server listens on (referenced in code as `5559` on the frontend side) |
| `JWT_SECRET` | Secret used to sign/verify JWTs |
| `DATABASE` | MongoDB connection string |
| `EMAIL` | Gmail address used to send verification emails |
| `PASS` | Gmail App Password (not your regular account password) |

> ⚠️ **Security note:** `.env` currently lives inside `backend/` but is **not** listed in `backend/.gitignore`. Before pushing this repository publicly, add `.env` to `.gitignore` and rotate any credentials (JWT secret, database URI, email app password) that may have previously been committed in project history.

---

## Running the App

**1. Start MongoDB** (if running locally):

```bash
mongod
```

**2. Start the backend:**

```bash
cd backend
npm run server     # nodemon, auto-restarts on changes
# or
npm start           # plain node
```

The API will be available at `http://localhost:<PORT>` (default referenced by the frontend: `5559`).

**3. Run the Flutter app:**

```bash
cd frontend
flutter run
```

Select a connected device/emulator when prompted. Grant camera permissions when the app requests them.

---

## API Reference

Base path: `/api/user`

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `POST` | `/signup` | — | Register a new user; hashes password, sends email verification link |
| `GET` | `/verify-email?token=...` | — | Verifies a user's email via the link sent on signup |
| `POST` | `/login` | — | Authenticates a user and returns a JWT + basic profile data |
| `POST` | `/getUserData` | JWT (`authMiddleware`) | Returns the authenticated user's profile |
| `POST` | `/getData` | — | Looks up a user's basic info by email |
| `GET` | `/getUserData/:id` | — | Looks up a user's basic info by Mongo `_id` |
| `GET` | `/checkUserExistsPhone/:phoneNumber` | — | Checks whether a user exists for a given phone number |
| `POST` | `/uploadVideo` | — | Accepts a video file (`multipart/form-data`, field `video`) + `email`; runs the AI pipeline and returns the predicted letter, base64 audio, and base64 traced-path image |
| `POST` | `/uploadImage` | — | Uploads a base64-encoded traced-letter image to Google Drive and logs the URL in MongoDB |
| `GET` | `/getAudio` | — | Streams back a generated audio file |

---

## The AI Pipeline

`backend/ai_pipeline.py` runs as a short-lived subprocess invoked once per video upload:

1. **`track(videopath)`** — Opens the uploaded video with OpenCV, runs MediaPipe's `FaceMesh` (with `refine_landmarks=True` for iris precision) on every frame, and records the screen-mapped `(x, y)` position of the pupil landmark across the whole clip. The resulting path is rendered to an in-memory Matplotlib plot (axes hidden) to visually represent the traced shape.
2. **`translate(img)`** — Resizes that trajectory plot to 28×28, converts to grayscale, thresholds and inverts it (matching the format the classifier was trained on), and feeds the flattened pixel array into the pretrained `RandomForestClassifier` (`hcr.pkl`) to predict a letter A–Z.
3. **Text-to-speech** — The predicted letter is passed to `gTTS`, saved as an MP3, and base64-encoded alongside the traced-path image for the response payload.

This is intentionally a lightweight, CPU-friendly pipeline (no GPU or deep learning framework required at inference time), which keeps latency low enough for a responsive mobile experience.

---

## Known Limitations & Notes for Contributors

- **Secrets hygiene:** `backend/.env` is currently tracked and not gitignored — rotate all credentials and add it to `.gitignore` before treating this as a public-facing repo.
- **Hardcoded host IP:** `frontend/lib/utils/config.dart` hardcodes a local IP address (`hostUrl`) rather than using build flavors or a `.env`-style config for the frontend. Swapping between local/staging/prod backends currently requires a code change.
- **Legacy naming:** The Flutter package is still named `appointment_app` internally (a holdover from an earlier project template) — renaming the package would require updating all `package:appointment_app/...` imports.
- **Unused dependencies:** `backend/package.json` includes packages (e.g., `stripe`, `hbs`) that are not referenced anywhere in the current codebase and can likely be removed.
- **Generated artifacts:** Files like `letter.mp3` in the repo root/`controllers/` are pipeline output, not source — consider adding them to `.gitignore` alongside the existing `temp_video.mp4` and `extracted_letter.png` entries.
- **Model portability:** The classifier (`hcr.pkl`) is a pretrained artifact excluded from the repo; anyone cloning the project needs their own model file or training pipeline to reproduce classification results end-to-end.

---

## Roadmap

- [ ] Replace hardcoded backend host with environment-based configuration for the Flutter app
- [ ] Move `.env` out of version control and document a `.env.example`
- [ ] Add automated tests for the Express routes and the Python pipeline
- [ ] Explore a deep learning-based gaze-to-character model to improve accuracy on more complex traced shapes
- [ ] Package the Python pipeline as a proper microservice (FastAPI) instead of a `python-shell` subprocess call
- [ ] Add on-device fallback so the app can function without a live backend connection

---

## License

This project is licensed under an **All Rights Reserved** license — see [`LICENSE`](./LICENSE) for full terms. The repository is public for portfolio and demonstration purposes only; no permission is granted to copy, modify, or reuse the code without written consent from the author.

---

## Acknowledgments

Built for Hack the North. Gaze2Speech exists because of my grandmother, who lives with ALS and can no longer move or speak — but can still move her eyes. This project is for her, and for everyone else who has something to say and no way to say it yet.

**Author:** Mohammad Zaed Iqbal Khan
[LinkedIn](https://www.linkedin.com/in/zaed-khan-658517230/) · [GitHub](https://github.com/mzikkhan) · zaedkhan2019@gmail.com
