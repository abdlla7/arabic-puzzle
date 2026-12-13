# Arabic Puzzle — لعبة الكلمات العربية

[![Flutter CI](https://github.com/abdlla7/arabic-puzzle/actions/workflows/flutter.yml/badge.svg)](https://github.com/abdlla7/arabic-puzzle/actions/workflows/flutter.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.12.2-0175C2?logo=dart&logoColor=white)
![State Management](https://img.shields.io/badge/State-Cubit%20%2F%20BLoC-blueviolet)

An educational Arabic word-puzzle game for children built with **Flutter**, **Cubit (`flutter_bloc`)**, **Arabic Text-to-Speech (`flutter_tts`)**, and **CustomPainters**.

---

## Key Features

- **Multiple Game Modes (`GameType`):** Word assembly, missing-letter completion, and sound-to-picture matching.
- **Arabic TTS & Sound Effects:** Integrated `TtsService` (`ar-SA`) and `AudioService` (`audioplayers`) with decoupled service injection.
- **Cubit State Architecture:** Clean separation between UI (`screens/`, `widgets/`, `overlays/`), custom canvas effects (`bg_painter.dart`, `confetti_painter.dart`), and game logic (`AppCubit`, `GameCubit`).
- **Progressive Categories:** Unlockable themed word banks (Animals, Fruits, Transport, Professions, Food, Colors) managed via `WordRepository`.

---

## Project Structure

```text
lib/
├── main.dart              # Service initialization & app bootstrap
├── app.dart               # MultiBlocProvider & AnimatedSwitcher screen router
├── cubits/
│   ├── app/               # AppCubit (splash, home stats, game navigation)
│   └── game/              # GameCubit (round timer, streak multipliers, tiles/slots)
├── data/                  # WordRepository (categories & Arabic word bank)
├── models/                # CategoryModel, GameType, PlayerStats, WordModel
├── services/              # AudioService & TtsService
└── ui/                    # Screens, overlays, custom painters, reusable widgets
```

---

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Run static analysis & tests:**
   ```bash
   flutter analyze
   flutter test
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```
