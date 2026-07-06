# Admin accounts — ExpiTuni

## How roles work

| Role | How they get it | What they can do |
|------|-----------------|------------------|
| **Utilisateur** | Any sign-up (email or Google) | Propose places, favorites, profile |
| **Administrateur** | Whitelisted email + activation | Approve/reject place requests, admin dashboard |

New accounts are always **`role: user`** in Firestore. Users cannot change their own role (blocked by security rules).

---

## Why is there no "accounts" collection?

Firebase splits this in two places:

| Where | What it stores |
|-------|----------------|
| **Authentication** (Firebase Console → Authentication) | Login accounts: email, password hash, Google UID |
| **Firestore → `users`** | App profile: username, role, preferences, admin flag |

The `users` collection is **created automatically** when someone signs in (the app syncs Auth → Firestore). If you only see `places` and `favorites`, either:

- No one has signed in since the sync was added, or
- The Cloud Function `onAuthUserCreate` was not deployed yet.

After you sign in with **chattiahmedd@gmail.com**, refresh Firestore — you should see a **`users`** collection with your document.

---

### 1. Sign up in the app
Use the email you want as admin (e.g. your Gmail linked to GitHub).

### 2. Set whitelisted admin emails in Firebase

Default admin email: **chattiahmedd@gmail.com**

```powershell
firebase functions:secrets:set ADMIN_EMAILS
# Enter: your-email@gmail.com
```

### 3. Deploy the new function

```powershell
cd functions
npm run build
cd ..
firebase deploy --only functions:claimAdminRole,functions:setAdminRole
```

### 4. Activate admin in the app
1. Open **Compte** tab  
2. Tap **Activer l'accès administrateur**  
3. If your email is whitelisted → badge **Administrateur** appears  
4. You'll see **Demandes de lieux**, **Tableau de bord admin**, **File de modération**

### 5. Sign out and back in (if badge doesn't show)
Sign out and sign in again to refresh the auth token.

---

## Admin features in the app

- **Demandes de lieux** — pending user submissions (approve → place goes live via Cloud Function)
- **File de modération** — same queue, approve/reject
- **Tableau de bord admin** — stats, seed data (dev), future tools

Regular users only see **Proposer un lieu**; their submission stays `pending` until an admin approves it.
