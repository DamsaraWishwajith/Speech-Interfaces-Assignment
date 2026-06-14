<div align="center">

<img src="assets/icons/mind.png" alt="MindEase VUI Logo" width="120" height="120" style="border-radius: 24px;"/>

# MindEase VUI

**A Voice-First Mental Health & Wellbeing Companion**

*Designed for young adults aged 18–30*

[![Flutter](https://img.shields.io/badge/Flutter-3.5+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5+-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-brightgreen)](https://flutter.dev)
[![License](https://img.shields.io/badge/License-MIT-blue)](LICENSE)
[![SQLite](https://img.shields.io/badge/Database-SQLite-003B57?logo=sqlite&logoColor=white)](https://pub.dev/packages/sqflite)

</div>

---

## � Team Members

| ID | Name |
|---|---|
| CT/2020/004 | MALARAVAN T. |
| CT/2020/006 | HETTIARACHCHI L.C. |
| CT/2020/010 | RATHNAYAKA R.M.D.W. |
| CT/2020/044 | BANDARA A.M.G.G.P.R. |
| CT/2020/074 | JAYASUNDARA W.R. |

---

## �📋 Table of Contents

- [Overview](#-overview)
- [Key Features](#-key-features)
- [App Screens](#-app-screens)
- [Architecture](#-architecture)
- [Tech Stack](#-tech-stack)
- [Database Schema](#-database-schema)
- [How Voice Response Works](#-how-voice-response-works)
- [Emotion Detection System](#-emotion-detection-system)
- [Getting Started](#-getting-started)
- [Project Structure](#-project-structure)
- [Design System](#-design-system)
- [Permissions](#-permissions)
- [Disclaimer](#-disclaimer)

---

## 🧠 Overview

**MindEase VUI** is a cross-platform Flutter mobile application that provides mental health support through a **Voice User Interface (VUI)**. Users can speak naturally to the assistant, which detects their emotional state using keyword analysis and responds with pre-curated therapeutic guidance — fully **offline**, with **no AI API** required.

The app supports mood tracking, journaling with voice dictation, guided breathing exercises, sleep hygiene tips, and crisis intervention resources — all stored locally using **SQLite**.

---

## ✨ Key Features

| Feature | Description |
|---|---|
| 🎤 **Voice Assistant** | Speak naturally — STT converts voice to text, emotion is detected, TTS responds |
| 🧠 **Emotion Detection** | Rule-based keyword scoring across 5 emotion categories + crisis detection |
| ⚠️ **Crisis Safety System** | Detects self-harm keywords and instantly redirects to emergency resources |
| 😊 **Mood Tracker** | Log mood with emoji + notes; persistent SQLite history with swipe-to-delete |
| 📓 **Voice Journal** | Write or dictate journal entries with live speech preview |
| 🌬️ **Breathing Exercises** | 3 animated guided exercises with phase countdown |
| 🌙 **Sleep Tips** | Evidence-based sleep hygiene content and schedule |
| 🆘 **Emergency Help** | Crisis hotlines, grounding technique, and safety steps |

---

## 📱 App Screens

### 1. Splash Screen
Animated gradient logo with fade-in typography. Initializes voice services before navigation.

### 2. Home Screen
Dashboard with:
- Time-based greeting header
- Quick mood emoji logger (instant SQLite save)
- Feature grid navigation
- Emergency help banner
- Daily wellness affirmation

### 3. 🎤 Voice Assistant *(Main Screen)*
- Animated avatar that pulses while listening
- Real-time sound wave visualizer
- Chat bubble UI with timestamps
- Emotion badge on each assistant response
- Text input fallback
- Auto-redirect to emergency screen on crisis keywords

### 4. Mood Tracker
- 8-option emoji grid (Happy, Sad, Stressed, Calm, Anxious, Angry, Tired, Excited)
- Optional note field
- Color-coded history list
- Swipe-to-delete entries

### 5. Journal
- Full-page bottom sheet editor
- **Voice dictation** with live word preview 🎙️
- Create, edit, delete entries
- Live word count
- Persistent SQLite storage

### 6. Breathing Exercise
Three guided techniques:
- **4-7-8 Breathing** — Anxiety & sleep
- **Box Breathing** — Stress & focus
- **Deep Belly Breathing** — General relaxation

Animated expanding/contracting circle with phase labels and countdown.

### 7. Sleep Tips
- Evening routine guidance
- Sleep hygiene best practices
- What to avoid (red cards)
- Ideal sleep schedule timeline

### 8. Emergency Help
- Prominent crisis acknowledgement message
- One-tap call buttons for 4 crisis hotlines
- 5-4-3-2-1 Grounding Technique
- Step-by-step safety plan

---

## 🏗️ Architecture

MindEase VUI follows a clean **Provider + Service** architecture:

```
┌─────────────────────────────────────────────────────┐
│                      UI Layer                        │
│              (screens/ + widgets/)                   │
└──────────────────────┬──────────────────────────────┘
                       │ reads/watches
┌──────────────────────▼──────────────────────────────┐
│                  Provider Layer                      │
│     AppProvider | MoodProvider | JournalProvider     │
└──────────┬────────────────────────┬─────────────────┘
           │                        │
┌──────────▼──────────┐  ┌──────────▼──────────────┐
│    Service Layer     │  │      Database Layer      │
│  VoiceService        │  │   DatabaseHelper         │
│  EmotionDetection    │  │   (SQLite singleton)     │
│  Service             │  │                          │
└──────────────────────┘  └──────────────────────────┘
```

**State Management:** Provider (ChangeNotifier)  
**Data Flow:** Unidirectional — Services → Providers → UI  
**Storage:** SQLite via sqflite (local, offline)

---

## 🛠️ Tech Stack

| Layer | Technology | Package |
|---|---|---|
| Framework | Flutter 3.5+ | — |
| Language | Dart 3.5+ | — |
| State Management | Provider | `provider ^6.1.2` |
| Local Database | SQLite | `sqflite ^2.3.3+1` |
| Speech-to-Text | Google On-Device STT | `speech_to_text ^7.0.0` |
| Text-to-Speech | Native TTS Engine | `flutter_tts ^4.2.0` |
| Typography | Google Fonts (Poppins) | `google_fonts ^6.2.1` |
| Date Formatting | ICU | `intl ^0.19.0` |
| Permissions | Android/iOS Runtime | `permission_handler ^11.3.1` |
| URL Handling | Platform URL | `url_launcher ^6.3.1` |
| App Icons | Auto-generated | `flutter_launcher_icons ^0.14.3` |

---

## 🗄️ Database Schema

All data is stored **locally** on the device. No data is ever transmitted externally.

```sql
-- Tracks user mood entries
CREATE TABLE moods (
  id        INTEGER  PRIMARY KEY AUTOINCREMENT,
  mood      TEXT     NOT NULL,       -- e.g., "Happy", "Sad"
  note      TEXT     NOT NULL,       -- optional user note
  dateTime  TEXT     NOT NULL        -- ISO 8601 timestamp
);

-- Stores journal entries
CREATE TABLE journal (
  id        INTEGER  PRIMARY KEY AUTOINCREMENT,
  entry     TEXT     NOT NULL,       -- journal body text
  dateTime  TEXT     NOT NULL        -- ISO 8601 timestamp
);
```

---

## 🔄 How Voice Response Works

The voice pipeline is entirely local — **no AI model, no internet required**:

```
┌─────────────────────────────────────────────────────────────┐
│                                                              │
│   1. User speaks into microphone                            │
│                    ↓                                        │
│   2. speech_to_text converts audio → text string           │
│                    ↓                                        │
│   3. EmotionDetectionService.detect(text)                  │
│       ├─ Checks crisis keywords first (highest priority)   │
│       └─ Scores each emotion via keyword count             │
│                    ↓                                        │
│   4. Highest scoring emotion is selected                    │
│                    ↓                                        │
│   5. Pre-written therapeutic response is returned          │
│                    ↓                                        │
│   6. flutter_tts speaks the response out loud 🔊           │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

**Example:**
```
Input:  "I'm feeling really stressed about my exams"
          ↓
Scores: sad=0 | stressed=2 ✅ | anxious=0 | angry=0 | happy=0
          ↓
Output: "It sounds like you're carrying a lot right now.
         Let's try a 4-7-8 breathing technique together..."
          ↓
TTS reads the response aloud
```

---

## 🧠 Emotion Detection System

### How Scoring Works

```dart
// For each emotion, count matching keywords in the user's input:
_score("i feel stressed about exams", _stressedKeywords)
// → finds "stressed" ✓ and "exam" ✓ → score = 2
```

The emotion with the highest keyword count wins. If all scores are 0, a neutral supportive response is returned.

### Emotion Keyword Map

| Emotion | Keywords (sample) | Response Theme |
|---|---|---|
| 😔 **Sad** | sad, lonely, depressed, hopeless, crying, grief | Validation + journaling prompt |
| 😤 **Stressed** | stress, exam, pressure, overwhelmed, deadline, burned out | Breathing exercise recommendation |
| 😰 **Anxious** | anxious, panic, nervous, worry, fear, uneasy | 5-4-3-2-1 grounding guidance |
| 😠 **Angry** | angry, frustrated, furious, rage, irritated | Deep breathing suggestion |
| 😊 **Happy** | happy, great, amazing, excited, grateful, blessed | Positive reinforcement + journaling |
| 😐 **Neutral** | *(no match)* | Open supportive response |

### 🆘 Crisis Detection (Highest Priority)

The following keywords **always** trigger immediate crisis response regardless of other scores:

```
"suicide"  |  "kill myself"  |  "self harm"  |  "self-harm"
"end my life"  |  "want to die"  |  "hurt myself"
```

**Crisis response actions:**
1. TTS immediately speaks the emergency message
2. App auto-navigates to Emergency Help screen after 2 seconds
3. Emergency screen displays hotlines and grounding technique

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.5.0
- Android device (API 21+) or emulator
- Microphone-enabled device
- USB debugging or wireless ADB enabled

### Installation

```bash
# Step 1: Navigate to project directory
cd path/to/speech_assignment

# Step 2: Install all dependencies
flutter pub get

# Step 3: Run on connected device
flutter run
```

### Build Release APK

```bash
# Debug APK (for testing)
flutter build apk --debug

# Release APK (for distribution)
flutter build apk --release

# Output location:
# build/app/outputs/flutter-apk/app-release.apk
```

### Regenerate App Icons

If you replace `assets/icons/mind.png`:

```bash
dart run flutter_launcher_icons
```

---

## 📁 Project Structure

```
speech_assignment/
├── assets/
│   └── icons/
│       └── mind.png                    # App launcher icon
│
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml         # Permissions declared here
│
├── lib/
│   ├── main.dart                       # Entry point, theme, MultiProvider
│   │
│   ├── models/
│   │   ├── mood_entry.dart             # MoodEntry data model
│   │   └── journal_entry.dart          # JournalEntry data model
│   │
│   ├── db/
│   │   └── database_helper.dart        # SQLite singleton (CRUD)
│   │
│   ├── services/
│   │   ├── emotion_detection_service.dart  # Keyword emotion engine
│   │   └── voice_service.dart              # STT + TTS orchestrator
│   │
│   ├── providers/
│   │   ├── app_provider.dart           # VoiceService lifecycle
│   │   ├── mood_provider.dart          # Mood list state
│   │   └── journal_provider.dart       # Journal list state
│   │
│   └── screens/
│       ├── splash_screen.dart          # Animated launch screen
│       ├── home_screen.dart            # Main dashboard
│       ├── voice_assistant_screen.dart # 🎤 Core VUI feature
│       ├── mood_tracker_screen.dart    # Mood logging + history
│       ├── journal_screen.dart         # Journal with voice dictation
│       ├── breathing_exercise_screen.dart  # Animated breathing guide
│       ├── sleep_tips_screen.dart      # Sleep hygiene content
│       └── emergency_help_screen.dart  # Crisis resources
│
├── pubspec.yaml                        # Dependencies & config
└── README.md                           # This file
```

---

## 🎨 Design System

### Color Palette

| Token | Hex | Usage |
|---|---|---|
| Primary Teal | `#26A69A` | Buttons, icons, highlights |
| Dark Teal | `#0D7377` | Gradient start, headers |
| Indigo | `#5C6BC0` | Journal, secondary actions |
| Alert Red | `#EF5350` | Emergency, crisis, stop |
| Soft Mint | `#F0F7F7` | App background |
| White | `#FFFFFF` | Cards, surfaces |
| Text Dark | `#2D3748` | Primary text |

### Typography

- **Font:** Poppins (Google Fonts)
- **Weights:** 300 (light), 400 (regular), 500 (medium), 600 (semibold), 700 (bold)

### UI Principles

- **Calm aesthetics** — soft gradients, no harsh colors
- **Large touch targets** — minimum 48×48dp for all interactive elements
- **Smooth animations** — pulse, fade, slide, scale transitions
- **Accessible text** — minimum 11sp, high contrast ratios
- **Bottom-safe insets** — keyboard and nav bar aware layouts

---

## 🔐 Permissions

Declared in `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Required for voice input -->
<uses-permission android:name="android.permission.RECORD_AUDIO"/>

<!-- Required for TTS and Google STT engine -->
<uses-permission android:name="android.permission.INTERNET"/>

<!-- Required for emergency call buttons -->
<uses-permission android:name="android.permission.CALL_PHONE"/>
```

> **RECORD_AUDIO** is requested at runtime on first use of the Voice Assistant.

---

## 🔒 Privacy

- ✅ All mood and journal data stored **locally on-device only**
- ✅ No user accounts or registration required
- ✅ No analytics or tracking
- ✅ Voice recognition processed by **on-device** Google/Android STT engine
- ✅ Internet permission is used only by the TTS engine for voice synthesis

---

## ⚠️ Disclaimer

**MindEase VUI is not a substitute for professional mental health care.**

This application is designed as a supportive tool and educational project. It does not provide clinical diagnosis, therapy, or crisis intervention services. If you or someone you know is experiencing a mental health crisis, please contact a licensed mental health professional or emergency services immediately.

**Emergency contacts:**
- 🇺🇸 National Suicide Prevention Lifeline: **988**
- 🌍 International Association for Suicide Prevention: [https://www.iasp.info/resources/Crisis_Centres/](https://www.iasp.info/resources/Crisis_Centres/)

---


## �👨‍💻 Development

**Built with:** Flutter · Dart · SQLite · Provider

**Target Platform:** Android 5.0+ (API 21) · iOS 12+

**Architecture Pattern:** Clean Architecture with Provider state management

---

<div align="center">

*MindEase VUI — Your pocket mental wellness companion* 🧘

**Take one breath at a time.**

</div>
