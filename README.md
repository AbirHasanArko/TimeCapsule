<div align="center">

<img src="TimeCapsule/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="TimeCapsule App Icon" width="128" height="128" style="border-radius: 28px;" />

# TimeCapsule

**A native SwiftUI digital time-locked memory vault for iOS.**  
*Lock your thoughts today. Unlock your memories tomorrow.*

[![iOS 17+](https://img.shields.io/badge/iOS-17.0%2B-161412?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Swift%205%2F6-D97736?style=for-the-badge&logo=swift&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-C79E47?style=for-the-badge&logo=firebase&logoColor=white)](https://firebase.google.com/)
[![CI Build](https://github.com/AbirHasanArko/TimeCapsule/actions/workflows/ios-build.yml/badge.svg)](https://github.com/AbirHasanArko/TimeCapsule/actions/workflows/ios-build.yml)
[![Medium Article](https://img.shields.io/badge/Medium-Read%20the%20Story-12100E?style=for-the-badge&logo=medium&logoColor=white)](https://medium.com/@abirhasanarko2004/how-i-built-compiled-and-tested-a-native-swiftui-ios-app-on-windows-without-a-mac-534d0562c227)

</div>

---

## Overview

**TimeCapsule** is a minimalist iOS app for writing letters to your future self, recording personal predictions, and sealing photographs until a chosen date arrives. Contents remain strictly unread until their scheduled unlock timestamp, backed by a 1-hour edit/cancel grace window, tactile wax-seal unsealing with Taptic Engine haptics, local unlock notifications, and private Firebase cloud backup.

The project also includes a complete **Zero-Mac CI/CD pipeline**: every push to `main` compiles an unsigned `.ipa` on GitHub Actions (`macos-latest`) that can be signed and installed on a physical iPhone directly from Windows using Sideloadly and a free Apple ID.

---

## Screenshots

<table align="center">
  <tr>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3330.PNG" alt="Vault Hub Dashboard" width="200" /><br />
      <sub><b>Vault Hub (Unopened)</b><br />Live countdowns &amp; grace badges</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3323.PNG" alt="Capsule Creation Studio" width="200" /><br />
      <sub><b>Capsule Creation Studio</b><br />Categories, prompts &amp; letter editor</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3324.PNG" alt="Time Lock &amp; Seal Picker" width="200" /><br />
      <sub><b>Time Lock &amp; Physical Seals</b><br />Duration presets &amp; seal selector</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3327.PNG" alt="Dear Future Me Studio" width="200" /><br />
      <sub><b>Dear Future Me Studio</b><br />Dedicated future-self letter writer</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3326.PNG" alt="Locked Capsule &amp; Grace Window" width="200" /><br />
      <sub><b>Locked Vault &amp; Grace Window</b><br />Live 1-hour edit countdown &amp; timer</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3329.PNG" alt="Lock Screen Unlock Notification" width="200" /><br />
      <sub><b>iOS Unlock Notification</b><br />Scheduled local alert at unlock time</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3331.PNG" alt="Ready to Unseal Detail" width="200" /><br />
      <sub><b>Ready to Unseal</b><br />Ceremony trigger on unlock arrival</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3332.PNG" alt="Tactile Unsealing Ceremony" width="200" /><br />
      <sub><b>Tactile Unsealing Ceremony</b><br />1.5s press-and-hold with haptics</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3333.PNG" alt="Unsealed Memory Reveal" width="200" /><br />
      <sub><b>Unsealed Memory Reveal</b><br />Date comparison, photo &amp; serif letter</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3335.PNG" alt="Vault Archive" width="200" /><br />
      <sub><b>Vault Archive</b><br />Permanently unsealed memories</sub>
    </td>
    <td align="center" width="25%">
      <img src="screenshots/IMG_3328.PNG" alt="About TimeCapsule" width="200" /><br />
      <sub><b>About TimeCapsule</b><br />Version metadata &amp; core pillars</sub>
    </td>
    <td align="center" width="25%"></td>
  </tr>
</table>

---

## Core Features

### 1. Production Firebase Authentication
- Full Email & Password sign-in and account registration powered by `FirebaseAuth`.
- Password confirmation on account creation, **Forgot Password?** email reset flow, and human-readable error feedback for invalid credentials, duplicate accounts, and network failures.
- Persistent iOS Keychain sessions via `Auth.auth().addStateDidChangeListener`, with complete local state and notification cleanup when signing out or switching accounts.

### 2. Capsule Creation Studio & Future Self Letters
- **Category & Prompt Engine:** Bundled JSON seed data (`categories.json` & `prompts.json`) loaded via `PromptService` provides curated categories (*Letter to Future Self*, *Bold Predictions*, *Quiet Reflection*, *Gratitude*) and an interactive inspirational prompt carousel.
- **Dedicated "Dear Future Me" Studio:** A focused parchment-styled letter writer (`FutureSelfLetterView`) tailored specifically for writing to your future self.
- **Horizontal Time Lock Slider:** Single-line scrollable duration presets (`1 Month`, `6 Months`, `1 Year`, `5 Years`, `Custom`) with an exact unlock date & time picker and live target readout.
- **Physical Seal Metaphors:** Choose between **Crimson Wax Seal**, **Chrono Vault**, or **Parchment Fold** for each capsule.

### 3. Ironclad Time Lock & 1-Hour Grace Window CRUD Rules
TimeCapsule enforces deliberate CRUD rules to protect the integrity of time-locked memories:

| Operation | Locked (0–60 min after sealing) | Locked (> 60 min after sealing) | Ready to Open / Unsealed |
| :--- | :---: | :---: | :---: |
| **Create** | Allowed | Allowed | Allowed |
| **Read Body & Photo** | Strictly Hidden | Strictly Hidden | Unlocked after Ceremony |
| **Update (Edit)** | Allowed (live countdown badge) | Permanently Locked | Locked (historical record) |
| **Delete** | Allowed (cancel mistake) | Blocked until unlocked | Allowed (archive cleanup) |

- Live countdown timers use strict `.monospacedDigit()` typography (`DD : HH : MM : SS`) to prevent horizontal text jitter.

### 4. Tactile Unsealing Ceremony
- When a capsule's unlock date arrives, its status transitions automatically to **Ready to Open**.
- Tapping **Begin Unsealing Ceremony** opens a full-screen ritual (`UnsealingCeremonyView`): press and hold the physical wax seal for 1.5 seconds as a radial progress arc fills and the iPhone Taptic Engine pulses.
- Breaking the seal triggers a spring reveal animation displaying the original seal date, opening date, photograph, and letter in editorial serif typography—then permanently moves the capsule into **Archive** and **Memory Timeline**.

### 5. Vault Hub, Archive & Chronological Memory Timeline
- **Filtered Vault (`DashboardView`):** Clean separation between **Unopened** (*Ready to Open* + *Locked*), **Ready to Open**, **Locked**, and **Archive**, plus live search across titles and notes.
- **Memory Timeline (`TimelineView`):** A vertical chronological rail of all unsealed memories showing how long each capsule remained sealed (e.g., *"Sealed for 6 months"*).

### 6. Private Cloud Firestore Backup & Adaptive `< 1 MB` Photo Shrinker
- **Cloud Firestore Sync (`FirestoreCapsuleService`):** Every capsule is backed up to Cloud Firestore with offline persistence enabled and index-free `userId` queries.
- **Adaptive Photo Compressor (`ImageCompressor`):** Automatically normalizes EXIF orientation via `UIGraphicsImageRenderer`, caps dimensions to `1440px`, and steps JPEG compression (with a geometric fallback loop) so even 24–48 MP iPhone 16 photos fit safely under `700 KB`—staying comfortably beneath Firestore's `1 MiB` document limit on the free Spark tier.
- **Database-Level Security:** Production [`firestore.rules`](firestore.rules) strictly isolate every document to its authenticated owner (`request.auth.uid == resource.data.userId`).

### 7. Local Unlock Notifications & Cross-Device Reconciliation
- `NotificationManager` schedules native iOS `UserNotifications` for every capsule's exact `unlockDate`, presenting banners and sounds even while the app is in the foreground.
- Editing or deleting a capsule updates or cancels its pending notification automatically.
- Signing in on a new device or fresh install reconciles and re-schedules local notifications for all future unopened capsules fetched from Firestore.

### 8. Editorial About Page
- Accessible from both the Dashboard account menu and the Login screen (`AboutView`), displaying app philosophy, dynamic version/build metadata, and creator contact cards with one-tap Mail launch, clipboard copy feedback, and GitHub link.

---

## Architecture

TimeCapsule follows a clean **MVVM + Protocol-Oriented Services** architecture with strict `@MainActor` isolation for ViewModels and Swift Concurrency (`async/await`, `actor`) for storage and media services.

```mermaid
flowchart TD
    UI["SwiftUI Views\n(Dashboard, Create, Ceremony, Timeline, About)"]
    VM["@MainActor ViewModels\n(AuthViewModel, DashboardViewModel, CreateCapsuleViewModel)"]
    AUTH["FirebaseAuthService\n(AuthServiceProtocol)"]
    DB["FirestoreCapsuleService\n(CapsuleRepositoryProtocol)"]
    IMG["ImageCompressor\n(<= 700 KB Adaptive Shrinker)"]
    NOTIF["NotificationManager\n(UserNotifications)"]
    SEED["PromptService\n(categories.json & prompts.json)"]

    UI --> VM
    VM --> AUTH
    VM --> DB
    VM --> IMG
    VM --> NOTIF
    VM --> SEED
```

### Project Structure

```text
TimeCapsule/
├── App/
│   ├── TimeCapsuleApp.swift          # App entry, FirebaseApp.configure(), notification delegate
│   └── ContentView.swift             # Root Auth <-> Dashboard router & sign-out cleanup
├── Design/
│   ├── Theme.swift                   # Adaptive palette, editorial serif + monospaced tokens, curves
│   └── HapticFeedback.swift          # Taptic Engine feedback wrapper
├── Models/
│   ├── Capsule.swift                 # Core model, 1-hour grace window & read/edit/delete guards
│   ├── CapsuleCategory.swift         # Seeded category definitions
│   ├── InspirationalPrompt.swift     # Seeded writing prompts
│   └── TimeLockStatus.swift          # Locked / ReadyToOpen / Opened state & countdown math
├── Services/
│   ├── Auth/                         # AuthServiceProtocol, FirebaseAuthService, MockAuthService
│   ├── Storage/                      # CapsuleRepositoryProtocol, FirestoreCapsuleService, MockCapsuleRepository
│   ├── Media/                        # ImageCompressor (<= 700 KB), FirebaseStorageService
│   ├── Notification/                 # NotificationManager (scheduling & cross-device reconcile)
│   └── Seed/                         # PromptService (bundled JSON loader)
├── ViewModels/
│   ├── AuthViewModel.swift           # Production Firebase Auth state & password reset
│   ├── DashboardViewModel.swift      # Live 1Hz timer, vault filters, CRUD & archive sync
│   └── CreateCapsuleViewModel.swift  # Form state, prompt injection, photo shrinking & sealing
├── Views/
│   ├── Auth/                         # LoginView, RegisterView
│   ├── Dashboard/                    # DashboardView, CapsuleCardView, CountdownBadgeView
│   ├── Create/                       # CreateCapsuleView, EditCapsuleView, FutureSelfLetterView
│   ├── Ceremony/                     # CapsuleDetailView, UnsealingCeremonyView
│   ├── Timeline/                     # TimelineView, TimelineItemView
│   ├── About/                        # AboutView
│   └── Components/                   # TactileButton
└── Resources/
    ├── Assets.xcassets/              # 1024x1024 AppIcon (crimson wax seal + gold hourglass)
    ├── SeedData/                     # categories.json, prompts.json
    └── GoogleService-Info.plist.example # Firebase iOS config template (actual plist gitignored)
```

### Key Code Locations

| Feature | Primary Files |
| :--- | :--- |
| **Firebase Auth & Session Sync** | [`FirebaseAuthService.swift`](TimeCapsule/Services/Auth/FirebaseAuthService.swift), [`AuthViewModel.swift`](TimeCapsule/ViewModels/AuthViewModel.swift), [`LoginView.swift`](TimeCapsule/Views/Auth/LoginView.swift), [`RegisterView.swift`](TimeCapsule/Views/Auth/RegisterView.swift) |
| **Cloud Firestore CRUD & Rules** | [`FirestoreCapsuleService.swift`](TimeCapsule/Services/Storage/FirestoreCapsuleService.swift), [`firestore.rules`](firestore.rules) |
| **Adaptive `< 700 KB` Photo Shrinker** | [`ImageCompressor.swift`](TimeCapsule/Services/Media/ImageCompressor.swift) |
| **Photo Gallery (`PhotosPicker`)** | [`CreateCapsuleView.swift`](TimeCapsule/Views/Create/CreateCapsuleView.swift), [`FutureSelfLetterView.swift`](TimeCapsule/Views/Create/FutureSelfLetterView.swift), [`EditCapsuleView.swift`](TimeCapsule/Views/Create/EditCapsuleView.swift) |
| **1-Hour Grace Window & Long-Press CRUD** | [`Capsule.swift`](TimeCapsule/Models/Capsule.swift), [`DashboardView.swift`](TimeCapsule/Views/Dashboard/DashboardView.swift), [`CapsuleDetailView.swift`](TimeCapsule/Views/Ceremony/CapsuleDetailView.swift) |
| **Tactile Unsealing Ceremony & Haptics** | [`UnsealingCeremonyView.swift`](TimeCapsule/Views/Ceremony/UnsealingCeremonyView.swift), [`HapticFeedback.swift`](TimeCapsule/Design/HapticFeedback.swift), [`TactileButton.swift`](TimeCapsule/Views/Components/TactileButton.swift) |
| **Local Unlock Notifications** | [`NotificationManager.swift`](TimeCapsule/Services/Notification/NotificationManager.swift), [`TimeCapsuleApp.swift`](TimeCapsule/App/TimeCapsuleApp.swift) |
| **Design System & Typography** | [`Theme.swift`](TimeCapsule/Design/Theme.swift) |

### Design System & Testing
- **Adaptive Palette ([`Theme.swift`](TimeCapsule/Design/Theme.swift)):** Warm parchment light mode & obsidian dark mode (`#0F0F12`) paired with terracotta (`#D97736`), antique gold (`#C79E47`), crimson wax (`#B83833`), and emerald (`#2E9E69`) accents.
- **Typography:** Editorial serif (`Font.system(..., design: .serif)`) for titles and letters, system sans for controls, and `.monospacedDigit()` for jitter-free countdowns.
- **Unit Tests ([`TimeCapsuleTests.swift`](TimeCapsuleTests/TimeCapsuleTests.swift)):** Swift Testing suite verifying time-lock transitions, countdown breakdown math, 1-hour grace window guards, JSON seed loading, and `signUp -> signOut -> signIn` password verification.

---

## Zero-Mac Build & iPhone Testing Pipeline

![The Zero-Mac iOS Development Pipeline](docs/assets/zero-mac-pipeline.jpg)

You can compile and run **TimeCapsule** on a physical iPhone directly from **Windows** without owning a Mac or paying for an Apple Developer membership (read the full step-by-step walkthrough on [Medium](https://medium.com/@abirhasanarko2004/how-i-built-compiled-and-tested-a-native-swiftui-ios-app-on-windows-without-a-mac-534d0562c227)):

1. **Automated Cloud Compilation (`.github/workflows/ios-build.yml`):**
   - Runs on GitHub's free `macos-latest` runner.
   - Caches Swift Package Manager dependencies (`firebase-ios-sdk`) in `build/SourcePackages`.
   - Compiles an unsigned device build (`CODE_SIGNING_ALLOWED=NO`) for `generic/platform=iOS` and packages `Payload/TimeCapsule.app` into `TimeCapsule.ipa`.
2. **Free Sideloading on iPhone:**
   - Download the **`TimeCapsule-iOS-App`** artifact from the latest [GitHub Actions run](https://github.com/AbirHasanArko/TimeCapsule/actions) and unzip `TimeCapsule.ipa`.
   - Connect your iPhone via USB-C and drag `TimeCapsule.ipa` into **[Sideloadly](https://sideloadly.io)** using your free Apple ID (7-day auto-refreshing personal certificate).
   - Enable **Developer Mode** under *Settings → Privacy & Security* and trust your profile under *Settings → General → VPN & Device Management*.

---

## Building Locally on macOS (Xcode)

1. Clone the repository:
   ```bash
   git clone https://github.com/AbirHasanArko/TimeCapsule.git
   cd TimeCapsule
   ```
2. Open `TimeCapsule.xcodeproj` in **Xcode 16+**.
3. Wait for Swift Package Manager to resolve `firebase-ios-sdk` (`FirebaseCore`, `FirebaseAuth`, `FirebaseFirestore`, `FirebaseStorage`).
4. Replace `TimeCapsule/Resources/GoogleService-Info.plist` with your own Firebase iOS app configuration (Bundle ID: `com.timecapsule.app`), enable **Email/Password Auth** and **Cloud Firestore**, and publish [`firestore.rules`](firestore.rules) in the Firebase Console.
5. Select an iOS Simulator or physical iPhone and press **⌘R** to build and run.

---

## Author

**Abir Hasan Arko**  
- Email: [abirhasanarko2004@gmail.com](mailto:abirhasanarko2004@gmail.com)  
- GitHub: [github.com/AbirHasanArko](https://github.com/AbirHasanArko)
