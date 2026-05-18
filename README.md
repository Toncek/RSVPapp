# RSVP App

## Project Overview
This repository contains a high-performance speed-reading (RSVP - Rapid Serial Visual Presentation) mobile application built with Flutter. The core engine parses various document formats (EPUB, PDF, Markdown, TXT) and streams text to a highly optimized, fovea-aligned text renderer that runs smoothly at up to 1000+ Words Per Minute (WPM) on high-refresh-rate displays.

## Setup & Build Commands
- **Install Dependencies:** `flutter pub get`
- **Run Code Generation:** `dart run build_runner build --delete-conflicting-outputs`
- **Launch Development Server / App:** `flutter run`
- **Run Performance Profiler:** `flutter run --profile`
- **Execute Tests:** `flutter test`

## Architectural Highlights
- **Optimal Recognition Point (ORP):** Words are aligned dynamically to eliminate eye strain, utilizing specific ORP calculation logic and three-span rendering (prefix, pivot, suffix).
- **Variable Timing & Pacing:** Employs dynamic frame delays based on punctuation, word length, and pacing modes.
- **Virtual Timeline:** Duration weights are pre-calculated for precise progress tracking and timeline seeking without stutter.
- **High Performance:** UI rebuilding is minimized using explicit `RepaintBoundary` wrappers and robust state-management.
- **Background Parsing:** Offloads all text parsing and extraction (from formats like EPUB and PDF) to background isolates.

## Core Dependencies
- `flutter_riverpod` for State Management
- `epub_plus` or `epubx` for EPUB processing
- `doc_text_extractor` for Offline Text Ingestion
- `google_mlkit_text_recognition` for OCR Page Scan
