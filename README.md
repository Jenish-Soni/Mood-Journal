# 🧠 TensorFlow Lite Mood Journal 📝

A beautiful, local-first Flutter application that analyzes the sentiment of your daily journal entries using an on-device TensorFlow Lite model.

---

## ✨ Features

- **On-Device AI Classification:** Analyzes your text locally using TensorFlow Lite—no internet connection or external API calls required.
- **Three-State Sentiment Analysis:** Accurately classifies your mood as **Positive** (😊), **Negative** (😔), or **Neutral** (😐) with a confidence score.
- **Dynamic UI:** The interface shifts colors in real-time depending on the mood detected by the model.
- **Secure Local Storage:** Keeps your personal thoughts private by saving journal entries locally on your device via `SharedPreferences`.
- **Clean Architecture:** Organized directory structure separating UI screens, local persistence, models, and machine learning pipelines.

---

## 🚀 Architecture & File Structure

The project follows a clean, modular structure:

```
lib/
├── local_storage/
│   └── local_storage.dart       # Handles saving/loading entries to/from SharedPreferences
├── models/
│   └── journal_entry.dart       # Data model representing a journal entry
├── screens/
│   ├── home.dart               # Main feed listing all saved entries sorted by date
│   └── new_entry_screen.dart   # Text input, AI inference execution, and entry saving
├── services/
│   └── ml_service.dart         # TensorFlow Lite model loader, tokenizer, and sentiment analyzer
└── widgets/                    # Reusable UI widgets
```

---

## ⚙️ How the AI Sentiment Analysis Works

The mood classification process is powered by a locally loaded sentiment text classification model (`.tflite`). Here is how a journal entry is analyzed step-by-step:

```mermaid
graph TD
    A[User enters text] --> B[Text preprocessed & cleaned]
    B --> C[Tokenization using vocabulary file]
    C --> D[Padded/Truncated to 256 tokens]
    D --> E[TFLite Interpreter execution]
    E --> F{Output Scores}
    F -->|Positive Score > 0.6| G[Positive Mood 😊]
    F -->|Negative Score > 0.6| H[Negative Mood 😔]
    F -->|Else| I[Neutral Mood 😐]
```

1. **Initialization:** The [MLService] loads the TensorFlow Lite model (`text_classification.tflite`) and parsing vocabulary (`text_classification_vocab.txt`) from assets during application startup.
2. **Text Cleaning:** The input string is converted to lowercase, and special characters/punctuation are removed.
3. **Tokenization:** Cleaned words are matched against the vocabulary dictionary. Words present in the vocabulary are converted to indices. Unknown words are replaced with `<UNKNOWN>` (index 2).
4. **Padding & Truncation:** To match the fixed input shape required by the TFLite model, the tokens are padded with `<PAD>` (index 0) or truncated to exactly `256` tokens.
5. **Inference:** The interpreter runs the processed input array and outputs confidence scores for the negative (index 0) and positive (index 1) classes.
6. **Threshold Decision:** If the positive score exceeds `0.6`, it classifies the mood as **Positive**. If the negative score exceeds `0.6`, it classifies it as **Negative**. Otherwise, it defaults to **Neutral**.

---

## 🛠️ Getting Started

### Prerequisites
- Flutter SDK (v3.11.5 or newer)
- Dart SDK
- A connected physical device or emulator/simulator

### Setup & Assets
Ensure the following files are located in `assets/model/` as configured in `pubspec.yaml`:
- `text_classification.tflite`
- `text_classification_vocab.txt`

### Running the Application
1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd tf_mood_journal
   ```
2. **Install dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```

### Running Tests
To run unit and widget tests:
```bash
flutter test
```

---

## 📦 Key Dependencies

- [tflite_flutter](https://pub.dev/packages/tflite_flutter): Provides access to the TensorFlow Lite C API.
- [shared_preferences](https://pub.dev/packages/shared_preferences): Wrapper for reading and writing simple key-value pairs locally.
