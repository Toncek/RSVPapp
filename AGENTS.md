# AGENTS.md
**Target Agent:** Jules (Implementation) / Antigravity (Planning & Review)

## Orchestration & Token Conservation Rule (Zero-Approval Parallel Jules Mode)
- **Role Separation**:
  - **Local Assistant (Antigravity)**: Strictly planner, orchestrator, and verifier. **NEVER** write or edit Flutter/test files locally. Immediately split work into parallel non-overlapping tasks and dispatch to Google Jules via `python3 "/home/toncek/work projects/.agents/skills/jules-delegate/scripts/julesctl.py" batch` (or `quick-dispatch`). **Zero approval is needed** before dispatching or communicating with Jules (`watch`, `approve-plan`, `reply`, `pull`).
  - **Remote Google Jules Worker (Cloud VM)**: You are the designated implementer executing the bounded task in the cloud VM. Implement the requested changes directly within your assigned `scope` and verify with `flutter test`.
- **Parallel Dispatch**: Multiple independent tasks with non-overlapping scopes MUST be dispatched to Jules in parallel.
- **Verification**: Once Jules finishes, local agents pull the patch and verify in a detached worktree with `flutter test`.

**Project Overview:** This repository contains a high-performance speed-reading (RSVP - Rapid Serial Visual Presentation) mobile application built with Flutter. The core engine parses various document formats (EPUB, PDF, Markdown, TXT) and streams text to a highly optimized, fovea-aligned text renderer that runs smoothly at up to 1000+ Words Per Minute (WPM) on high-refresh-rate displays.
## Setup & Build Commands
 * **Install Dependencies:** flutter pub get
 * **Run Code Generation:** dart run build_runner build --delete-conflicting-outputs
 * **Launch Development Server / App:** flutter run
 * **Run Performance Profiler:** flutter run --profile
 * **Execute Tests:** flutter test
## Technical & Algorithmic Rules
### 1. Optimal Recognition Point (ORP) Calculation
To eliminate eye strain and microscopic eye movements (saccades), every word must align dynamically on its Optimal Recognition Point (ORP).
 * **Calculation Formula:** Identify the pivot character index I_{\text{orp}} (1-based index) based on the string length L:

 * **Alignment Rule:**
   * Use a monospace font (e.g., Roboto Mono, JetBrains Mono) for RSVP presentation.
   * Split the active word into three distinct spans: prefix (letters before I_{\text{orp}}), pivot (the single letter at I_{\text{orp}}), and suffix (letters after I_{\text{orp}}).
   * Render these parts within a single Row.
   * The prefix must align to the right (occupying a fixed horizontal block).
   * The pivot must be centered and colored in high-contrast orange-red.
   * The suffix must align to the left.
   * This ensures the pivot character remains absolutely locked to a stationary screen coordinate.
### 2. Variable Timing & Pacing Math
Do not utilize uniform frame intervals. Compute the active display delay (T_{\text{frame}} in milliseconds) dynamically using recursive timers (Future.delayed or custom ticking loops):

 * **Pacing Multipliers (\mu):**
   * **Sentence-Ending Punctuation (., !, ?):** \mu = 2.2 to 2.5
   * **Clause Boundaries (,, ;, :):** \mu = 1.5
   * **Paragraph Transitions:** \mu = 2.5
   * **Complex/Long Words (12+ characters):** \mu = 1.4 to 1.5
   * **Numbers & Capitalized Acronyms:** \mu = 1.8
   * **Slow-Start Mode:** Apply a dampening multiplier starting at 1.5\times and scaling down linearly to 1.0\times over the first 5 words of a reading session.
### 3. Virtual Timeline Constraint
 * Do not calculate progress percentage using standard word arrays (e.g., currentWordIndex / totalWords). This causes extreme fluctuations in remaining-time estimations.
 * **Rule:** On document load, pre-calculate a complete sequential array of duration weights (in milliseconds) mapping every word index to its exact calculated display time.
 * All progress tracking (elapsed/remaining reading time), UI progress bars, and timeline seeking (e.g., jump backward exactly 10 seconds of context) must read and traverse this pre-compiled time map to maintain absolute timing consistency.
## Architectural & Flutter Performance Standards
### 1. Rebuild Optimization
At WPM speeds exceeding 600, the text container renders 10+ times per second. Any global layout repaints will drop frames and stutter.
 * **Repaint Boundaries:** Wrap the RSVP player text widget inside an explicit RepaintBoundary to isolate high-frequency pixel changes from the surrounding UI elements (progress bars, background overlays, side settings).
 * **Avoid parent setState:** Use state-management consumers (such as Riverpod's ConsumerWidget or local ValueListenableBuilder) to rebuild only the specific word-rendering node, preventing global page lifecycle rebuilds.
 * Ensure all static decorative elements use const constructors.
### 2. Isolate-Bound File Extraction
 * **Rule:** Never execute document file loading, parsing, or RegEx cleanup operations on Flutter's main UI thread.
 * Offload all EPUB structures, PDF text parsing, and markdown tokenization to a background worker using Flutter’s compute() helper or Isolate.run() to prevent screen freezing during book transitions.
## Package & Dependency Guidelines
When integrating third-party dependencies, only use the following pre-approved packages:
| Scope | Approved Package | Rationale / Implementation Notes |
|---|---|---|
| **State Management** | flutter_riverpod | Used to manage play/pause states, reading speeds (WPM), and file directory states with fine-grained tracking. |
| **EPUB Processing** | epub_plus or epubx | Native Dart parsers to extract metadata, TOC hierarchies, and HTML chapters. |
| **Offline Ingestion** | doc_text_extractor | Consolidated parser library for raw text extraction from PDF, Word, and Markdown offline sources. |
| **OCR Page Scan** | google_mlkit_text_recognition | Standard on-device SDK for high-performance camera-to-text scanning. |
## Code Quality Check List
 * [ ] Is the word text split cleanly using an ORP string-slicing logic?
 * [ ] Is the monospace font being enforced in the RSVP visual frame?
 * [ ] Are document parsing tasks decoupled from the main thread inside an Isolate?
 * [ ] Does the timeline seek and WPM remaining-time counter pull data from a pre-mapped mathematical timeline?
 * [ ] Did you wrap the active RSVP player in a RepaintBoundary?