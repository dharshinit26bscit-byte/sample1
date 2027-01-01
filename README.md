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
flowchart TD
    A["App Launch (main.dart)"] --> B["Initialize Firebase & Stores"]
    B --> C["Animated SplashScreen"]
    C --> D{"Authenticated?"}

    D -- No --> E["LoginScreen / RegisterScreen (Email, Phone, Google)"]
    E --> F["OtpVerificationScreen (6-digit OTP)"]
    F --> G["PollivaApp Home Shell"]
    D -- Yes --> G

    G --> T1["Home: Featured, Trending, Recommended, Live Feed"]
    G --> T2["Explore: Trending Polls, Consensus Pulse, Compare"]
    G --> T3["Map: Global Opinion Map & Nearby Polls"]
    G --> T4["Create: Option Images, AI Assistant, Voice (Tamil->EN)"]
    G --> T5["Profile: Trust Score, Achievements, Settings, Admin"]

    T1 --> S1["PollStore & VoteVerificationService"]
    T2 --> S1
    T3 --> S1
    T4 --> S1
    T5 --> S2["AuthStore, SettingsStore, AdminStore"]

    S1 --> DB["PollivaBackendService (Cloud Firestore + SharedPreferences)"]
    S2 --> DB
```
