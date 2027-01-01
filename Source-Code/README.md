# Polliva — Interactive Community Polling & Decision App

## Application Details

| Field | Value |
| :--- | :--- |
| **Application Name** | **Polliva** |
| **Application ID** | `com.example.rainwater_calculator` |
| **Package Name** | `rainwater_calculator` |
| **Platform** | Android (minSdk 23, Java 17) & Web |
| **Version** | `1.0.0+1` |

---

## Description

**Polliva** is a modern, purple-blue-violet-and-white Android mobile application for creating, discovering, and participating in real-time polls and community decisions.

Key capabilities include:
- **Animated Splash & Secure Auth:** Gradient splash screen, registration, any-email login with salted SHA-256 hashing, Google sign-in, Phone OTP, and 6-digit OTP verification.
- **Rich Poll Creation & AI/Voice Tools:** Question, description, multiple option images, custom categories, live countdown deadlines with auto-close, **AI Poll Assistant**, and **Voice Poll Studio** (including Tamil-to-English speech translation).
- **Live Analytics & Consensus:** Animated percentage bars, colourful Donut & Bar charts, real-time vote updates, **Consensus Meter** (Shannon entropy agreement index), **Estimated Voting Trends** (distinct from actuals), and **Multi-Poll Comparison**.
- **Community & Location Discovery:** **Global Opinion Map**, **Neighbourhood / City / College / Local Community** discovery, **Community Decision Board**, and threaded **Discussion & Option Sharing**.
- **Trust, Gamification & Accessibility:** **Anonymous Voting**, **Duplicate Vote Guard & Reliability Verification**, **Community Trust Score**, **Badges, Levels, Daily Streaks & Leaderboard**, **Notifications**, **Dark/Light Mode**, **Adjustable Font Size**, **Multilingual UI** (English, தமிழ், हिन्दी, Español), **Voice Assistant**, and **Admin Dashboard**.

---

## Tech Stack Used

| Layer | Technology / Package |
| :--- | :--- |
| **Framework** | Flutter (Material 3) & Dart (`^3.14.3`) |
| **UI & Theme** | Custom `PollivaColors` (`AppTheme` light & dark), `CustomPainter` charts & gauges |
| **State Management** | `ChangeNotifier` stores (`PollStore`, `AuthStore`, `DecisionBoardStore`, `NotificationStore`, `SettingsStore`, `AdminStore`) |
| **Backend & Database** | `firebase_core: ^3.10.1`, `cloud_firestore: ^5.6.2`, `shared_preferences: ^2.5.3` (`PollivaBackendService`) |
| **Maps & Location** | `google_maps_flutter: ^2.10.0`, interactive vector map & Haversine distance (`FirestoreLocationService`) |
| **Voice & Speech** | `speech_to_text: ^7.0.0`, Tamil-to-English translator (`VoicePollService`), `AiPollAssistant` |
| **Security** | Per-user random salt + iterated SHA-256 (`SecurityUtils`), 6-digit OTP, `VoteVerificationService` |
| **CI/CD** | GitHub Actions (`build-apk.yml`) with Java 17 & Flutter stable |

---

## End Users

1. **Community Voters & Everyday Users:** Discover trending, local, or recommended polls, vote publicly or anonymously, view live charts & consensus, and discuss results.
2. **Poll Creators & Organizers:** Create polls with option images, deadlines, custom categories, AI suggestions, or Tamil/English voice commands.
3. **Neighbourhood, City & College Members:** Explore location-based opinions on the Global Opinion Map and vote on local problems, facilities, events, and improvements on the Community Decision Board.
4. **Moderators & Administrators:** Manage users, review reported polls, moderate discussions, manage categories, and monitor application activity in the Admin Dashboard.

---

## Technical Flow Diagram

```mermaid
flowchart LR
    subgraph Entry["1. App Startup & Security"]
        direction TB
        A["main.dart<br/>Firebase + Stores Init"] --> B["Animated<br/>SplashScreen"]
        B --> C{"Authenticated?"}
        C -- No --> D["Login / Register<br/>(Email, Phone, Google)"]
        D --> E["OTP Verification<br/>(6-Digit Code)"]
        E --> F["PollivaApp<br/>5-Tab Shell"]
        C -- Yes --> F
    end

    subgraph Tabs["2. Core App Screens"]
        direction TB
        T1["Home<br/>Feed, Trending, Recommended,<br/>Decision Board, Notifications"]
        T2["Explore<br/>Trending Filters, Consensus Pulse,<br/>Multi-Poll Compare"]
        T3["Map<br/>Global Opinion Map,<br/>Nearby Polls"]
        T4["Create<br/>Option Images, AI Assistant,<br/>Voice Studio (Tamil to EN)"]
        T5["Profile<br/>Trust Score, Achievements,<br/>Theme / Font / Language, Admin"]
    end

    subgraph Services["3. Business Logic & Engines"]
        direction TB
        S1["PollStore &<br/>VoteVerificationService"]
        S2["AiPollAssistant &<br/>VoicePollService"]
        S3["TrustScore, Predictions<br/>& Gamification"]
        S4["AuthStore, SettingsStore<br/>& AdminStore"]
    end

    subgraph Storage["4. Backend & Database"]
        direction TB
        DB1["Cloud Firestore<br/>(polls, users, poll_locations)"]
        DB2["SharedPreferences<br/>(Offline Cache & Auth)"]
    end

    F --> T1 & T2 & T3 & T4 & T5
    T1 & T2 & T3 --> S1
    T4 --> S2
    T1 & T2 & T5 --> S3
    T5 --> S4
    S1 & S4 --> DB1 & DB2
```

---

## Running Locally

```powershell
cd Source-Code
flutter pub get
flutter test
flutter run            # Android device / emulator
flutter build apk --release
```
