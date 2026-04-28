# 🌍 Nexora — Hyperlocal Social Community App

> **Where Communities Come Alive** — A full-featured Flutter + Firebase social platform.

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔐 **Auth** | Email/password + Google Sign-In, password reset |
| 📱 **Stories** | 24-hr ephemeral stories row |
| 📰 **Feed** | Real-time posts with images, tags, categories, anonymous mode |
| ❤️ **Interactions** | Like, comment, share, bookmark posts |
| 📅 **Events** | Create/browse/RSVP events with categories, maps, capacity |
| 💬 **Chat** | Real-time 1:1 messaging with read receipts |
| 👤 **Profiles** | Follow/unfollow, avatar upload, bio, stats |
| 🔍 **Search** | Search users by name/username |
| 🔔 **Notifications** | Push notifications via FCM |
| 🛡️ **Security** | Firestore + Storage rules, role-based access |

---

## 🛠 Tech Stack

- **Framework**: Flutter (Dart) — cross-platform iOS + Android
- **Database**: Firebase Firestore (real-time NoSQL)
- **Auth**: Firebase Authentication
- **Storage**: Firebase Storage
- **Notifications**: Firebase Cloud Messaging (FCM)
- **State Management**: Provider
- **Navigation**: GoRouter
- **UI**: DM Sans font, dark navy theme, violet/amber palette

---

## 🚀 Getting Started

### Prerequisites

```bash
flutter --version   # Flutter 3.16+
dart --version      # Dart 3.0+
```

### Step 1 — Clone & Install

```bash
cd nexora
flutter pub get
```

### Step 2 — Firebase Setup

1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create a new project named **"nexora"**
3. Enable these services:
   - **Authentication** → Email/Password + Google Sign-In
   - **Firestore Database** → Start in test mode
   - **Storage** → Default bucket
   - **Cloud Messaging** → For push notifications

4. Install FlutterFire CLI and configure:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates `lib/firebase_options.dart` with your real credentials (replacing the placeholder).

### Step 3 — Deploy Security Rules

```bash
# Install Firebase CLI if needed
npm install -g firebase-tools
firebase login

# Deploy rules
firebase deploy --only firestore:rules
firebase deploy --only storage
```

### Step 4 — Android: Google Sign-In SHA-1

```bash
# Debug keystore SHA-1
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Add the SHA-1 fingerprint to your Firebase Android app in the console.

### Step 5 — Run

```bash
# Android
flutter run

# iOS
cd ios && pod install && cd ..
flutter run -d ios

# Release build
flutter build apk --release         # Android
flutter build ipa --release         # iOS
```

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── theme.dart          # Dark navy + violet + amber theme
│   ├── constants.dart      # App constants, enums
│   └── routes.dart         # GoRouter navigation
├── models/
│   ├── user_model.dart
│   ├── post_model.dart     # Post + Comment models
│   ├── event_model.dart
│   └── message_model.dart  # Message + Chat models
├── services/
│   ├── auth_service.dart   # Firebase Auth
│   ├── firestore_service.dart  # All DB operations
│   └── storage_service.dart    # Image uploads
├── providers/
│   ├── auth_provider.dart
│   ├── post_provider.dart
│   └── event_provider.dart # Event + Chat providers
├── screens/
│   ├── splash_screen.dart
│   ├── auth/               # Login, Register
│   ├── home/               # Bottom nav shell
│   ├── feed/               # Feed + Create Post
│   ├── events/             # Events list, detail, create
│   ├── chat/               # Chat list + conversation
│   ├── profile/            # User profile
│   └── search/             # Search screen
├── widgets/                # Shared components
│   ├── post_card.dart
│   ├── event_card.dart
│   ├── story_row.dart
│   ├── custom_button.dart
│   └── custom_text_field.dart
└── main.dart               # App entry + providers
```

---

## 🗄️ Firestore Collections

```
users/{uid}           → User profiles
posts/{postId}        → Community posts
  └── comments/       → Post comments
events/{eventId}      → Community events
chats/{chatId}        → Chat rooms
  └── messages/       → Messages
notifications/{id}    → Push notifications
```

---

## 🎨 Design System

| Token | Value |
|---|---|
| Primary BG | `#080C14` (deep navy) |
| Surface | `#151C2E` |
| Accent Violet | `#7C3AED` |
| Accent Amber | `#F59E0B` |
| Accent Pink | `#EC4899` |
| Font | DM Sans (Google Fonts) |

---

## 📝 Environment Checklist

- [ ] Firebase project created
- [ ] `flutterfire configure` run (real `firebase_options.dart`)
- [ ] Google Sign-In SHA-1 added for Android
- [ ] Firestore rules deployed
- [ ] Storage rules deployed
- [ ] iOS: `GoogleService-Info.plist` in `ios/Runner/`
- [ ] Android: `google-services.json` in `android/app/`

---

**Built with Flutter 💙 + Firebase 🔥**
