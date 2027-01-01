# Polliva — Interactive Community Polling & Decision App

## Application Details

| Field | Value |
| :--- | :--- |
| **Application Name** | **Polliva** |
| **Application ID** | `com.example.rainwater_calculator` |
| **Package Name** | `rainwater_calculator` |
| **Platform** | Android (minSdk 23, Java 17) & Web |
| **Version** | `1.0.0+1` |
| **Source Directory** | `Source-Code/` |
| **APK Output** | `apk/Polliva.apk` (also published via GitHub Actions `latest-apk` release) |

---

## Description

**Polliva** is a modern, purple-blue-violet-and-white Android mobile application for creating, discovering, and participating in real-time polls and community decisions.

It combines live voting, animated Donut/Bar charts, a custom semicircular **Consensus Meter**, **Estimated Voting Trends**, **AI Poll Assistant**, **Tamil-to-English Voice Poll Creation**, **Anonymous Voting**, **Duplicate Vote Verification**, **Global Opinion Map**, **Community Decision Board**, **Community Trust Score**, **Gamification & Leaderboards**, **Notifications**, **Multilingual & Accessibility Controls**, and an **Admin Dashboard**.

---

## Tech Stack Used

| Layer | Technology / Package |
| :--- | :--- |
| **Framework** | Flutter (Material 3) & Dart (`^3.14.3`) |
| **UI & Charts** | `CustomPainter` Donut/Bar charts, Consensus Gauge, Interactive Vector Map |
| **State Management** | `ChangeNotifier` (`PollStore`, `AuthStore`, `DecisionBoardStore`, `NotificationStore`, `SettingsStore`, `AdminStore`) |
| **Backend & Database** | `firebase_core: ^3.10.1`, `cloud_firestore: ^5.6.2`, `shared_preferences: ^2.5.3` |
| **Maps & Location** | `google_maps_flutter: ^2.10.0`, `FirestoreLocationService` (Haversine distance) |
| **Voice & AI** | `speech_to_text: ^7.0.0`, `VoicePollService` (Tamil → English), `AiPollAssistant` |
| **Security** | Salted iterated SHA-256 (`SecurityUtils`), 6-digit OTP, `VoteVerificationService` |
| **CI/CD** | GitHub Actions ([.github/workflows/build-apk.yml](.github/workflows/build-apk.yml)) |

---

## End Users

- **Voters & Community Members:** Vote publicly or anonymously, explore trending and local polls, view live charts & consensus, and discuss results.
- **Poll Creators & Organizers:** Launch polls with option images, deadlines, custom categories, AI suggestions, or Tamil/English voice commands.
- **Local & Civic Communities:** Explore location-based polls on the Global Opinion Map and vote on local problems, facilities, events, and improvements on the Community Decision Board.
- **Moderators & Admins:** Manage users, review reported polls, moderate discussions, manage categories, and monitor app activity.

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
