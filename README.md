<div align="center">

<br/>

# ✦ TaskFlow

### A premium Flutter Task Management app built for production.

<br/>

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)&nbsp;
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)&nbsp;
[![BLoC](https://img.shields.io/badge/BLoC-State%20Mgmt-7B2FBE?style=flat-square&logo=data:image/png;base64,)](https://bloclibrary.dev)&nbsp;
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

<br/>

</div>

---

## Tech Stack

<div align="center">

<img src="https://skillicons.dev/icons?i=flutter,dart,androidstudio,git,github&theme=dark" />

</div>

<br/>

| Category | Technology | Reason |
|---|---|---|
| **Framework** | Flutter 3.x | Cross-platform, performant, single codebase for Android & iOS |
| **Language** | Dart 3.x | Type-safe, null-safe, compiled AOT for native performance |
| **Architecture** | Clean Architecture | Separation of concerns, testability, feature scalability |
| **State Management** | `flutter_bloc` | Explicit event→state flow, predictable, fully testable |
| **Navigation** | `go_router` | Declarative routing with auth redirect guards |
| **HTTP Client** | `dio` | Interceptors, robust error handling, timeout config |
| **DI** | `get_it` + `injectable` | Lazy singletons, decoupled wiring, mock-friendly |
| **Local Storage** | `shared_preferences` | Auth token + theme preference persistence |
| **Animations** | `flutter_animate` | Declarative micro-animations without boilerplate |
| **Fonts** | Google Fonts (Plus Jakarta Sans) | Premium modern typography |

---

## Setup

### Prerequisites

- Flutter SDK `≥ 3.0.0` — [install guide](https://docs.flutter.dev/get-started/install)
- An Android emulator or physical device (API 21+)

### Run in 3 steps

```sh
# 1 — Install dependencies
flutter pub get

# 2 — Launch the app
flutter run

# 3 — Build release APK (when ready to submit)
flutter build apk --release
```

> **No `build_runner` needed.** The DI config file is pre-generated and committed.

#### Output APK path
```
build/app/outputs/flutter-apk/app-release.apk
```

#### Gradle cache fix (if aapt2.exe error appears)
```sh
# Windows
rd /s /q "%USERPROFILE%\.gradle\caches\8.12\transforms"

# macOS / Linux  
rm -rf ~/.gradle/caches/8.12/transforms
```

---

## Architecture

TaskFlow strictly follows **Clean Architecture** — three layers with a single direction of dependency.

```
╔═══════════════════════════════════════════════╗
║             Presentation Layer                ║
║   Screens  ·  Widgets  ·  BLoC               ║
╠═══════════════════════════════════════════════╣
║               Domain Layer                    ║
║   Entities  ·  Use Cases  ·  Interfaces       ║
║            (Pure Dart — zero deps)            ║
╠═══════════════════════════════════════════════╣
║                Data Layer                     ║
║   Models  ·  Data Sources  ·  Repo Impls      ║
╚═══════════════════════════════════════════════╝

Dependencies flow → inward only. Outer never imports inner.
```

### Why this matters

| Benefit | What it means in practice |
|---|---|
| **Testable** | Domain use cases are pure Dart — unit tested with zero mocking of Flutter |
| **Scalable** | Each feature is self-contained; adding one never breaks another |
| **Swappable** | Replace mock auth with a real server by changing only the Data layer |
| **Readable** | Any engineer can find any piece of logic in under 10 seconds |

### Project Structure

```
lib/
├── core/
│   ├── constants/        → AppColors · AppTextStyles · AppSpacing
│   ├── di/               → get_it + injectable wiring
│   ├── errors/           → Typed Failure sealed classes
│   ├── network/          → DioClient (logging + error interceptors)
│   ├── router/           → AppRouter + auth redirect guard
│   └── theme/            → AppTheme (Material 3) · ThemeBloc
│
└── features/
    ├── auth/
    │   ├── data/         → AuthLocalDataSource · AuthRepositoryImpl
    │   ├── domain/       → UserEntity · AuthRepository · Use Cases
    │   └── presentation/ → AuthBloc · SplashScreen · AuthScreen
    │
    └── tasks/
        ├── data/         → TaskModel · TaskRemoteDataSource · TaskRepositoryImpl
        ├── domain/       → TaskEntity · TaskRepository · Use Cases
        └── presentation/ → TaskBloc · HomeScreen · Detail · Form
```

---

## State Management

### The BLoC Pattern

```
User Action  ──►  Event  ──►  BLoC  ──►  Use Case  ──►  Repository
                                │
                                ▼
                             State  ──►  Widget rebuilds
```

Every state transition is **explicit, named, and traceable**. There are no hidden side-effects.

### Why BLoC — not Riverpod or Provider?

| Criterion | BLoC | Riverpod | Provider | GetX |
|---|:---:|:---:|:---:|:---:|
| Explicit named events | ✅ | ❌ | ❌ | ❌ |
| Enforced unidirectional flow | ✅ | ✅ | ⚠️ | ❌ |
| Easily unit-testable | ✅ | ✅ | ⚠️ | ❌ |
| Debug-friendly state stream | ✅ | ✅ | ❌ | ❌ |
| Zero magic / no code-gen needed | ✅ | ❌ | ✅ | ✅ |

BLoC won because of **explicit events** — every user action has a named class. This makes the code self-documenting and every bug traceable to a single event handler.

### AuthBloc — Event Reference

| Event | Result |
|---|---|
| `CheckAuthEvent` | Reads token from SharedPreferences → `AuthAuthenticated` or `AuthUnauthenticated` |
| `LoginEvent(email, password)` | Validates credentials → `AuthAuthenticated` or `AuthError` |
| `RegisterEvent(name, email, password)` | Creates account → `AuthAuthenticated` or `AuthError` |
| `LogoutEvent` | Clears token → `AuthUnauthenticated` |

### TaskBloc — Event Reference

| Event | Result |
|---|---|
| `LoadTasksEvent` | Fetches 20 tasks from API → `TaskLoaded` |
| `RefreshTasksEvent` | Re-fetches without showing skeleton loader |
| `CreateTaskEvent(task)` | POSTs task, prepends to list, highlights new card |
| `UpdateTaskEvent(task)` | PUTs task, replaces in list |
| `DeleteTaskEvent(id)` | **Optimistic delete** — removes from UI instantly, reverts on API failure |
| `UndoDeleteEvent(task)` | Re-inserts deleted task — triggered by Snackbar "UNDO" |
| `FilterTasksEvent(filter)` | Client-side: All / Pending / In Progress / Completed / Overdue |
| `SortTasksEvent(sort)` | Client-side: Due Date / Title / Status |

---

## API

**Base URL:** `https://jsonplaceholder.typicode.com`

| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/todos?_limit=20` | Fetch task list |
| `GET` | `/todos/:id` | Fetch single task |
| `POST` | `/todos` | Create task |
| `PUT` | `/todos/:id` | Update task |
| `DELETE` | `/todos/:id` | Delete task |

> JSONPlaceholder accepts all requests but is stateless. An **in-memory cache** inside `TaskRemoteDataSource` overlays CRUD operations so changes persist within the session.

### Error Handling

Errors surface as **typed Failure classes** in the domain layer — never raw exceptions in the UI.

```dart
sealed class Failure {
  NetworkFailure    // No internet · timeout
  ServerFailure     // 4xx / 5xx
  AuthFailure       // Invalid credentials
  CacheFailure      // SharedPreferences read/write error
  ValidationFailure // Bad user input
  UnexpectedFailure // Catch-all fallback
}
```

---

## Authentication

| Aspect | Implementation |
|---|---|
| **Method** | Mock — no backend required |
| **Validation** | Valid email format + password ≥ 6 characters |
| **Token** | Fake JWT string stored in `SharedPreferences` |
| **Session** | Persisted across app restarts — auto-login |
| **Auth Guard** | `go_router` redirect: unauthenticated users → `/auth` |

---

## Features at a Glance

| Screen | Signature Detail |
|---|---|
| **Splash** | Morphing logo (circle → rounded square) + mesh gradient |
| **Auth** | Glassmorphism card · 3D Y-axis flip between Login & Register |
| **Home** | Arc progress donuts · staggered card entrance animations |
| **Loading** | Wave shimmer (5 skeleton cards · 100ms stagger each) |
| **Task Card** | Left color status stripe · 3D perspective tilt on touch |
| **Swipe Delete** | Gradient red reveal · undo Snackbar |
| **Filter Bar** | Animated pills — expand on select, collapse on deselect |
| **FAB** | Pulsing ripple ring · collapses to icon on scroll |
| **Create Task** | 3-step wizard: Content → When & How → Live Preview |
| **Time Picker** | Quick-select presets + native clock dial |
| **Task Detail** | Status-matched gradient header · timeline stepper |
| **Dark Mode** | Spin icon toggle · persisted preference |

---

## Dependencies

```yaml
flutter_bloc: ^8.1.4      # BLoC state management
equatable: ^2.0.5         # Value equality for BLoC states
dio: ^5.4.1               # HTTP client with interceptors
get_it: ^7.6.7            # Service locator (DI)
injectable: ^2.3.2        # DI code annotations
go_router: ^13.2.0        # Declarative navigation + auth guard
shared_preferences: ^2.2.2 # Local token + theme storage
shimmer: ^3.0.0           # Skeleton loading effect
flutter_animate: ^4.5.0   # Declarative micro-animations
google_fonts: ^6.2.1      # Plus Jakarta Sans typography
intl: ^0.18.1             # Date & time formatting
uuid: ^4.3.3              # UUID generation for local tasks
```

---

<div align="center">

Made with ❤️ and Flutter

</div>
