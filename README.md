# GRIDMATCH: Offline Futsal Match Tagging & Halftime Briefing

GRIDMATCH ("Short break, sharp calls.") is an offline-first Android tablet app built by Northern Sky for futsal coaches and their assistants. Everything runs locally on a single landscape tablet with no internet or cloud account needed. You can tag match events on the sideline, jump straight into video clips, draw tactical notes on top of the footage, and run a quick halftime briefing in the locker room.

## Core Screens & Workflow

The app is split into six landscape-only screens built around sideline speed and locker-room clarity:

| Screen | What it does |
| :--- | :--- |
| **Match List** (`MatchListScreen`) | Local match hub showing saved fixtures, with quick filters (`All`, `Video Linked`, `No Video`) and a button to start a new match. |
| **Match Setup** (`MatchSetupScreen`) | Quick pre-match screen to set Home vs. Opponent, pick the half, choose your Active Board layout, and run either Live / Fake Live mode or Post-Match mode with a local `.mp4` file. |
| **Board Editor** (`BoardEditorScreen`) | Split-view drag-and-drop editor to move tags from the `Button Bank` into your `Active Board`, with category filters, drag reordering, `Reset to Default (16)`, and `Clear All`. |
| **Live Tagger** (`LiveTaggerScreen`) | Main tagging console with a top `ScoreboardStrip`, customizable 1-tap and 2-tap button grid, collapsible `PostMatchMiniPlayer`, live Event Log, Star highlights, and Undo. |
| **Clip Player & Telestration** (`ClipPlayerScreen`) | Instant virtual clip player (`clipStartMs` to `clipEndMs`) with a floating drawing toolbar for freehand pen, box, circle, and arrow in 3 high-contrast colors, plus Undo and Clear. |
| **Halftime Review** (`HalftimeReviewScreen`) | Single-screen halftime summary with half filters (`1st Half`, `2nd Half`, `All`), clickable stat counters, rule-based `HalftimeInsightEngine` takeaways, a 2D `ManualCourtMap`, Top 3 Highlight Clips, and kick-off video sync. |

## Architecture & Offline Engine

- **Offline-First Storage (Drift / SQLite):** Matches, custom board layouts, tagged events, and drawing strokes live locally in SQLite through Drift across four tables (`matches`, `tag_presets`, `match_events`, `event_drawings`). There is no login, remote server, or venue Wi-Fi required.
- **Virtual Clipping & Kick-Off Sync:** Local `.mp4` files play straight from tablet storage. Clip start and end times are calculated on the fly from each button's Lead/Lag window and the kick-off offset (`kickoffOffsetMs`), so clips open immediately without rendering or duplicating video files.
- **Tactile Landscape UI:** Locked to tablet landscape (`sensorLandscape`) using a high-contrast Light Mode (`#F4F6F9` canvas, `#0F172A` HUD headers) that stays readable under bright indoor gym lights. Built with bundled `Poppins` fonts, tabular numbers (`tnum`) so timers and scores do not jitter, and beveled tactile buttons (`TactileSurface`, `TactileTagButton`).

## Tech Stack

- **Framework & Platform:** Flutter (Dart), Android Tablet (`minSdk = 34` / Android 14+, Landscape-only)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Database:** Drift (SQLite), `sqlite3_flutter_libs`, `drift_dev`, `build_runner`
- **Media & Graphics:** `video_player`, local `Poppins` fonts, custom `CustomPainter` widgets (`TacticalGridBackground`, `TelestrationOverlay`, `ManualCourtMap`)
- **Testing & QA:** Flutter Test (`flutter test`), Dart Static Analyzer (`flutter analyze`)

## Project Structure

| Path | Description |
| :--- | :--- |
| `lib/core/` | Theme tokens (`app_colors.dart`, `app_theme.dart`), tactile UI components, `button_bank.dart`, Drift database setup (`app_database.dart`), and core logic (`clip_math.dart`, `halftime_insight.dart`). |
| `lib/features/matches/` | Match List and Match Setup screens along with their state providers. |
| `lib/features/board_editor/` | Drag-and-drop Button Bank and Active Board layout editor. |
| `lib/features/tagger/` | Live Tagger console, `ScoreboardStrip`, `PostMatchMiniPlayer`, match clock, and event controllers. |
| `lib/features/player/` | Virtual `ClipPlayerScreen` and vector `TelestrationOverlay`. |
| `lib/features/halftime_review/` | `HalftimeReviewScreen`, 2D `ManualCourtMap`, and `HalftimeInsightEngine`. |
| `android/` | Android 14+ (`minSdk = 34`) tablet build config and landscape manifest settings. |
| `test/` | Widget and unit tests (`test/widget_test.dart`). |

## Getting Started

1. Install dependencies:
   ```bash
   flutter pub get
