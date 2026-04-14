<div align="center">

# 🎮 Pixel Adventure

**A 2D pixel platformer game built with Flutter & Flame**

> CT312H: Mobile Programming · Semester 1, Academic Year 2025–2026 · Class CT312HM01

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Flame](https://img.shields.io/badge/Flame-1.33.0-orange?logo=flame&logoColor=white)](https://flame-engine.org)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

</div>

---

## Overview

Pixel Adventure is a mobile 2D platformer where players choose a character, navigate through hand-crafted levels, collect fruits, avoid deadly traps, and defeat enemies — all while chasing a perfect 3-star run. Progress is saved locally, scores sync to a remote leaderboard, and achievements reward skilled play.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | [Flutter](https://flutter.dev/) 3.9.2+ |
| Game Engine | [Flame](https://flame-engine.org/) 1.33.0 |
| Map Loading | [Flame Tiled](https://pub.dev/packages/flame_tiled) |
| Audio | [Flame Audio](https://pub.dev/packages/flame_audio) |
| Remote Backend | [PocketBase](https://pocketbase.io/) |
| Local Storage | [sqflite](https://pub.dev/packages/sqflite) (SQLite) |
| Navigation | [GoRouter](https://pub.dev/packages/go_router) |
| Notifications | [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications) |

---

## Features

**Gameplay**
- 4 playable characters — Pink Man, Ninja Frog, Mask Dude, Virtual Guy
- Auto-detected level progression with checkpoint system
- Fruit collection and scoring
- 1–3 star rating per level based on fruits collected and damage taken
- Enemy AI (Chicken), hazards (Spikes, Saws), and health system

**Progression & Meta**
- Achievement system — First Steps, Fruit Collector, Speed Runner
- Local leaderboard stored in SQLite
- Remote score sync via PocketBase
- Level completion notifications

**UX & Settings**
- Mobile controls: Joystick, Jump, Drop, Pause buttons
- Keyboard support for desktop
- Background music and SFX with independent volume control
- Persistent settings (character, sound, controls)

---

## Project Structure

```
Pixel Adventure/
├── lib/
│   ├── main.dart                 # App entry point & initialization
│   ├── pixel_adventure.dart      # Core Flame game class
│   ├── components/               # Game entities: Player, Level, Enemies, Items, HUD
│   ├── screens/                  # UI: MainMenu, LevelSelect, GameOver, Achievements...
│   ├── services/                 # DatabaseService, ScoreService, NotificationService, UserManager
│   └── router/                   # GoRouter configuration
├── assets/
│   ├── audio/                    # SFX (.wav) and background music (.mp3)
│   ├── images/                   # Sprites — characters, terrain, items, enemies, HUD
│   ├── tiles/                    # Tiled map files (.tmx)
│   └── icon/                     # App icon
└── pubspec.yaml
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) >= 3.9.2
- Android emulator / physical device, or iOS simulator

### Install & Run

```bash
flutter pub get
flutter run
```

Target a specific platform:

```bash
flutter run -d android
flutter run -d ios
```

### Build Release APK

```bash
flutter build apk --release
```

---

## Controls

| Action | Mobile | Keyboard |
|---|---|---|
| Move | Joystick (left side) | `←` `→` / `A` `D` |
| Jump | Jump button (right side) | `Space` / `↑` |
| Drop | Drop button | `↓` / `S` |
| Pause | Pause button | `Esc` |

---

## Screens

| Screen | Description |
|---|---|
| Main Menu | Entry point — start game, access settings and profile |
| Character Selection | Choose from 4 playable characters |
| Level Select | Browse levels and view earned star ratings |
| In-Game | Active gameplay with HUD (health bar, fruit counter) |
| Pause Menu | Pause, resume, or return to main menu |
| Level Completed | Score summary, stars earned, and next level |
| Game Over | Retry current level or return to menu |
| Achievements | View locked and unlocked achievements |
| Profile | Personal stats and leaderboard rankings |
| Settings | Sound toggle, volume slider, mobile controls toggle |

---

## References

- [Flutter Documentation](https://docs.flutter.dev/)
- [Flame Engine Documentation](https://docs.flame-engine.org/)
- [Flame Tiled Package](https://pub.dev/packages/flame_tiled)
- [Flame Audio Package](https://pub.dev/packages/flame_audio)
- [PocketBase Documentation](https://pocketbase.io/docs/)
- [sqflite Package](https://pub.dev/packages/sqflite)
- [GoRouter Documentation](https://pub.dev/packages/go_router)
- [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications)
- [Tiled Map Editor](https://www.mapeditor.org/)

---

## Acknowledgements

We would like to sincerely thank:

- Our lecturer and teaching assistants of **CT312H — Mobile Programming** at **Can Tho University** for their guidance, feedback, and support throughout the semester.
- The **Flame Engine** open-source community for building and maintaining an excellent 2D game framework for Flutter.
- The creators of the pixel art assets and audio used in this project.
- Our classmates in class **CT312HM01** for the encouragement and peer discussions.

---

<div align="center">

Made with ❤️ · Can Tho University · 2025

</div>
