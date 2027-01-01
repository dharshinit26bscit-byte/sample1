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
flowchart TD
    A["App Launch (main.dart)"] --> B["Initialize Firebase & Stores"]
    B --> C["Animated SplashScreen"]
    C --> D{"Authenticated?"}

    D -- No --> E["LoginScreen / RegisterScreen (Email, Phone, Google)"]
    E --> F["OtpVerificationScreen (6-digit OTP)"]
    F --> G["PollivaApp Home Shell"]
    D -- Yes --> G

    G --> T1["Home (DashboardScreen): Featured, Trending, Recommended, Feed"]
    G --> T2["Explore (ExploreScreen): Trending Filters, Consensus Pulse"]
    G --> T3["Map (OpinionMapScreen): Interactive Vector Map & Markers"]
    G --> T4["Create (CreatePollScreen): Images, AI Assistant, Voice (Tamil->EN)"]
    G --> T5["Profile (ProfileScreen): Trust Score, Achievements, Settings, Admin"]

    T1 --> S1["PollStore & VoteVerificationService"]
    T2 --> S1
    T3 --> S1
    T4 --> S1
    T5 --> S2["AuthStore, SettingsStore, AdminStore"]

    S1 --> DB["PollivaBackendService (Cloud Firestore + SharedPreferences)"]
    S2 --> DB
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
