import * as admin from "firebase-admin";
import { onDocumentUpdated, onDocumentCreated } from "firebase-functions/v2/firestore";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { setGlobalOptions } from "firebase-functions/v2";

setGlobalOptions({ region: "europe-west1" });
admin.initializeApp();

const db = admin.firestore();

// User profiles are created in Firestore `users/{uid}` by the app on sign-in (syncFromAuth).
// Firebase Authentication (Console → Authentication) holds login accounts separately.

/** When admin approves a submission, copy proposedData into places. */
export const onSubmissionUpdated = onDocumentUpdated(
  "submissions/{submissionId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;
    if (before.status === after.status || after.status !== "approved") return;

    const proposed = after.proposedData as Record<string, unknown>;
    const placeData = {
      ...proposed,
      status: "approved",
      approvedBy: after.reviewedBy ?? null,
      submittedBy: after.submittedBy,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      popularityScore: 0,
      ratingAverage: 0,
      ratingCount: 0,
      viewsCount: 0,
      favoritesCount: 0,
      sharesCount: 0,
      navigationRequestsCount: 0,
    };

    if (after.type === "edit" && after.targetPlaceId) {
      await db.collection("places").doc(after.targetPlaceId).update({
        ...proposed,
        updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
    } else {
      await db.collection("places").add(placeData);
    }

    await db
      .collection("notifications")
      .doc(after.submittedBy)
      .collection("items")
      .add({
        title: "Submission approved",
        body: "Your place suggestion is now live!",
        type: "submission_approved",
        isRead: false,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
  },
);

/**
 * Hourly trending score recompute.
 * Default weights documented for Product tuning via Remote Config later.
 */
export const computeTrendingScores = onSchedule("every 60 minutes", async () => {
  const W_RATING = 3.0;
  const W_FAVORITE = 2.5;
  const W_VIEW = 0.5;
  const W_FEATURED = 50.0;

  const places = await db.collection("places").where("status", "==", "approved").get();

  const batch = db.batch();
  const now = Date.now();

  places.docs.forEach((doc) => {
    const d = doc.data();
    const createdAt = d.createdAt?.toDate?.() ?? new Date();
    const ageDays = (now - createdAt.getTime()) / (1000 * 60 * 60 * 24);
    const recencyBonus = Math.max(0, 30 - ageDays);

    const score =
      (d.ratingCount ?? 0) * W_RATING +
      (d.favoritesCount ?? 0) * W_FAVORITE +
      (d.viewsCount ?? 0) * W_VIEW +
      recencyBonus +
      (d.isFeatured ? W_FEATURED : 0);

    batch.update(doc.ref, {
      popularityScore: score,
      popularityUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });

  await batch.commit();
});

/** Callable: seed sample Tunisia places (admin only in production). */
export const seedSampleData = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be signed in");
  }

  const samples = [
    {
      name: { ar: "سيدي بوسعيد", fr: "Sidi Bou Said", en: "Sidi Bou Said" },
      description: {
        ar: "قرية ساحلية زرقاء وبيضاء أيقونية",
        fr: "Village côtier bleu et blanc emblématique",
        en: "Iconic blue-and-white cliffside village",
      },
      category: "museum",
      city: "Sidi Bou Said",
      governorate: "Tunis",
      geo: new admin.firestore.GeoPoint(36.8707, 10.3473),
      isFeatured: true,
      isHiddenGem: false,
      ratingAverage: 4.8,
      ratingCount: 120,
      bestSeason: ["april", "may", "june", "september"],
    },
    {
      name: { ar: "حمامات", fr: "Hammamet", en: "Hammamet Beach" },
      description: {
        ar: "شاطئ رملي ذهبي على خليج الحمامات",
        fr: "Plage de sable doré sur le golfe d'Hammamet",
        en: "Golden sand beach on the Gulf of Hammamet",
      },
      category: "beach",
      city: "Hammamet",
      governorate: "Nabeul",
      geo: new admin.firestore.GeoPoint(36.4000, 10.6167),
      isFeatured: true,
      ratingAverage: 4.5,
      ratingCount: 89,
      bestSeason: ["june", "july", "august"],
    },
    {
      name: { ar: "جوهرة مخفية", fr: "Gem Secret", en: "Secret Cove" },
      description: {
        ar: "مكان سري",
        fr: "Lieu secret",
        en: "A locals-only cove",
      },
      category: "hidden_gem",
      city: "Kelibia",
      governorate: "Nabeul",
      geo: new admin.firestore.GeoPoint(36.8481, 11.0939),
      isHiddenGem: true,
      ratingAverage: 4.9,
      ratingCount: 12,
    },
  ];

  for (const sample of samples) {
    await db.collection("places").add({
      ...sample,
      status: "approved",
      photos: [],
      popularityScore: sample.ratingAverage * 10,
      viewsCount: 0,
      favoritesCount: 0,
      familyFriendly: true,
      petsAllowed: false,
      isTemporarilyClosed: false,
      entranceFee: { amount: 0, currency: "TND", isFree: true },
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }

  return { success: true, count: samples.length };
});

/** Grant admin custom claim — existing admins only. */
export const setAdminRole = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Auth required");
  if (request.auth.token.role !== "admin") {
    throw new HttpsError("permission-denied", "Admin only");
  }
  const uid = request.data.uid as string;
  if (!uid) throw new HttpsError("invalid-argument", "uid required");
  await admin.auth().setCustomUserClaims(uid, { role: "admin" });
  await db.collection("users").doc(uid).set({ role: "admin" }, { merge: true });
  return { success: true };
});

function getAdminEmails(): string[] {
  return (process.env.ADMIN_EMAILS ?? "chattiahmedd@gmail.com")
    .split(",")
    .map((e) => e.trim().toLowerCase())
    .filter(Boolean);
}

/** Self-claim admin for whitelisted emails (first-time setup). */
export const claimAdminRole = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Auth required");
  const email = (request.auth.token.email ?? "").toLowerCase();
  const allowed = getAdminEmails();
  if (!email || !allowed.includes(email)) {
    throw new HttpsError(
      "permission-denied",
      "This account is not authorized as admin. Contact the project owner.",
    );
  }
  const uid = request.auth.uid;
  await admin.auth().setCustomUserClaims(uid, { role: "admin" });
  await db.collection("users").doc(uid).set({ role: "admin" }, { merge: true });
  return { success: true, email };
});

/** Sync premium claim when subscription activates. */
export const syncPremiumClaim = onCall(async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Auth required");
  const isPremium = request.data.isPremium as boolean;
  await admin.auth().setCustomUserClaims(request.auth.uid, {
    premium: isPremium,
    role: request.auth.token.role ?? "user",
  });
  await db.collection("users").doc(request.auth.uid).update({ isPremium });
  return { success: true };
});

/** Increment daily stats bucket on comment create. */
export const onCommentCreated = onDocumentCreated(
  "places/{placeId}/comments/{commentId}",
  async (event) => {
    const placeId = event.params.placeId;
    const today = new Date().toISOString().slice(0, 10);
    const statId = `${placeId}_${today}`;
    await db.collection("dailyStats").doc(statId).set(
      { commentsCount: admin.firestore.FieldValue.increment(1) },
      { merge: true },
    );
  },
);
