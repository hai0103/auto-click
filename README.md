# 🖱️ Auto Clicker

A modern, feature-rich auto-clicking application built with **Flutter** for **Windows**.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)

## ✨ Features

- **🎯 Precision Click** — Click at any selected position on screen
- **⏱️ Click Interval** — Set interval between clicks (milliseconds)
- **🕐 Delay Before Start** — Clock-style time picker (H:M:S.MS)
- **⏹️ Auto Stop** — Clock-style auto-stop timer (H:M:S.MS)
- **🔢 Click Count** — Limit total clicks or run unlimited
- **🖱️ Mouse Buttons** — Left / Right / Middle click support
- **👆 Click Type** — Single or Double click
- **📍 Position Picker** — Pick click position by moving cursor
- **⌨️ Keyboard Shortcuts** — F6 Start/Stop, F7 Force Stop, F2 Pick Position
- **📊 Real-time Stats** — Live click count, elapsed time, position display
- **🎨 Modern Dark UI** — Glassmorphism design with smooth animations

## ⌨️ Keyboard Shortcuts

| Key  | Action                |
| ---- | --------------------- |
| `F6` | Start / Stop clicking |
| `F7` | Force stop            |
| `F2` | Pick cursor position  |

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.x+)
- Windows 10/11
- Visual Studio 2022 with C++ Desktop development workload

### Run in Development

```bash
flutter run -d windows
```

### Build Release

```bash
flutter build windows --release
```

The release build will be in `build/windows/x64/runner/Release/`.

## 🏗️ Project Structure

```
lib/
├── main.dart                        # App entry point
├── models/
│   └── click_config.dart            # Data model & TimeParts helper
├── providers/
│   └── auto_click_provider.dart     # State management (ChangeNotifier)
├── screens/
│   └── home_screen.dart             # Main UI screen (responsive)
├── services/
│   └── mouse_service.dart           # Win32 API mouse simulation
├── theme/
│   └── app_theme.dart               # Colors, gradients, decorations
└── widgets/
    ├── common_widgets.dart          # Reusable UI components
    └── time_picker_input.dart       # Clock-style time picker
```

## 🛠️ Tech Stack

- **Flutter** — Cross-platform UI framework
- **Win32 API** — Native mouse click simulation via FFI
- **Provider** — State management
- **Google Fonts** — Inter font family

## 📄 License

This project is open source and available under the [MIT License](LICENSE).
