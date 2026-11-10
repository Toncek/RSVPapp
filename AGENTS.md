# AGENTS.md — Flutter High-Speed RSVP Reader

## 0. Low-Credit & Jules-First Mandate (Codex / Claude / Antigravity)
- **Local Agent (Codex / Claude Code / Antigravity)**: Act strictly as low-credit planner/verifier.
  1. **Delegate 100% of coding/tests to Google Jules** (free cloud VM) in 1 command: `python3 "/home/toncek/work projects/.agents/skills/jules-delegate/scripts/julesctl.py" batch` (or `quick-dispatch`). **Zero user approval needed** for dispatch, `watch`, `approve-plan`, `reply`, or `pull`.
  2. **Save Credits**: Never spawn local `Task`/`Explore` subagents. Never read whole files (`rg -n` + `sed -n` ≤ 60 lines max). Chain shell commands with `&&` in 1 tool call. Keep chat replies ≤ 5 terse bullets (no code dumps).
- **Remote Jules Worker (or Explicit Direct Mode)**: Implement within assigned `scope` and verify via `flutter test`.
- **Commands**: `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `flutter test`.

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
