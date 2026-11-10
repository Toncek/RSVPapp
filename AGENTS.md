# AGENTS.md

## Shared operating rules: Antigravity + Codex

`AGENTS.md` is the shared source of truth. Use Antigravity (`agy`) with the signed-in Google AI Pro account and Codex (`codex`) with the signed-in ChatGPT Plus account. Actively use both subscriptions for suitable work; neither is a permanent emergency-only fallback. Use official subscription authentication, never API keys, gateways, unofficial OAuth bridges, or paid API billing for normal work.

### Task ownership and provider allocation
- Select one owner per task. Antigravity/Gemini is preferred for broad analysis, specifications, architecture, feature decomposition, cross-cutting design, and complex reasoning. For Unity, prefer it for gameplay/system design, Burst/Jobs architecture, visual direction, and large feature planning.
- Codex is preferred for focused implementation, C#/Kotlin edits, refactoring, Editor/build tooling, tests, compile/debug loops, review, and verification. Codex can own complete features when appropriate. These are defaults, not strict restrictions or quality rankings.
- Use the other agent for independent review only when the task warrants spending the second plan's allowance. Do not start extra agents by default.

### Model preferences and quota
- User preferences, only when available in the current account selector: Antigravity Gemini 4 Argon (High) for complex work; Gemini 3.8 Flash for routine tasks. Codex GPT-6.1 Sol at medium/high reasoning for serious implementation/review; GPT-6 Luna for routine high-volume work; GPT-6 Astra sparingly for unusually hard work only if visible and available in Plus.
- Model names and access change. Check the live selector and account availability; never hard-code model IDs into scripts or assume access.
- Before long Antigravity jobs, check `/usage` (or `/quota` if supported) for both the five-hour refresh window and separate weekly limit. Keep AI Credit Overages at **Never**, and CLI `useG1Credits` false, unless the user explicitly authorizes spending.
- For Codex, check `/status` and the ChatGPT Codex usage dashboard for the model-dependent allowance and reset times; weekly limits may apply. Do not assume the same five-hour schedule as Antigravity.
- When a plan is low, give the next suitable new task to the other agent. Do not treat provider quota percentages as equivalent. Never restart a task on the other provider while the first may have modified files.

### Handoffs, safety, and verification
- Check `git status` before work and preserve unrelated user changes. Before switching agents, update `TASK_HANDOFF.md` or a structured task note with objective, source documents, decisions, modified files, current diff/state, tests/results, and remaining work.
- Never let two agents modify the same working tree concurrently. Independent parallel work requires separate Git worktrees and deliberate review/merge.
- Keep normal sandbox and approval protections. Do not default to unrestricted/yolo/bypass permissions. Commit only when the user requests or authorizes it; stage only relevant files.
- Preserve project architecture, domain constraints, documentation hierarchy, build/test commands, and deprecated-design warnings. Run appropriate project checks and report exactly what ran and what did not. Do not run app builds for documentation-only changes without a project-specific reason.
- Read targeted sections and use `rg` for discovery. Keep responses concise; do not dump code or diffs unless requested.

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

## Additional project rules from updated main

## 1. Core RSVP Engine & Performance Rules
1. **Optimal Recognition Point (ORP)**:
   - Use monospace font (`Roboto Mono` / `JetBrains Mono`).
   - Split word into 3 spans inside a `Row`: right-aligned `prefix` (fixed width block), centered high-contrast orange-red `pivot` at $I_{\text{orp}}$, and left-aligned `suffix`.
2. **Variable Pacing Math ($T_{\text{frame}} = \frac{60000}{\text{WPM}} \times \mu$)**:
   - Multipliers $\mu$: Sentence end (`.!?`) = `2.2–2.5`, Clause (`,;:`) = `1.5`, Paragraph = `2.5`, Long word (12+ chars) = `1.4–1.5`, Numbers/Acronyms = `1.8`, Slow-start = `1.5x -> 1.0x` over first 5 words.
3. **Pre-Compiled Virtual Timeline**:
   - Never compute progress via `currentWordIndex / totalWords`. Pre-calculate a duration weight array (ms) on document load; drive all elapsed/remaining time, progress bars, and time-seeking from this map.
4. **600–1000+ WPM Performance & Isolates**:
   - Wrap RSVP text in `RepaintBoundary`; rebuild only the word node (`ConsumerWidget`/`ValueListenableBuilder`, `const` static widgets).
   - Parse EPUB/PDF/MD/TXT in background `Isolate.run` / `compute` (strip HTML/XML tags, normalize whitespace, split hyphenated tokens).
   - Auto-pause via `WidgetsBindingObserver` on `inactive`/`paused` and persist exact `wordIndex` locally.
