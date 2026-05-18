# Manus AI Clone

A faithful Flutter recreation of the **Manus AI** agent mobile app, featuring real-time streaming chat powered by the Google Gemini API, full conversation management, and a polished dark-first UI.

---

## Screenshots

> Place your screenshots in a `screenshots/` folder and update paths below.

| Home | Chat | More |
|------|------|------|
| ![Home](screenshots/home.png) | ![Chat](screenshots/chat.png) | ![More](screenshots/more.png) |

---

## Features

### Core
- **Real-time streaming chat** — responses stream token-by-token via Gemini's Server-Sent Events (SSE) API
- **Conversation history** — all chats persisted locally with Hive; survives app restarts
- **Auto-generated titles** — Gemini generates a short title from the first user message
- **Message management** — edit sent messages, regenerate the last AI response, swipe-to-delete conversations, rename via long-press context menu
- **Stop generation** — cancel an in-flight stream at any time

### UI / UX
- **Dark-first design** with system / light / dark theme switching
- **Model picker** — choose between Manus 1.6 Max (Pro), Manus 1.6 (Pro), and Manus 1.6 Lite
- **Get Started cards** — contextual suggestion chips on a new chat (develop apps, analyze data, write content, etc.)
- **Jump to Latest pill** — appears when scrolled away during streaming
- **Search** — animated inline search bar that filters conversations by title and preview
- **Filter tabs** — All · Agent · Scheduled · Favorites
- **Markdown rendering** — AI responses rendered as rich markdown (code blocks, bold, lists, etc.)
- **Streaming cursor** — animated blinking cursor while the assistant is typing
- **Haptic feedback** throughout the interaction model
- Portrait-only orientation lock

### Profile & Settings (More screen)
- Plan card (Free / Upgrade) with credit balance display (300 ✦)
- Appearance sheet — System / Light / Dark
- Data Controls — API key management, Improve Manus toggle, Export conversations, Clear history
- Knowledge — placeholder for file uploads giving Manus persistent context
- Connectors — GitHub, Gmail, Notion, Slack, Google Drive (UI ready, coming soon)
- Integrations, Mail Manus, Cloud Browser, Skills — coming-soon placeholders
- Help & Support and About sheets (version, Privacy Policy, Terms of Service)

### Authentication
- Welcome / onboarding flow for first-time users
- Gemini API key input with secure local storage

---

## Tech Stack

| Concern | Package |
|---------|---------|
| Framework | Flutter 3.x / Dart 3.x |
| State management | `flutter_riverpod ^2.5.1` |
| Navigation | `go_router ^14.2.7` |
| Networking / SSE | `dio ^5.4.3` |
| Local storage | `hive ^2.2.3` + `hive_flutter ^1.1.0` |
| Animations | `flutter_animate ^4.5.0` |
| Markdown | `flutter_markdown ^0.7.3` |
| Fonts | `google_fonts ^6.2.1` (Playfair Display) |
| Image caching | `cached_network_image ^3.3.1` |
| Logging | `logger ^2.3.0` |

---

## Project Structure

```
lib/
├── core/
│   ├── constants/        # AppConstants (API URLs, model name, timeouts)
│   ├── errors/           # AppException hierarchy
│   ├── extensions/       # String, context, date extension methods
│   └── utils/            # AppLogger, HapticService
├── data/
│   ├── models/           # ConversationModel, MessageModel (Hive adapters)
│   ├── repositories/     # ChatRepository
│   └── services/         # GeminiService (streaming SSE), StorageService
├── presentation/
│   ├── providers/        # ChatProvider, SettingsProvider, ThemeProvider
│   ├── screens/
│   │   ├── auth/         # WelcomeScreen, ApiKeyScreen
│   │   ├── home/         # HomeScreen, ManusChatScreen
│   │   ├── more/         # MoreScreen, AccountScreen
│   │   ├── onboarding/   # OnboardingScreen
│   │   ├── settings/     # SettingsScreen
│   │   ├── splash/       # SplashScreen
│   │   └── upgrade/      # UpgradeScreen
│   └── widgets/
│       ├── chat/         # MessageBubble, ManusComposer, MarkdownRenderer,
│       │                 #   SuggestionChips, StreamingCursor
│       ├── common/       # AnimatedButton
│       └── drawer/       # HistoryDrawer
├── routing/
│   ├── app_router.dart   # GoRouter configuration
│   └── routes.dart       # Route name constants
├── theme/
│   ├── app_colors.dart
│   ├── app_theme.dart    # Light + dark ThemeData
│   ├── app_typography.dart
│   └── theme_extensions.dart
└── main.dart             # Hive init, orientation lock, ProviderScope
```

---

## Getting Started

### Prerequisites

- Flutter SDK `^3.11.4` ([install guide](https://docs.flutter.dev/get-started/install))
- A **Google Gemini API key** — get one free at [Google AI Studio](https://aistudio.google.com/)

### Run

```bash
# Install dependencies
flutter pub get

# Run on a connected device / emulator
flutter run

# Build release APK
flutter build apk --release

# Build release App Bundle (recommended for Play Store)
flutter build appbundle --release
```

### API Key Setup

On first launch, go through the onboarding flow and enter your Gemini API key when prompted. The key is stored locally on-device via Hive and is never sent anywhere except Google's Gemini endpoint.

You can update the key later via **More → Data Controls → API Key Settings**.

---

## Architecture

The app follows a **layered architecture**:

```
UI (Screens & Widgets)
        ↓
Providers (Riverpod — ChatProvider, ThemeProvider, SettingsProvider)
        ↓
Repositories (ChatRepository — orchestrates service calls & Hive persistence)
        ↓
Services (GeminiService — SSE streaming, StorageService — Hive R/W)
        ↓
Models (ConversationModel, MessageModel — Hive-serializable)
```

`GeminiService` uses Dio's `ResponseType.stream` to consume the SSE stream from the `streamGenerateContent` endpoint and yields text deltas one chunk at a time. `ChatProvider` accumulates those deltas into the message buffer and notifies the UI incrementally, giving a smooth real-time feel.

---

## Data Models

### `MessageModel`
| Field | Type | Notes |
|-------|------|-------|
| `id` | String | Unique identifier |
| `role` | MessageRole | `user` / `assistant` / `system` |
| `content` | String | Raw text or markdown |
| `createdAt` | DateTime | Timestamp |
| `hasError` | bool | Set when streaming fails |

### `ConversationModel`
| Field | Type | Notes |
|-------|------|-------|
| `id` | String | Microsecond timestamp string |
| `title` | String | Auto-generated by Gemini (4-6 words) |
| `preview` | String | Truncated last message text |
| `messages` | List\<MessageModel\> | Full message history |
| `updatedAt` | DateTime | Last activity timestamp |

---

## Configuration

Key constants live in `lib/core/constants/app_constants.dart`:

| Constant | Default | Description |
|----------|---------|-------------|
| `geminiBaseUrl` | `https://generativelanguage.googleapis.com/v1beta` | Gemini REST base URL |
| `geminiModel` | `gemini-2.0-flash` | Model used for chat and title generation |
| `maxTokens` | `8192` | Max output tokens per response |
| `streamTimeout` | 60 s | Dio receive timeout for SSE streams |

---

## Release Artifacts

After `flutter build apk --release` the APK is at:
```
build/app/outputs/flutter-apk/app-release.apk
```

After `flutter build appbundle --release` the bundle is at:
```
build/app/outputs/bundle/release/app-release.aab
```

To sign the release build, create a `key.properties` file and configure `android/app/build.gradle` per the [Flutter deployment docs](https://docs.flutter.dev/deployment/android).

---

## Roadmap

- [ ] Scheduled tasks (UI shell exists)
- [ ] Favorites / pin conversations
- [ ] Connector integrations (GitHub, Gmail, Notion, Slack, Google Drive)
- [ ] Mail Manus feature
- [ ] Cloud Browser
- [ ] File upload for Knowledge base
- [ ] Export conversations to file
- [ ] Clear conversation history (wired to Hive)
- [ ] Account management (profile edit, avatar upload)
- [ ] Push notifications

---

## License

This project is a UI/UX study and educational clone. It is not affiliated with or endorsed by Manus AI. Use for personal and learning purposes only.
