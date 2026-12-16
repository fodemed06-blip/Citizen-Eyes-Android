const functions = require("firebase-functions");
const admin = require("firebase-admin");
const { defineSecret } = require("firebase-functions/params");
const axios = require("axios");
admin.initializeApp();

const kFcmTokensCollection = "fcm_tokens";
const kPushNotificationsCollection = "ff_push_notifications";
const firestore = admin.firestore();

const MISTRAL_API_KEY = defineSecret("MISTRAL_API_KEY");

const kSupportedLangNames = {
  fr: "French",
  en: "English",
  es: "Spanish",
  pt: "Portuguese",
  ar: "Arabic",
};

exports.translateText = functions
  .runWith({ secrets: [MISTRAL_API_KEY], timeoutSeconds: 30 })
  .https.onCall(async (data, context) => {
    const text = (data.text || "").toString();
    const targetLang = (data.targetLang || "").toString();

    if (!text.trim()) {
      return { translatedText: "" };
    }
    const targetLangName = kSupportedLangNames[targetLang];
    if (!targetLangName) {
      throw new functions.https.HttpsError(
        "invalid-argument",
        "Unsupported or missing targetLang.",
      );
    }

    try {
      const response = await axios.post(
        "https://api.mistral.ai/v1/chat/completions",
        {
          model: "mistral-small-latest",
          temperature: 0,
          messages: [
            {
              role: "system",
              content:
                `You are a translation engine. Translate the user's text into ${targetLangName}. ` +
                "Reply with ONLY the translated text, no quotes, no notes, no explanations, " +
                "and preserve the original tone and line breaks. " +
                `If the text is already in ${targetLangName}, return it unchanged.`,
            },
            { role: "user", content: text },
          ],
        },
        {
          headers: {
            Authorization: `Bearer ${MISTRAL_API_KEY.value()}`,
            "Content-Type": "application/json",
          },
          timeout: 20000,
        },
      );

      const translatedText =
        response.data?.choices?.[0]?.message?.content?.trim() || text;
      return { translatedText };
    } catch (err) {
      console.error(`translateText error: ${err.message}`);
      throw new functions.https.HttpsError("internal", "Translation failed.");
    }
  });

const kPushNotificationRuntimeOpts = {
  timeoutSeconds: 540,
  memory: "2GB",
};

exports.addFcmToken = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    return "Failed: Unauthenticated calls are not allowed.";
  }
  const userDocPath = data.userDocPath;
  const fcmToken = data.fcmToken;
  const deviceType = data.deviceType;
  if (
    typeof userDocPath === "undefined" ||
    typeof fcmToken === "undefined" ||
    typeof deviceType === "undefined" ||
    userDocPath.split("/").length <= 1 ||
    fcmToken.length === 0 ||
    deviceType.length === 0
  ) {
    return "Invalid arguments encoutered when adding FCM token.";
  }
  if (context.auth.uid != userDocPath.split("/")[1]) {
    return "Failed: Authenticated user doesn't match user provided.";
  }
  const existingTokens = await firestore
    .collectionGroup(kFcmTokensCollection)
    .where("fcm_token", "==", fcmToken)
    .get();
  var userAlreadyHasToken = false;
  for (var doc of existingTokens.docs) {
    const user = doc.ref.parent.parent;
    if (user.path != userDocPath) {
      // Should never have the same FCM token associated with multiple users.
      await doc.ref.delete();
    } else {
      userAlreadyHasToken = true;
    }
  }
  if (userAlreadyHasToken) {
    return "FCM token already exists for this user. Ignoring...";
  }
  await getUserFcmTokensCollection(userDocPath).doc().set({
    fcm_token: fcmToken,
    device_type: deviceType,
    created_at: admin.firestore.FieldValue.serverTimestamp(),
  });
  return "Successfully added FCM token!";
});

exports.sendPushNotificationsTrigger = functions
  .runWith(kPushNotificationRuntimeOpts)
  .firestore.document(`${kPushNotificationsCollection}/{id}`)
  .onCreate(async (snapshot, _) => {
    try {
      // Ignore scheduled push notifications on create
      const scheduledTime = snapshot.data().scheduled_time || "";
      if (scheduledTime) {
        return;
      }

      await sendPushNotifications(snapshot);
    } catch (e) {
      console.log(`Error: ${e}`);
      await snapshot.ref.update({ status: "failed", error: `${e}` });
    }
  });

async function sendPushNotifications(snapshot) {
  const notificationData = snapshot.data();
  const title = notificationData.notification_title || "";
  const body = notificationData.notification_text || "";
  const imageUrl = notificationData.notification_image_url || "";
  const sound = notificationData.notification_sound || "positive_notification";
  const parameterData = notificationData.parameter_data || "";
  const targetAudience = notificationData.target_audience || "";
  const initialPageName = notificationData.initial_page_name || "";
  const userRefsStr = notificationData.user_refs || "";
  const batchIndex = notificationData.batch_index || 0;
  const numBatches = notificationData.num_batches || 0;
  const status = notificationData.status || "";

  if (status !== "" && status !== "started") {
    console.log(`Already processed ${snapshot.ref.path}. Skipping...`);
    return;
  }

  if (title === "" || body === "") {
    await snapshot.ref.update({ status: "failed" });
    return;
  }

  const userRefs = userRefsStr === "" ? [] : userRefsStr.trim().split(",");
  var tokens = new Set();
  if (userRefsStr) {
    for (var userRef of userRefs) {
      const userTokens = await firestore
        .doc(userRef)
        .collection(kFcmTokensCollection)
        .get();
      userTokens.docs.forEach((token) => {
        if (typeof token.data().fcm_token !== undefined) {
          tokens.add(token.data().fcm_token);
        }
      });
    }
  } else {
    var userTokensQuery = firestore.collectionGroup(kFcmTokensCollection);
    // Handle batched push notifications by splitting tokens up by document
    // id.
    if (numBatches > 0) {
      userTokensQuery = userTokensQuery
        .orderBy(admin.firestore.FieldPath.documentId())
        .startAt(getDocIdBound(batchIndex, numBatches))
        .endBefore(getDocIdBound(batchIndex + 1, numBatches));
    }
    const userTokens = await userTokensQuery.get();
    userTokens.docs.forEach((token) => {
      const data = token.data();
      const audienceMatches =
        targetAudience === "All" || data.device_type === targetAudience;
      if (audienceMatches && typeof data.fcm_token !== undefined) {
        tokens.add(data.fcm_token);
      }
    });
  }

  const tokensArr = Array.from(tokens);
  var messageBatches = [];
  for (let i = 0; i < tokensArr.length; i += 500) {
    const tokensBatch = tokensArr.slice(i, Math.min(i + 500, tokensArr.length));
    const messages = {
      notification: {
        title,
        body,
        ...(imageUrl && { imageUrl: imageUrl }),
      },
      data: {
        initialPageName,
        parameterData,
      },
      android: {
        notification: {
          ...(sound && { sound: sound }),
        },
      },
      apns: {
        payload: {
          aps: {
            ...(sound && {
              sound: sound.includes(".") ? sound : `${sound}.wav`,
            }),
          },
        },
      },
      tokens: tokensBatch,
    };
    messageBatches.push(messages);
  }

  var numSent = 0;
  await Promise.all(
    messageBatches.map(async (messages) => {
      const response = await admin.messaging().sendEachForMulticast(messages);
      numSent += response.successCount;
    }),
  );

  await snapshot.ref.update({ status: "succeeded", num_sent: numSent });
}

function getUserFcmTokensCollection(userDocPath) {
  return firestore.doc(userDocPath).collection(kFcmTokensCollection);
}

function getDocIdBound(index, numBatches) {
  if (index <= 0) {
    return "users/(";
  }
  if (index >= numBatches) {
    return "users/}";
  }
  const numUidChars = 62;
  const twoCharOptions = Math.pow(numUidChars, 2);

  var twoCharIdx = (index * twoCharOptions) / numBatches;
  var firstCharIdx = Math.floor(twoCharIdx / numUidChars);
  var secondCharIdx = Math.floor(twoCharIdx % numUidChars);
  const firstChar = getCharForIndex(firstCharIdx);
  const secondChar = getCharForIndex(secondCharIdx);
  return "users/" + firstChar + secondChar;
}

function getCharForIndex(charIdx) {
  if (charIdx < 10) {
    return String.fromCharCode(charIdx + "0".charCodeAt(0));
  } else if (charIdx < 36) {
    return String.fromCharCode("A".charCodeAt(0) + charIdx - 10);
  } else {
    return String.fromCharCode("a".charCodeAt(0) + charIdx - 36);
  }
}
// Rappel hebdomadaire aux utilisateurs ayant des signalements sans photo
exports.remindMissingPhotos = functions.pubsub
  .schedule("every monday 09:00")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const reportingsSnap = await firestore.collection("reportings").get();

    const authorsMissing = new Set();
    for (const doc of reportingsSnap.docs) {
      const data = doc.data();
      const photos = data.photos_path;
      if ((!photos || photos.length === 0) && data.author_ref) {
        authorsMissing.add(data.author_ref.path);
      }
    }

    for (const authorPath of authorsMissing) {
      const tokensSnap = await firestore
        .doc(authorPath)
        .collection("fcm_tokens")
        .get();

      const tokens = tokensSnap.docs
        .map((d) => d.data().fcm_token)
        .filter(Boolean);

      if (tokens.length === 0) continue;

      await admin.messaging().sendEachForMulticast({
        notification: {
          title: "Citizen Eyes",
          body: "Un de vos signalements n'a pas de photo 📸 — Ajoutez-en une pour le rendre plus visible !",
        },
        android: { notification: { sound: "positive_notification" } },
        apns: { payload: { aps: { sound: "positive_notification.wav" } } },
        tokens,
      });
    }
  });

// Notifie les utilisateurs dans un rayon de 15km quand un nouveau signalement est créé
exports.onNewReporting = functions.firestore
  .document("reportings/{reportingId}")
  .onCreate(async (snapshot, context) => {
    try {
      const data = snapshot.data();
      const location = data.location;
      if (!location) return;

      const authorRef = data.author_ref;
      if (authorRef) {
        await firestore.doc(authorRef.path).update({
          last_reporting_at: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
      const title = data.title || "Nouveau signalement";
      const description = data.description || "";
      const type = data.dropdownReport || "";
      const imageUrl = (data.photos_path && data.photos_path.length > 0) ? data.photos_path[0] : "";
      const body = [description, type].filter(Boolean).join(" · ");

      const usersSnapshot = await firestore.collection("users").get();

      const nearbyUserPaths = [];
      for (const userDoc of usersSnapshot.docs) {
        const userLocation = userDoc.data().city;
        if (!userLocation) continue;
        if (authorRef && userDoc.ref.path === authorRef.path) continue;

        const dist = haversineKm(
          location.latitude, location.longitude,
          userLocation.latitude, userLocation.longitude
        );
        if (dist <= 15) {
          nearbyUserPaths.push(userDoc.ref.path);
        }
      }

      if (nearbyUserPaths.length === 0) return;

      await firestore.collection("ff_push_notifications").add({
        notification_title: title,
        notification_text: body,
        notification_image_url: imageUrl,
        initial_page_name: "ReportingsDetails",
        parameter_data: JSON.stringify({ refReportings: `reportings/${context.params.reportingId}` }),
        target_audience: "All",
        user_refs: nearbyUserPaths.join(","),
        status: "",
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      console.log(`onNewReporting error: ${e}`);
    }
  });

function haversineKm(lat1, lon1, lat2, lon2) {
  const R = 6371;
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) *
    Math.sin(dLon / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

// Notifie l'auteur d'un signalement quand quelqu'un commente
exports.onNewComment = functions.firestore
  .document("reportings/{reportingId}/comments/{commentId}")
  .onCreate(async (snapshot, context) => {
    try {
      const { reportingId } = context.params;
      const comment = snapshot.data();

      // Récupère le signalement parent
      const reportingDoc = await firestore.doc(`reportings/${reportingId}`).get();
      if (!reportingDoc.exists) return;

      const authorRef = reportingDoc.data().author_ref;
      if (!authorRef) return;

      // Ne notifie pas si c'est l'auteur qui commente lui-même
      const commentAuthorRef = comment.user_ref || comment.author_ref || null;
      if (commentAuthorRef && commentAuthorRef.path === authorRef.path) return;

      const rd = reportingDoc.data();
      const reportingTitle = rd.title || "votre signalement";
      const reportingDesc = rd.description || "";
      const reportingType = rd.dropdownReport || "";
      const reportingImage = (rd.photos_path && rd.photos_path.length > 0) ? rd.photos_path[0] : "";
      const commentBody = ["💬 Nouveau commentaire", reportingDesc, reportingType].filter(Boolean).join(" · ");

      await firestore.collection("ff_push_notifications").add({
        notification_title: reportingTitle,
        notification_text: commentBody,
        notification_image_url: reportingImage,
        initial_page_name: "ReportingsDetails",
        parameter_data: JSON.stringify({ refReportings: `reportings/${reportingId}` }),
        target_audience: "All",
        user_refs: authorRef.path,
        status: "",
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      console.log(`onNewComment error: ${e}`);
    }
  });

// Diffuse une annonce admin à tous les autres utilisateurs
exports.onNewAnnouncement = functions.firestore
  .document("announcements/{announcementId}")
  .onCreate(async (snapshot, context) => {
    try {
      const data = snapshot.data();
      const title = data.title || "Nouvelle annonce";
      const message = data.message || "";
      const createdBy = data.created_by; // ref de l'admin qui a publié

      const usersSnapshot = await firestore.collection("users").get();
      const targetPaths = usersSnapshot.docs
        .map((d) => d.ref.path)
        .filter((p) => !createdBy || p !== createdBy.path);

      if (targetPaths.length === 0) return;

      await firestore.collection("ff_push_notifications").add({
        notification_title: title,
        notification_text: message,
        notification_image_url: "",
        initial_page_name: "AnnouncementResponse",
        parameter_data: JSON.stringify({
          announcementRef: `announcements/${context.params.announcementId}`,
        }),
        target_audience: "All",
        user_refs: targetPaths.join(","),
        status: "",
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      console.log(`onNewAnnouncement error: ${e}`);
    }
  });

// Notifie l'auteur quand quelqu'un vote pour son signalement
exports.onReportingUpvote = functions.firestore
  .document("reportings/{reportingId}")
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();

      const likesBefore = (before.likes || []).length;
      const likesAfter = (after.likes || []).length;

      // Déclenche seulement si quelqu'un a ajouté un like
      if (likesAfter <= likesBefore) return;

      const authorRef = after.author_ref;
      if (!authorRef) return;

      // Trouve qui vient de liker (dernier élément ajouté)
      const newLikerRef = after.likes[after.likes.length - 1];
      if (newLikerRef && newLikerRef.path === authorRef.path) return;

      const title = after.title || "votre signalement";
      const description = after.description || "";
      const type = after.dropdownReport || "";
      const imageUrl = (after.photos_path && after.photos_path.length > 0) ? after.photos_path[0] : "";
      const upvoteBody = ["👍 Nouveau vote positif", description, type].filter(Boolean).join(" · ");

      await firestore.collection("ff_push_notifications").add({
        notification_title: title,
        notification_text: upvoteBody,
        notification_image_url: imageUrl,
        initial_page_name: "ReportingsDetails",
        parameter_data: JSON.stringify({ refReportings: `reportings/${context.params.reportingId}` }),
        target_audience: "All",
        user_refs: authorRef.path,
        status: "",
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      console.log(`onReportingUpvote error: ${e}`);
    }
  });

// Notifie l'auteur quand le statut de son signalement change
exports.onReportingStatusChange = functions.firestore
  .document("reportings/{reportingId}")
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();

      const statusBefore = before.dropdownReport || "";
      const statusAfter = after.dropdownReport || "";

      // Déclenche seulement si le statut a changé
      if (statusBefore === statusAfter || statusAfter === "") return;

      const authorRef = after.author_ref;
      if (!authorRef) return;

      const title = after.title || "votre signalement";
      const description = after.description || "";
      const imageUrl = (after.photos_path && after.photos_path.length > 0) ? after.photos_path[0] : "";
      const statusBody = [`🔄 Statut : ${statusAfter}`, description].filter(Boolean).join(" · ");

      await firestore.collection("ff_push_notifications").add({
        notification_title: title,
        notification_text: statusBody,
        notification_image_url: imageUrl,
        initial_page_name: "ReportingsDetails",
        parameter_data: JSON.stringify({ refReportings: `reportings/${context.params.reportingId}` }),
        target_audience: "All",
        user_refs: authorRef.path,
        status: "",
        created_at: admin.firestore.FieldValue.serverTimestamp(),
      });
    } catch (e) {
      console.log(`onReportingStatusChange error: ${e}`);
    }
  });

// ── Points-to-rewards system ───────────────────────────────────────────
// `points`/`title` (cosmetic leaderboard) and `redeemable_points`
// (money-backed, spendable) are intentionally separate. Only these three
// functions may ever write either field — no client write path exists for
// them once firestore.rules is locked down, since both are trivially
// exploitable if left client-writable (see firestore.rules comments).
const REPORT_APPROVAL_REWARD = 10;

function titleForPoints(pts) {
  if (pts >= 3000) return "Légende Citoyenne";
  if (pts >= 1500) return "Ambassadeur";
  if (pts >= 800) return "Expert Local";
  if (pts >= 400) return "Gardien Civique";
  if (pts >= 150) return "Sentinelle";
  if (pts >= 50) return "Observateur";
  return "Citoyen";
}

function milestoneBonus(newCount) {
  switch (newCount) {
    case 5: return 5;
    case 10: return 10;
    case 25: return 25;
    case 50: return 50;
    default: return 0;
  }
}

// Awards redeemable (money-backed) points once a moderator approves a
// reporting. `points_awarded` guards against double-crediting if the
// trigger fires more than once or the status flip-flops.
exports.onReportingApproved = functions.firestore
  .document("reportings/{reportingId}")
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();

      if (before.validation_status === after.validation_status) return;
      if (after.validation_status !== "approved") return;
      if (after.points_awarded === true) return;

      const authorRef = after.author_ref;
      if (!authorRef) return;

      await firestore.runTransaction(async (tx) => {
        const reportingRef = change.after.ref;
        const reportingSnap = await tx.get(reportingRef);
        if (reportingSnap.data().points_awarded === true) return;

        tx.update(reportingRef, {
          points_awarded: true,
          points_awarded_at: admin.firestore.FieldValue.serverTimestamp(),
        });
        tx.update(authorRef, {
          redeemable_points: admin.firestore.FieldValue.increment(
            REPORT_APPROVAL_REWARD,
          ),
        });
      });
    } catch (e) {
      console.log(`onReportingApproved error: ${e}`);
    }
  });

// Server-side port of the like/unlike bonus-points logic (cosmetic
// `points`/`title` only, never `redeemable_points`) — a client can toggle
// `likes` on anyone's reporting, but must never be trusted to award points
// to another user's account directly.
exports.onReportingLikeChange = functions.firestore
  .document("reportings/{reportingId}")
  .onUpdate(async (change, context) => {
    try {
      const before = change.before.data();
      const after = change.after.data();

      const likesBefore = before.likes || [];
      const likesAfter = after.likes || [];
      if (likesAfter.length === likesBefore.length) return;

      const authorRef = after.author_ref;
      if (!authorRef) return;

      const liked = likesAfter.length > likesBefore.length;
      const actorRef = liked
        ? likesAfter.find((r) => !likesBefore.some((b) => b.path === r.path))
        : likesBefore.find((r) => !likesAfter.some((a) => a.path === r.path));
      if (actorRef && actorRef.path === authorRef.path) return;

      let delta = liked ? 2 : -2;
      if (liked) delta += milestoneBonus(likesAfter.length);

      await firestore.runTransaction(async (tx) => {
        const authorSnap = await tx.get(authorRef);
        if (!authorSnap.exists) return;
        const currentPts = authorSnap.data().points || 0;
        const newPts = Math.max(0, currentPts + delta);
        tx.update(authorRef, {
          points: admin.firestore.FieldValue.increment(delta),
          title: titleForPoints(newPts),
        });
      });
    } catch (e) {
      console.log(`onReportingLikeChange error: ${e}`);
    }
  });

// Atomically spends redeemable_points on a reward and creates a redemption
// request for manual (admin) fulfillment. The only write path to
// `redemptions` and the only decrement path for `redeemable_points` — a
// client cannot bypass the balance/stock check even by calling this
// function directly with a fabricated reward_id.
exports.requestRedemption = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "Vous devez être connecté pour échanger des points.",
    );
  }
  const rewardId = ((data && data.reward_id) || "").toString();
  if (!rewardId) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "reward_id manquant.",
    );
  }

  const userRef = firestore.doc("users/" + context.auth.uid);
  const rewardRef = firestore.doc("rewards/" + rewardId);

  try {
    const redemptionId = await firestore.runTransaction(async (tx) => {
      const [userSnap, rewardSnap] = await Promise.all([
        tx.get(userRef),
        tx.get(rewardRef),
      ]);

      if (!rewardSnap.exists || rewardSnap.data().is_active !== true) {
        throw new functions.https.HttpsError(
          "not-found",
          "Cette récompense n'est plus disponible.",
        );
      }
      const reward = rewardSnap.data();

      if (typeof reward.stock === "number" && reward.stock < 1) {
        throw new functions.https.HttpsError(
          "resource-exhausted",
          "Rupture de stock.",
        );
      }

      const balance =
        (userSnap.exists && userSnap.data().redeemable_points) || 0;
      const cost = reward.cost_points || 0;
      if (balance < cost) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Solde insuffisant.",
        );
      }

      const redemptionRef = firestore.collection("redemptions").doc();
      tx.update(userRef, {
        redeemable_points: admin.firestore.FieldValue.increment(-cost),
      });
      if (typeof reward.stock === "number") {
        tx.update(rewardRef, {
          stock: admin.firestore.FieldValue.increment(-1),
        });
      }
      tx.set(redemptionRef, {
        user_ref: userRef,
        reward_ref: rewardRef,
        reward_name_snapshot: reward.name || "",
        points_spent: cost,
        status: "pending",
        requested_at: admin.firestore.FieldValue.serverTimestamp(),
      });

      return redemptionRef.id;
    });

    return { redemption_id: redemptionId };
  } catch (err) {
    if (err instanceof functions.https.HttpsError) throw err;
    console.log(`requestRedemption error: ${err}`);
    throw new functions.https.HttpsError(
      "aborted",
      "Impossible de traiter la demande. Réessayez.",
    );
  }
});

exports.dailyEngagementReminder = functions.pubsub
  .schedule("every 24 hours")
  .timeZone("Europe/Paris")
  .onRun(async () => {
    const now = Date.now();
    const twoDaysMs = 2 * 24 * 60 * 60 * 1000;

    const messages = [
      "N'y a-t-il rien à signaler dans ta ville ? 👀",
      "Ce sont les citoyens qui changent une ville 🏙️",
      "Chaque signalement compte. Agis maintenant ! 💪",
      "Tu n'as pas signalé depuis 2 jours. Ta ville a besoin de toi !",
      "Vous avez été dépassé en classement 📊 — Reprenez votre place !",
      "Un bon citoyen garde l'œil ouvert. Rien à signaler aujourd'hui ?",
      "Votre engagement fait la différence. Signalez un problème ! 🌍",
      "D'autres citoyens sont plus actifs que vous ce mois-ci 🔥",
    ];

    const usersSnapshot = await firestore.collection("users").get();

    for (const userDoc of usersSnapshot.docs) {
      const data = userDoc.data();
      const lastReporting = data.last_reporting_at;

      const inactive =
        !lastReporting || now - lastReporting.toMillis() >= twoDaysMs;

      if (!inactive) continue;

      const tokensSnap = await firestore
        .doc(userDoc.ref.path)
        .collection("fcm_tokens")
        .get();

      const tokens = tokensSnap.docs
        .map((d) => d.data().fcm_token)
        .filter(Boolean);

      if (tokens.length === 0) continue;

      const message = messages[Math.floor(Math.random() * messages.length)];

      await admin.messaging().sendEachForMulticast({
        notification: { title: "Citizen Eyes", body: message },
        android: { notification: { sound: "positive_notification" } },
        apns: { payload: { aps: { sound: "positive_notification.wav" } } },
        tokens,
      });
    }
  });

exports.onUserDeleted = functions.auth.user().onDelete(async (user) => {
  let firestore = admin.firestore();
  let userRef = firestore.doc("users/" + user.uid);
});
const OneSignal = require("@onesignal/node-onesignal");

const kUserKey =
  "os_v2_app_yb2pe3oazzfabnkmtfjynxf7ifrhf43sdgvu4q4tciudidfaa3fgqe5kzqcpyx4j6uxrcqs6zd6wp5kalbldouine4eo7jrx65nn4bq";
const kAPIKey =
  "os_v2_app_yb2pe3oazzfabnkmtfjynxf7ifrhf43sdgvu4q4tciudidfaa3fgqe5kzqcpyx4j6uxrcqs6zd6wp5kalbldouine4eo7jrx65nn4bq";

const kOneSignalUsageHeader = "FlutterFlow | Partner Integration";

const configuration = OneSignal.createConfiguration({
  userKey: kUserKey,
  appKey: kAPIKey,
  defaultHeaders: {
    "OneSignal-Usage": kOneSignalUsageHeader,
  },
});
const client = new OneSignal.DefaultApi(configuration);
const user = new OneSignal.User();

exports.addUser = functions.https.onCall(async (data, context) => {
  if (context.auth.uid != data.user_id) {
    return "Unauthenticated calls are not allowed.";
  }
  try {
    user.identity = {
      external_id: data.user_id,
    };
    user.properties = {
      tags: data.tags,
    };
    user.subscriptions = data.subscriptions;
    const createdUser = await client.createUser(
      "c074f26d-c0ce-4a00-b54c-995386dcbf41",
      user,
    );
    if (createdUser.identity["onesignal_id"] == null) {
      throw new functions.https.HttpsError(
        "aborted",
        "Could not create OneSignal user",
      );
    }
    return createdUser;
  } catch (err) {
    console.error(
      `Unable to create user ${context.auth.uid}.
            Error ${err}`,
    );
    throw new functions.https.HttpsError(
      "aborted",
      "Could not create OneSignal user",
    );
  }
});

exports.deleteUser = functions.https.onCall(async (data, context) => {
  if (context.auth.uid != data.user_id) {
    return "Unauthenticated calls are not allowed.";
  }

  const url = `https://api.onesignal.com/apps/c074f26d-c0ce-4a00-b54c-995386dcbf41/users/by/external_id/${data.user_id}`;

  try {
    await axios.delete(url, {
      headers: {
        Authorization: `Basic ${kAPIKey}`,
        "OneSignal-Usage": kOneSignalUsageHeader,
      },
    });
    return "User deleted";
  } catch (err) {
    console.error(
      `Unable to delete user ${context.auth.uid}. Error: ${err.message}`,
    );
    throw new functions.https.HttpsError(
      "aborted",
      "Could not delete OneSignal user",
    );
  }
});

// ── Jeu « Ma ville » ────────────────────────────────────────────────────
// Logique dans city_game.js, contenu (défis, bâtiments, niveaux) dans
// city_content.js. Réutilise titleForPoints pour relier les niveaux du
// profil à la taille de la ville.
const cityGame = require("./city_game")(functions, admin, firestore, titleForPoints);
exports.getCityState = cityGame.getCityState;
exports.answerCityChallenge = cityGame.answerCityChallenge;
exports.buildCityBuilding = cityGame.buildCityBuilding;
exports.buyCityExpansion = cityGame.buyCityExpansion;
exports.answerCityEvent = cityGame.answerCityEvent;
exports.resolveCityCrisis = cityGame.resolveCityCrisis;
exports.setCityVacation = cityGame.setCityVacation;
exports.getCityHistory = cityGame.getCityHistory;

// Notifications du jeu « Ma ville » (missions, rappels, chantiers).
const cityNotifs = require('./city_notifications')(functions, admin, firestore, titleForPoints);
exports.cityMorningMissions = cityNotifs.cityMorningMissions;
exports.cityEveningReminder = cityNotifs.cityEveningReminder;
exports.cityConstructionWatcher = cityNotifs.cityConstructionWatcher;

// Contenu municipal (accueil façon Neocity View) : actus + agenda depuis les
// flux RSS officiels des villes (city_feeds.js).
const cityFeeds = require("./city_feeds")(functions, admin, firestore);
exports.syncMaurepasContent = cityFeeds.syncMaurepasContent;
exports.syncCityNow = cityFeeds.syncCityNow;

// Profil de commune (mairie, écoles…) pour toutes les villes de France.
const cityProfile = require("./city_profile")(functions, admin, firestore);
exports.getCityProfile = cityProfile.getCityProfile;
