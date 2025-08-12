# Tap the Ball 🎮

A modern, beautiful Flutter Android game where players must quickly tap colorful balls before they disappear! Features enhanced gameplay mechanics, stunning visual effects, and a comprehensive achievement system.

## ✨ Features

### 🎯 **Gameplay**
- **Combo System**: Chain successful taps for bonus points
- **Power-up Balls**: Special balls with unique effects
  - ⚡ Power Ball (Yellow) - 5 points + big ball mode
  - ⏱️ Slow Time Ball (Gray) - Slows game speed temporarily  
  - ❤️ Life Ball (Red) - Grants extra lives
- **Progressive Difficulty**: Game speed increases over time
- **Enhanced Scoring**: Combo multipliers for higher scores

### 🎨 **Visual Design**
- Beautiful gradient backgrounds
- Particle effects on tap/miss
- Smooth animations and transitions
- Glowing UI elements
- Floating background animations

### 🏆 **Achievement System**
Unlock achievements by reaching milestones:
- 👑 **Legend** - Score 50+ points
- 🌟 **Master** - Score 25+ points  
- 🔥 **Combo Master** - 10+ combo streak
- ⚡ **Lightning** - 20+ combo streak
- And more!

### 📱 **Technical Features**
- Haptic feedback for immersive gameplay
- Settings persistence
- Memory optimization
- Responsive design
- Cross-platform support (Android, Web, Desktop)

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (^3.8.1 or later)
- Android Studio / VS Code
- Chrome browser (for web testing)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/tap-the-ball.git
cd tap-the-ball
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
# Web (recommended for testing)
flutter run -d chrome

# Android
flutter run

# Build APK
flutter build apk --release
```

## 🎮 How to Play

1. **Start**: Tap "Start Game" on the home screen
2. **Tap Fast**: When a ball appears, tap it within the time limit
3. **Build Combos**: Chain successful taps for bonus points
4. **Collect Power-ups**: Look for special colored balls
5. **Survive**: Don't let your lives reach zero!

### Power-up System
- **Yellow Ball** ⚡: Big Ball mode + 5 points
- **Gray Ball** ⏱️: Slow Time + 3 points  
- **Red Ball** ❤️: Extra Life + 2 points

## 📁 Project Structure

```
lib/
├── main.dart                           # App entry point
├── screens/
│   ├── home_screen.dart                # Enhanced home screen
│   ├── enhanced_gameplay_screen.dart   # Main game with features
│   └── enhanced_game_over_screen.dart  # Game over with statistics
└── services/
    └── sound_service.dart              # Audio and haptic feedback
```

## 🔧 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  shared_preferences: ^2.2.2  # For saving high scores and settings
  audioplayers: ^5.2.1        # For sound effects
```

## 🚨 Troubleshooting

### Android Build Issues
If you encounter build issues:
1. Try `flutter clean && flutter pub get`
2. Use web version for testing: `flutter run -d chrome`

### Web Testing
- Chrome is recommended for best performance
- All features work in web version
- Haptic feedback is simulated

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 📞 Contact

Project Link: [https://github.com/yourusername/tap-the-ball](https://github.com/yourusername/tap-the-ball)

---

**Ready to play? Launch the game and experience the enhanced Tap the Ball adventure!** 🎮✨

Made with ❤️ using Flutter
