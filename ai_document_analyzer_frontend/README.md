# AI Document Analyzer — Flutter Frontend

A Flutter frontend for the AI Document Analyzer application.

The application allows users to:

- Create an account and log in
- Upload documents
- View uploaded documents
- Extract text from supported documents
- Generate AI summaries
- Translate document content
- Chat with AI about documents
- View previous analysis results
- Manage their profile

The frontend communicates with a separate FastAPI backend.

---

## Architecture

```text
Flutter Frontend
       |
       | HTTP / REST API
       v
FastAPI Backend
       |
       +-- PostgreSQL
       |
       +-- Ollama
```

This folder contains the Flutter frontend. The backend is in `../backend`.

## Run with Docker (recommended)

From the project root:

```bash
docker compose up --build
```

Then open http://localhost:3000. Flutter does not need to be installed. The sections below are only for development without Docker.

---

## Technologies

- Flutter
- Dart
- Riverpod
- GoRouter
- Dio
- REST API
- Material Design

---

## Requirements

Before running the application, install:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio, if running on Android
- Android emulator or physical Android device

Verify Flutter:

```bash
flutter --version
```

Verify the development environment:

```bash
flutter doctor
```

Resolve any important issues reported by `flutter doctor` before running the application.

---

## Installation

### 1. Clone the repository

```bash
git clone <repository-url>
cd ai_document_analyser/ai_document_analyzer
```

### 2. Install dependencies

```bash
flutter pub get
```

---

## Backend Configuration

The Flutter application requires the FastAPI backend to be running. Make sure the backend is started before launching the application.

See `../README.md` for how to start the backend.

The frontend must be configured to use the correct backend API URL, for example:

```text
http://localhost:8000
```

The exact configuration depends on the platform:

- Android emulator
- Physical Android device
- Windows
- Linux
- Web

Note: `localhost` inside an Android emulator refers to the emulator itself, not the host computer. Android emulator configurations may therefore require a different API address.

---

## Running the Application

Connect an Android device or start an emulator.

Check available devices:

```bash
flutter devices
```

Run the application:

```bash
flutter run
```

You can also specify a device:

```bash
flutter run -d <device-id>
```

---

## Development

During development, useful commands include:

| Command | Description |
|---|---|
| `flutter pub get` | Install/update dependencies |
| `flutter analyze` | Analyze the Dart code for potential problems |
| `flutter test` | Run the project's tests |
| `flutter clean` | Clean generated Flutter build files |

After `flutter clean`, reinstall dependencies with `flutter pub get`.

---

## Project Structure

The project follows a feature-oriented structure:

```text
lib/
├── core/
│   ├── config/
│   ├── network/
│   └── routing/
│
├── models/
│
├── features/
│   ├── auth/
│   ├── documents/
│   ├── chat/
│   └── reports/
│
├── shared/
│   └── widgets/
│
└── main.dart
```

**core** — Application-wide infrastructure such as the API client, application configuration, routing, and authentication infrastructure.

**models** — Data models used by the application.

**features** — Functionality organized by application feature: authentication, documents, chat, reports.

**shared** — Reusable UI components and widgets.

---

## Authentication

The frontend communicates with the backend using token-based authentication. After authentication, the API client includes the access token in requests:

```text
Authorization: Bearer <access_token>
```

Authentication state is managed through Riverpod.

---

## API Communication

The application uses Dio for HTTP communication with the FastAPI backend. The general flow is:

```text
Flutter UI
    |
    v
Riverpod Provider / Controller
    |
    v
Repository / Service
    |
    v
Dio API Client
    |
    v
FastAPI Backend
```

This keeps UI code separate from API and business logic.

---

## Navigation

The application uses GoRouter for navigation. Main areas include:

- Login
- Home
- Upload
- Documents
- Results
- Profile
- Admin area

Protected routes require authentication.

---

## Building the Application

### Android APK

Build a release APK:

```bash
flutter build apk --release
```

The generated APK can be found under:

```text
build/app/outputs/flutter-apk/
```

### Android App Bundle

For Play Store distribution:

```bash
flutter build appbundle --release
```

---

## Security Notes

Do not commit sensitive information to GitHub, including:

- `.env` files
- API keys
- Passwords
- Private credentials
- Access tokens

Use configuration files or environment-specific configuration for sensitive values.

---

## Troubleshooting

**Flutter command not found**

Verify that Flutter is installed and added to your system PATH:

```bash
flutter --version
```

**Dependencies are missing**

```bash
flutter pub get
```

**Build problems**

```bash
flutter clean
flutter pub get
flutter run
```

**Backend connection problems**

Verify that:

- The FastAPI backend is running
- The API URL is correct
- The device can reach the backend
- The Android emulator is using the correct host address if the backend runs on the development machine
- CORS is correctly configured when running on Flutter Web

---

## Related Project

Backend: FastAPI + PostgreSQL + Ollama, in `../backend`.

---

## Development Workflow

```text
Clone repository
      |
      v
flutter pub get
      |
      v
Configure backend URL
      |
      v
Start FastAPI backend
      |
      v
flutter run
      |
      v
Develop / Test
```

---

## License

This project was developed as part of a PFE (Projet de Fin d'Études). Add the appropriate license here if the project is later distributed publicly.