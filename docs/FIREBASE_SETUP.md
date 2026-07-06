# Firebase Setup Guide — Tunisia Explorer

Follow these steps in order. Tell me when each step is done and I will wire the next phase (Cloud Functions, real data, etc.).

---

## Project info (configured)

| Setting | Value |
|---------|-------|
| Firebase project ID | `expituni` |
| Android package | `com.tunisiaexplorer.tunisia_explorer` |
| Debug SHA-1 | See [ANDROID_SHA1.md](ANDROID_SHA1.md) |

**One manual step left:** Add the SHA-1 fingerprint in Firebase Console (required for Google Sign-In). See [ANDROID_SHA1.md](ANDROID_SHA1.md).

---

1. Open [Firebase Console](https://console.firebase.google.com/)
2. Click **Add project**
3. Name it **`tunisia-explorer`** (or your preferred name)
4. Disable Google Analytics for now (you can enable later) → **Create project**

---

## Step 2 — Register your apps

### Android
1. In Project Overview → **Add app** → **Android**
2. **Android package name:** `com.tunisiaexplorer.tunisia_explorer`
3. Download **`google-services.json`**
4. Place it at: `android/app/google-services.json`

### iOS (when you build for iPhone)
1. **Add app** → **iOS**
2. **Bundle ID:** `com.tunisiaexplorer.tunisiaExplorer`
3. Download **`GoogleService-Info.plist`**
4. Add to `ios/Runner/` in Xcode

### Web (optional)
1. **Add app** → **Web**
2. Copy the config — used by `flutterfire configure`

---

## Step 3 — Enable Authentication providers

1. Firebase Console → **Build** → **Authentication** → **Get started**
2. **Sign-in method** tab → enable:
   - **Email/Password**
   - **Google**
   - **Apple** (iOS only, when ready)

### Google Sign-In — Android SHA-1 (required)

In your project folder, run:

```powershell
cd android
./gradlew signingReport
```

Copy the **SHA-1** under `debug` variant → Firebase Console → **Project settings** → Your Android app → **Add fingerprint**.

### Google Sign-In — Web (fix `origin_mismatch`)

1. Firebase Console → **Authentication** → **Settings** → **Authorized domains**
2. Ensure **`localhost`** is listed (added by default for local dev)
3. For production, add your hosting domain (e.g. `expituni.web.app`)
4. The app uses Firebase `signInWithPopup` on web — no extra JavaScript origin setup needed if Firebase Auth domains are correct

If you still see **Erreur 400 : origin_mismatch**, open Google Cloud Console → **APIs & Services** → **Credentials** → your **Web client** OAuth 2.0 ID → add **Authorized JavaScript origins**:
- `http://localhost:PORT` (use the exact port shown in your browser URL when running `flutter run -d chrome`)

---

## Step 4 — Create Firestore database

1. **Build** → **Firestore Database** → **Create database**
2. Start in **production mode** (we deploy custom rules next)
3. Choose region: **`europe-west1`** (closest to Tunisia) or `eur3`

---

## Step 5 — Enable Storage

1. **Build** → **Storage** → **Get started**
2. Production mode is fine — we deploy custom rules

---

## Step 6 — Connect Flutter with FlutterFire CLI

**Already done on your machine:**
- FlutterFire CLI installed (`flutterfire_cli 1.4.0`)
- Firebase CLI installed (`firebase-tools` via npm)
- Android `google-services.json` in place
- `lib/firebase_options.dart` pre-filled for Android (project **expituni**)

**You must run these 2 commands** (requires your Google login in the browser — I cannot do this part for you):

Open **PowerShell** in the project folder and run:

```powershell
cd C:\Users\yassi\OneDrive\Bureau\expituni

# 1. Log in with the same Google account as Firebase Console
firebase login

# 2. Generate / refresh Firebase config (Android only for now)
#    If "flutterfire" is not recognized, use the full path OR run scripts\flutterfire_configure.ps1
$env:Path = "$env:LOCALAPPDATA\Pub\Cache\bin;" + $env:Path
flutterfire configure --project=expituni --platforms=android --yes --overwrite-firebase-options
```

**Permanent PATH fix (recommended):** add this folder to your Windows PATH so `flutterfire` works everywhere:
`C:\Users\yassi\AppData\Local\Pub\Cache\bin`

When `firebase login` opens the browser:
- Sign in with **chatti261@gmail.com** (or whichever account owns the **expituni** project)
- Click **Allow**

When `flutterfire configure` runs:
- It should pick project **expituni** automatically
- It updates `lib/firebase_options.dart` and refreshes `android/app/google-services.json`

**Optional — add Web later:**
```powershell
flutterfire configure --project=expituni --platforms=android,web --yes --overwrite-firebase-options
```

Reply **"logged in"** after step 1 and I can run step 2 and deploy rules for you.

---

## Step 7 — Deploy security rules & indexes

Install Firebase CLI if needed: https://firebase.google.com/docs/cli

```powershell
firebase login
firebase use --add          # select your project
firebase deploy --only firestore:rules,firestore:indexes,storage
```

The rules and indexes are already in this repo:
- `firestore.rules`
- `firestore.indexes.json`
- `storage.rules`

---

## Step 8 — Google Maps API key

1. [Google Cloud Console](https://console.cloud.google.com/) → same project as Firebase
2. **APIs & Services** → **Library** → enable:
   - Maps SDK for Android
   - Maps SDK for iOS
   - Places API (optional, for autocomplete later)
3. **Credentials** → **Create credentials** → **API key**
4. Restrict the key to Maps SDKs

### Android
Add to `android/app/src/main/AndroidManifest.xml` inside `<application>`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_MAPS_API_KEY"/>
```

### iOS
Add to `ios/Runner/AppDelegate.swift` or `Info.plist` per Google Maps Flutter docs.

---

## Step 9 — Verify the app runs

```powershell
flutter pub get
flutter run
```

You should see:
1. Onboarding screen (first launch)
2. Home screen with demo sections
3. Sign-in at `/sign-in` works after Auth is enabled

---

## What I handle next (after you confirm Firebase is connected)

| Phase | What gets built |
|-------|-------------------|
| 3 | Cloud Function: create user doc on signup, custom claims |
| 4 | Firestore models + repositories for places, favorites, etc. |
| 5+ | Real data on Home, Search, Maps, Moderation, Hidden Gems |

---

## Quick checklist

- [ ] Firebase project created
- [ ] Android app registered + `google-services.json` added
- [ ] Email/Password + Google auth enabled
- [ ] SHA-1 fingerprint added (Android Google Sign-In)
- [ ] Firestore created
- [ ] Storage enabled
- [ ] `flutterfire configure` run successfully
- [ ] Rules deployed (`firebase deploy`)
- [ ] Google Maps API key added
- [ ] App runs with `flutter run`

When you're done with Steps 1–6, reply with your **Firebase project ID** and I'll continue with Phase 3 (auth + Cloud Functions).
