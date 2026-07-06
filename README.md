# ExpiTuni

**Explore • Experience • Exceptional** — the travel discovery app for Tunisia.

ExpiTuni helps locals and visitors find restaurants, museums, beaches, activities, and hidden gems across Tunisia. Users can propose new places; admins review and publish them.

| | |
|---|---|
| **Firebase project** | `expituni` |
| **Android package** | `com.tunisiaexplorer.tunisia_explorer` |
| **Default language** | French (FR / EN / AR supported) |
| **Repository** | [github.com/AhmedChatti/ExpiTuni](https://github.com/AhmedChatti/ExpiTuni) |

---

## Features

### Discovery (Glovo-style UI)
- **Home** — circular category grid (Restaurants, Cafés, Musées, Plages, Activités, Hôtels, Trésors cachés)
- **Category browse** — sub-themes (pizza, snorkeling, etc.) + city filters + place list
- **Map** — Google Maps with category chips and markers
- **Place details** — photos, reviews, favorites, share, directions
- **Favorites** — personal saved list

### Accounts
- **Sign up** — username, email, password, date of birth
- **Profile setup** — conversational onboarding (traveler type, interests, city)
- **Google Sign-In** — web and mobile
- **Roles** — regular users vs administrators

### Community & admin
- **Propose a place** — any signed-in user; stays `pending` until approved
- **Admin moderation** — approve or reject submissions → published to `places`
- **Admin dashboard** — pending queue, seed data (dev), future management tools

### Other
- **Hidden Gems** — premium paywall for exclusive content
- **Notifications** — in-app inbox + FCM
- **i18n** — language dropdown (French default)

---

## Tech stack

- **Flutter** 3.x · **Dart** 3.12+
- **Riverpod** — state management
- **go_router** — navigation
- **Firebase** — Auth, Firestore, Storage, Functions, FCM, Analytics, Crashlytics
- **Google Maps** — map tab

---

## Getting started on a new PC

Pulling the repo is **not enough** — you also need the Flutter toolchain and a one-time local setup.

### 1. Prerequisites

Install on the machine:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Android Studio](https://developer.android.com/studio) (or Android SDK + command-line tools)
- [Git](https://git-scm.com/)
- Optional: [Node.js](https://nodejs.org/) + [Firebase CLI](https://firebase.google.com/docs/cli) (only for deploying functions/rules)

### 2. Clone the project

```bash
git clone https://github.com/AhmedChatti/ExpiTuni.git
cd ExpiTuni
flutter pub get
```

### 3. Android SDK path

Create `android/local.properties` (this file is **not** in Git):

```properties
sdk.dir=C\:\\Users\\YOUR_USER\\AppData\\Local\\Android\\Sdk
```

Adjust the path for your OS and username.

### 4. Google Maps (optional)

Replace `YOUR_GOOGLE_MAPS_API_KEY` in `android/app/src/main/AndroidManifest.xml` to enable the map tab.

### 5. Run the app

```bash
flutter run
```

On Windows you can also use:

```powershell
.\scripts\run.ps1 run
```

### What you do **not** need to redo

- The Firebase project — data lives in the cloud (`expituni`)
- Firestore places/favorites — already there if you seeded or added content
- Deploying functions — only needed after you change `functions/` locally

---

## Firebase

The app is wired to the shared **`expituni`** Firebase project. Config files in the repo:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json` / `.firebaserc`

Full setup guide: [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md)

### Deploy rules or functions (maintainers)

```bash
cd functions && npm install && npm run build && cd ..
firebase deploy --only firestore:rules
firebase deploy --only functions
```

### Seed sample places

1. Sign in as **admin**
2. **Compte** → **Tableau de bord admin** → **Seed sample places**
3. Requires Cloud Functions deployed (`seedSampleData`)

---

## Admin accounts

| Role | Access |
|------|--------|
| **Utilisateur** | Sign up, propose places, favorites |
| **Administrateur** | Approve/reject submissions, admin dashboard |

- Login accounts → **Firebase Console → Authentication**
- Profiles & roles → **Firestore → `users`**
- Place proposals → **Firestore → `submissions`** (after first user submission)

Whitelisted admin email (default): `chattiahmedd@gmail.com` — admin role is granted automatically on sign-in via the `claimAdminRole` Cloud Function.

Details: [docs/ADMIN_SETUP.md](docs/ADMIN_SETUP.md)

---

## Project structure

```
lib/
├── app/              # App entry, router, theme
├── core/             # Models, repositories, providers, widgets, theme
├── features/
│   ├── auth/         # Sign-in, profile setup, admin claim
│   ├── home/         # Glovo-style category home
│   ├── search/       # Category browse & filters
│   ├── map/
│   ├── place_details/
│   ├── favorites/
│   ├── profile/
│   ├── submissions/  # User place proposals
│   ├── moderation/   # Admin approval queue
│   └── admin_dashboard/
├── l10n/             # FR (default), EN, AR
functions/            # Cloud Functions (TypeScript)
docs/                 # Firebase & admin guides
assets/images/        # Logo, category icons (add your own)
```

---

## Architecture notes

- **Feature-first** layout with repositories talking to Firestore
- **Clean separation** — Auth (Firebase Authentication) vs profiles (`users` collection)
- **Security rules** — users cannot self-promote to admin; role changes via Cloud Functions only
- Submissions approved by admin trigger **`onSubmissionUpdated`** → copies data into `places`

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Google Sign-In `origin_mismatch` (web) | Add your `localhost:PORT` to Firebase Auth authorized domains — see [FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md) |
| Profile setup loops | Hot restart; ensure Firestore rules are deployed |
| No `users` collection | Sign in once — app syncs Auth → Firestore automatically |
| Map blank | Add Google Maps API key in `AndroidManifest.xml` |
| `flutter` not found | Add Flutter to your PATH or use `scripts/run.ps1` |

---

## License

Private project — all rights reserved.
