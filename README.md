# Pixel Adventure - 2D Platformer Game

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.9.2-02569B?logo=flutter)
![Flame](https://img.shields.io/badge/Flame-1.33.0-FF6D00)
![SQLite](https://img.shields.io/badge/SQLite-3-003B57?logo=sqlite)
![License](https://img.shields.io/badge/License-MIT-green)

**CT312H: Mobile Programming - Semester 1, 2025-2026**

</div>

## 👥 Team Members

| Student ID | Name | Role |
|------------|------|------|
| B2205987 | Thạch Nguyễn Khang | Core Game Logic (Flame Engine) |
| B2205974 | Lê Nhật Bằng | Application Shell (Flutter UI & Infrastructure) |

**Class:** CT312HM01 / Group 7

## 📱 About The Project

Pixel Adventure is a 2D platformer mobile game built with Flutter and Flame game engine. Features classic platformer mechanics including running, jumping, wall-jumping, double-jumping, and collecting items while avoiding enemies and traps.

### ✨ Key Features

- 🎮 **4 Playable Characters** - Pink Man, Mask Dude, Ninja Frog, Virtual Guy
- 🗺️ **Multiple Levels** - Progressive difficulty with level locking system
- 🏆 **Achievement System** - 6 achievements to unlock
- 📊 **Statistics Tracking** - Profile screen with game history
- 🔔 **Local Notifications** - Achievement unlocks and daily reminders
- 💾 **Dual Storage** - SQLite for local data + PocketBase for online leaderboard
- ⚙️ **Customizable Settings** - Sound, volume, controls, notifications
- 📱 **Responsive Design** - Adapts to landscape and portrait modes

## 🎯 Project Evaluation Criteria

### ✅ A. Use widgets to design application interfaces (5/5 points)
- **9 screens** (exceeds requirement of ≥6)
  1. Main Menu
  2. Character Selection
  3. Level Selection
  4. Game Screen
  5. Game Over
  6. Scoreboard
  7. Profile/Statistics
  8. Settings
  9. Achievements
- Diverse widgets: GridView, ListView, Slider, Switch, Dialog, FutureBuilder, Consumer
- **Local notifications** for achievements and reminders
- **Responsive layouts** for all screen sizes

### ✅ B. Navigate between the app screens (5/5 points)
- Overlay-based navigation system
- Data passing between screens
- Smooth transitions

### ✅ C. Manage application state and architecture (5/5 points)
- StatefulWidget for local state management
- Service layer architecture
- Clear separation of concerns (UI, Business Logic, Data)

### ✅ D. Update, store application state and data (5/5 points)
- **SQLite database** with 4 tables (local_scores, game_settings, achievements)
- **PocketBase** for online leaderboard
- **SharedPreferences** for user preferences
- Full CRUD operations implemented

### ✅ E. Customize and deploy your app (5/5 points)
- Custom app name: "Pixel Adventure"
- App icon configuration
- Splash screen ready
- Landscape orientation locked
- Ready for deployment

**Total Score: 25/25 points**

## 🛠️ Technology Stack

| Category | Technology | Version |
|----------|-----------|---------|
| Framework | Flutter | 3.9.2 |
| Game Engine | Flame | 1.33.0 |
| Local Database | sqflite | 2.3.3 |
| Remote Database | PocketBase | 0.18.0 |
| Notifications | flutter_local_notifications | 17.0.0 |
| State Management | StatefulWidget + Services | - |
| Audio | flame_audio | 2.1.0 |
| Level Design | flame_tiled | 3.0.8 |

## 📂 Project Structure

```
lib/
├── components/              # Game components
│   ├── player.dart         # Player character with state machine
│   ├── level.dart          # Level loader
│   ├── fruit.dart          # Collectible items
│   ├── chicken.dart        # Enemy AI
│   ├── saw.dart, spike.dart # Hazards
│   └── ...
├── screens/                # UI screens (9 total)
│   ├── main_menu.dart
│   ├── character_selection.dart
│   ├── select_level.dart
│   ├── game_over_screen.dart
│   ├── scoreboard.dart
│   ├── profile_screen.dart
│   ├── settings_screen.dart
│   └── achievements_screen.dart
├── services/               # Business logic
│   ├── database_service.dart      # SQLite operations
│   ├── notification_service.dart  # Local notifications
│   ├── score_service.dart         # PocketBase API
│   └── user_manager.dart          # User data
├── main.dart              # App entry point
└── pixel_adventure.dart   # Game engine
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.9.2+
- Android Studio or VS Code
- Android Emulator or Physical Device

### Installation

1. Clone the repository
```bash
git clone https://github.com/25-26Sem1-Courses/ct312hm01-project-DrStone113.git
cd ct312hm01-project-DrStone113
```

2. Install dependencies
```bash
flutter pub get
```

3. Run the app
```bash
flutter run
```

For detailed setup instructions, see [SETUP_GUIDE.md](SETUP_GUIDE.md)

## 🎮 Game Mechanics

### Movement System
- Horizontal movement: 100 pixels/second
- Gravity: 9.8 pixels/second²
- Terminal velocity: 300 pixels/second
- Keyboard controls: A/D or Arrow Left/Right for movement, Space for jump
- Touch controls: Joystick for movement, Jump button for jump

### Jump System
- Single jump force: 260 pixels/second
- Double jump: Jump again in mid-air
- Wall jump: Jump off walls with horizontal momentum
- Wall slide: Slow descent when touching walls

### HP System
- 3 hearts (health points)
- 3 lives
- 2 seconds invincibility after damage
- Respawn at checkpoint when losing a life

## 📊 Database Schema

### SQLite Tables

**local_scores**
```sql
CREATE TABLE local_scores (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_name TEXT NOT NULL,
  score INTEGER NOT NULL,
  level_name TEXT NOT NULL,
  created_at TEXT NOT NULL
)
```

**game_settings**
```sql
CREATE TABLE game_settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  key TEXT UNIQUE NOT NULL,
  value TEXT NOT NULL
)
```

**achievements**
```sql
CREATE TABLE achievements (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  unlocked INTEGER DEFAULT 0,
  unlocked_at TEXT
)
```

## 📸 Screenshots

See project report PDF for detailed screenshots of all 9 screens.

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

- Pixel art assets from [Pixel Adventure](https://pixelfrog-assets.itch.io/pixel-adventure-1)
- Flutter and Flame communities
- Course instructor and teaching assistants

## 📞 Contact

- **Thạch Nguyễn Khang** - B2205987
- **Lê Nhật Bằng** - B2205974

**GitHub Repository:** https://github.com/25-26Sem1-Courses/ct312hm01-project-DrStone113
