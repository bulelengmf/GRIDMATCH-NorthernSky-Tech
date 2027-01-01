# GRIDMATCH: Offline Futsal Match Tagging & Halftime Briefing

GRIDMATCH (*"Short break, sharp calls."*) is a standalone, 100% offline-first Android tablet app built by **Northern Sky** for futsal coaches and assistants. It runs directly on a single landscape tablet—with no cloud dependency or internet required—to tag match events, play instant virtual video clips, draw tactical telestrations, and deliver halftime briefings.

## Core Screens & Workflow

The app is structured around six landscape-locked tablet screens designed for fast sideline tagging and locker-room reviews:

| Screen | Responsibilities |
| :--- | :--- |
| **Match List** (`MatchListScreen`) | Offline match hub displaying saved fixtures with local filters (`All`, `Video Linked`, `No Video`) and quick match creation. |
| **Match Setup** (`MatchSetupScreen`) | Pre-match lobby to configure Home vs. Opponent, half selection, Active Board loadout, and Live / Fake Live or Post-Match local `.mp4` video mode. |
| **Board Editor** (`BoardEditorScreen`) | Split-view drag-and-drop loadout editor (`Button Bank` → `Active Board`) with category filters, reordering, `Reset to Default (16)`, and `Clear All`. |
| **Live Tagger** (`LiveTaggerScreen`) | Main match console with a compact `ScoreboardStrip`, customizable 1-tap / 2-tap tactile button grid, collapsible `PostMatchMiniPlayer`, interactive Event Log, Star highlights, and Undo. |
| **Clip Player & Telestration** (`ClipPlayerScreen`) | Instant virtual clip playback (`clipStartMs` to `clipEndMs`) with a floating tactical drawing toolbar (freehand pen, box, circle, arrow in 3 high-contrast colors, plus Undo/Clear). |
| **Halftime Review** (`HalftimeReviewScreen`) | Single-screen tactical briefing featuring half filters (`1st Half` / `2nd Half` / `All`), clickable comparison stats, rule-based `HalftimeInsightEngine` summaries, an interactive 2D `ManualCourtMap`, Top 3 Highlight Clips, and kick-off video sync. |

## Architecture & Offline Engine

- **100% Offline-First Persistence (Drift / SQLite):** All match records, custom board layouts, tagged events, and telestration strokes are stored locally in SQLite via Drift across four core tables (`matches`, `tag_presets`, `match_events`, `event_drawings`). No login, cloud backend, or venue internet is required.
- **Virtual Clipping & Kick-Off Sync:** Local `.mp4` files are played directly from tablet storage using virtual clip boundaries calculated from per-button Lead/Lag windows and kick-off offset (`kickoffOffsetMs`), enabling instant playback without re-encoding or exporting separate video files.
- **Tactile Landscape-Only UI:** Locked to tablet landscape orientation (`sensorLandscape`) in high-contrast Light Mode (`#F4F6F9` canvas, `#0F172A` HUD headers) with bundled local `Poppins` typography, tabular numerals (`tnum`) for jitter-free clocks and scores, and beveled tactile controls (`TactileSurface`, `TactileTagButton`).

## Tech Stack

- **Framework & Platform:** Flutter (Dart), Native Android Tablet (`minSdk = 34` / Android 14+, Landscape-only)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Database:** Drift (SQLite), `sqlite3_flutter_libs`, `drift_dev`, `build_runner`
- **Media & Graphics:** `video_player`, local `Poppins` font assets, custom `CustomPainter` layers (`TacticalGridBackground`, `TelestrationOverlay`, `ManualCourtMap`)
- **Testing & QA:** Flutter Test (`flutter test`), Dart Static Analyzer (`flutter analyze`)

## Project Structure

| Path | Description |
| :--- | :--- |
| `lib/core/` | Theme tokens (`app_colors.dart`, `app_theme.dart`), tactile UI primitives, `button_bank.dart`, Drift database schema (`app_database.dart`), and domain logic (`clip_math.dart`, `halftime_insight.dart`). |
| `lib/features/matches/` | Match List hub and Match Setup (Pre-Match Lobby) screens and providers. |
| `lib/features/board_editor/` | Drag-and-drop Button Bank and Active Board layout customization. |
| `lib/features/tagger/` | Live Tagger console, `ScoreboardStrip`, `PostMatchMiniPlayer`, match clock, and event controllers. |
| `lib/features/player/` | Virtual `ClipPlayerScreen` and vector `TelestrationOverlay`. |
| `lib/features/halftime_review/` | `HalftimeReviewScreen`, 2D `ManualCourtMap`, and `HalftimeInsightEngine`. |
| `android/` | Android 14+ (`minSdk = 34`) tablet build setup and landscape manifest configuration. |
| `test/` | Automated widget and unit tests (`test/widget_test.dart`). |

## Getting Started

1. Install dependencies:
   ```bash
   flutter pub get
