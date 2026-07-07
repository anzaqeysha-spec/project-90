# Project 90

A 90-day body-transformation coach — lose weight, build the foundation to run 5K.
Not a habit tracker. A calm, premium, Apple-like coach whose only mission is to
help you **win today**.

Built from a real, personalized program (start weight 105 kg → goal 100 kg,
2026-07-07 → 2026-10-04) with genuine constraints baked in: GERD-friendly meals,
blood-pressure-safe training cues, numbness tracking for the doctor, a
no-refrigerator meal rhythm, and a tight budget. The full 90-day plan ships as a
bundled asset (`assets/data/program_plan.json`).

## Highlights

- **Home** — “Good morning, Anza”, day X / 90, a live progress ring, today’s
  mission preview, streak / weight / days-left, and one big *Start today’s mission*.
- **Today** — the seven daily promises as an animated checklist. Complete them
  all and confetti fires: **“You won today.”**
- **Running** — today’s plan + a single *Open Strava* button (launches the
  installed app, **no API**), then a short “did you finish?” log (distance,
  duration, effort, notes).
- **Weight** — current / start / goal / lost, an `fl_chart` trend line with a
  goal marker, weekly average, and a single motivational insight.
- **Meals** — frictionless manual logging (done / skipped), protein estimate,
  water tracker. No calorie database, no food recognition.
- **Reflection** — nightly energy / mood / motivation + a free-text prompt, with
  a short encouraging coach response.
- **Coach** — a disciplined-but-supportive, fully **local** rule-based coach.
  No cloud, no account, nothing leaves the device.
- **Progress** — reframed as *promises kept*, not percentages. Weekly rhythm,
  streak, consistency, runs logged.
- **Settings** — light / dark / system, three daily reminder times, export
  (JSON share), reset, and a day slider to review any day.

## Tech

Flutter · Material 3 · Riverpod · Hive (offline-first) · go_router · fl_chart ·
confetti · flutter_local_notifications. **No Firebase, no Supabase, no auth, no
cloud sync** — everything is stored locally.

## Architecture

```
lib/
  core/         theme, router, constants, utils
  models/       Program/DailyPlan, DayLog, enums, RunLog, Reflection
  data/         program loader, Hive repositories, coach + notification services
  providers/    Riverpod: repositories, LogStore (single source of truth), derived stats
  presentation/ one folder per screen (home, today, running, weight, meal,
                reflection, coach, progress, settings, shell)
  widgets/      reusable UI (progress ring, task tile, cards, coach bubble, sheets)
assets/data/    program_plan.json  (the immutable 90-day plan)
```

State flows one way: `LogStore` holds every `DayLog` in memory (loaded from
Hive), persists on every mutation, and derived providers (`programStatsProvider`,
`coachContextProvider`, weight series…) recompute from it.

## Running it

Flutter is not committed with platform folders. Generate them once, then run:

```bash
cd project_90
flutter create --platforms=android,ios .   # generates android/ ios/ (keeps lib/, pubspec)
flutter pub get
# Apply the Android tweaks below (Strava detection + notifications), then:
flutter run
```

See **[docs/android_setup.md](docs/android_setup.md)** for the required
`AndroidManifest.xml` and `build.gradle` additions (Strava app detection,
notification permissions, core-library desugaring).

## Design notes

- Minimalist, rounded (24 px cards), soft borders, no harsh shadows, subtle
  emerald→green gradients, amber for streaks.
- Every screen answers one question: *what should I do next?*
- Every task is completable in under two minutes and within three taps.
- The coach never shames, never exaggerates, and stays concise.

## Health

This program encodes real medical context (obesity, GERD, hypertension,
one-sided numbness). The in-app copy repeats the key cautions, but the app is a
companion, not medical advice — the plan itself says to see a doctor before the
walk-jog phase.
