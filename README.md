# RSVP Reader

[![CI](https://github.com/Toncek/RSVPapp/actions/workflows/ci.yml/badge.svg)](https://github.com/Toncek/RSVPapp/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-Stable-02569B?logo=flutter&logoColor=white)](https://flutter.dev)

A high-performance **Rapid Serial Visual Presentation (RSVP)** speed-reading mobile application built with Flutter. Parse EPUB, PDF, Markdown, plain text, or scanned pages and stream text to a fovea-aligned renderer engineered for smooth playback at **1000+ WPM**.

More apps and projects: [toncek.github.io/anton_skapik_cv/apps](https://toncek.github.io/anton_skapik_cv/apps/)

## Architectural Highlights

- **Optimal Recognition Point (ORP) Anchoring:** Dynamically calculates each word's pivot index and renders a fixed three-span layout (prefix, pivot, suffix) so your eyes stay anchored without horizontal saccades.
- **Isolate Document Ingestion:** Offloads EPUB (`epub_plus`), PDF/document extraction (`doc_text_extractor`), and offline OCR page scanning (`google_mlkit_text_recognition`) to background isolates so the UI stays responsive.
- **Virtual Timeline Pacing (1000+ WPM):** Pre-calculates per-word duration weights based on punctuation, word length, and pacing mode for jitter-free high-WPM playback, accurate progress tracking, and instant seeking.
- **Render & State Isolation:** Minimizes frame rebuilds using targeted `RepaintBoundary` isolation and Riverpod (`flutter_riverpod`) state management, backed by local SQLite (`sqlite3`) storage.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, Dart SDK `^3.11.0`)

### Setup & Run

```bash
# Install dependencies
flutter pub get

# Generate Riverpod code (if needed)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Profile performance
flutter run --profile
```

### Verification & Tests

```bash
# Run static analysis
flutter analyze

# Execute unit and widget tests
flutter test
```

## License

Licensed under the [MIT License](LICENSE) © 2026 Anton Škápik.
