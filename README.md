# Kids Learning World 🌈

A colorful bilingual (English and Urdu) Flutter learning app for children.

## Features

- English alphabet learning
- Urdu alphabet learning
- Numbers in English and Urdu
- Colors and shapes
- Animals and birds
- Fruits and vegetables
- Simple, child-friendly category screens
- Bilingual labels throughout the app

## Getting Started

1. Install Flutter on your computer.
2. Clone this repository:
   ```bash
   git clone https://github.com/Ali249249b/Kids-Learning-World.git
   ```
3. Open the project folder:
   ```bash
   cd Kids-Learning-World
   ```
4. Install dependencies:
   ```bash
   flutter pub get
   ```
5. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```text
Kids-Learning-World/
├── lib/
│   ├── main.dart            # app start
│   ├── app.dart             # MaterialApp
│   ├── app_info.dart        # name and version
│   ├── data/                # topics, words and the audio file map
│   ├── models/              # LearningItem, LearningCategory
│   ├── services/            # audio (recordings + phone voice), progress
│   ├── theme/               # colors, spacing, theme
│   ├── screens/             # home, topic, tracing and credits pages
│   └── widgets/             # cards, dialogs, quiz, pictures, animations
├── assets/                  # images and audio
├── tools/make_audio.py      # creates the voice files at build time
└── pubspec.yaml
```

## Language

The app is designed to help children explore learning in both English and Urdu.

## Version

1.0.0

## License

This project is currently provided for personal learning and development.
