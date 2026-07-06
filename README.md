# Tunisia Explorer

Production Flutter travel app for discovering Tunisia.

## Features

- **Home** — 10 discovery sections (trending, featured, nearby, events, seasonal, hidden gems, etc.)
- **Search** — Filter by city, category, rating, family-friendly, free
- **Map** — Google Maps with category filters and markers
- **Place details** — Parallax header, reviews, favorites, share, directions
- **Auth** — Email, Google sign-in; Firestore user profiles
- **Submissions** — Users submit places; admin moderation queue
- **Hidden Gems** — Premium paywall with blurred teasers
- **Admin dashboard** — Moderation, seed data, analytics stubs
- **Notifications** — In-app inbox + FCM background handler
- **Cloud Functions** — User creation, trending scores, submission approval

## Run

```powershell
$env:Path = "C:\Users\yassi\flutter\bin;$env:LOCALAPPDATA\Pub\Cache\bin;" + $env:Path
cd C:\Users\yassi\OneDrive\Bureau\expituni
flutter run
```

Or: `.\scripts\run.ps1 run`

## First-time data

1. Sign in to the app
2. Profile → **Load sample data** (or Admin → **Seed sample places**)
3. Requires Cloud Functions deployed (`firebase deploy --only functions`)

## Firebase setup

See [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md)

## Google Maps

Replace `YOUR_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml`

## Architecture

```
lib/
├── app/          # Router, config, theme entry
├── core/         # Models, repositories, providers, widgets
└── features/     # auth, home, search, map, place_details, ...
functions/        # Cloud Functions (TypeScript)
```

## Build phases — all implemented

Phases 1–16 from the project spec are scaffolded and wired. RevenueCat billing and full photo upload can be added next.
