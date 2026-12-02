# Backend & API TODO — NEXORA GAMING

This MVP runs entirely on **local demo data** (in-memory, resets each launch).
The features below are fully built in the UI but need credentials or a backend
to become live. None of them block the app from compiling or running.

Legend: 🟢 works now (demo) · 🔧 needs backend/credentials to go live.

---

## 🔧 Firebase (Auth · Firestore · Storage)

Toggle: `AppConstants.useFirebaseBackend` in
`lib/core/constants/app_constants.dart`. Full steps in
[FIREBASE_SETUP.md](FIREBASE_SETUP.md).

| Area | Status | What's needed |
| --- | --- | --- |
| **Account login / signup** | 🟢 demo (any credentials) | `firebase_auth` real calls in `auth_service.dart` + `users/{uid}` Firestore doc |
| **Profile persistence** | 🟢 in-memory | Firestore `users` collection writes |
| **Community posts / likes / comments** | 🟢 in-memory | Firestore `posts` collection + real-time stream |
| **Image uploads (avatars, post images, thumbnails)** | 🟢 local file path only | Firebase Storage `_upload()` branch in `storage_service.dart` |
| **Tournaments / leaderboard / schedule** | 🟢 seed data | Firestore `tournaments` (admin-managed) + Cloud Functions to update results |
| **Team registration** | 🟢 local counter | Firestore transaction on `tournaments/{id}.registeredTeams` + a `registrations` subcollection |
| **Find Teammates LFG** | 🟢 in-memory | Firestore `teammates` collection |
| **Daily challenges + progress** | 🟢 in-memory | Firestore `challenges` (admin) + per-user `users/{uid}/progress` |
| **Notifications** | 🟢 seed data | Firestore `notifications` per user + **Firebase Cloud Messaging** for push |
| **Report / block + moderation** | 🟢 flag only | Moderation queue (Cloud Functions + admin dashboard) + a `blockedUsers` map per user |
| **Security rules** | n/a | Paste the rules in FIREBASE_SETUP.md into the Firebase console |

> Note: the shipped `lib/firebase_options.dart` is a **template** — regenerate
> with `flutterfire configure` so it carries your real project credentials.

---

## 🔧 AI Creator Studio

The five generators (titles, descriptions, hashtags, video ideas, thumbnail
text) are **fully functional** today via deterministic local generators in
`lib/services/ai_service.dart`. To upgrade to real LLM output:

- Stand up a small authenticated proxy at `AppConstants.aiEndpointPlaceholder`
  (e.g. a Cloud Function or serverless endpoint) that holds your provider API
  key (OpenAI, Anthropic, Gemini, etc.) and accepts `{ game, topic, tool }`.
- In `AiService`, replace each method's local branch with an HTTP POST to the
  proxy and parse the JSON response. Keep the local generator as a fallback if
  the proxy is unreachable.
- **Never** ship the API key in the app or in `AppConstants`.

Status bar on the AI Studio screen reflects this:
`isLiveBackend` checks whether the endpoint is still the placeholder string.

---

## 🔧 Thumbnail Maker → gallery

Export already works via the `gal` package (`Gal.putImage`) and saves to a
`NEXORA GAMING` album. The only thing that becomes "live" with Storage enabled
is **uploading the PNG to the user's cloud** so they can retrieve it from
another device — purely optional.

---

## 🔧 Other integrations (not yet wired)

| Feature | Where | What's needed |
| --- | --- | --- |
| **Push notifications** | `notifications` screen | Firebase Cloud Messaging + device token registration + a `notifications/{id}` write trigger |
| **Password reset** | auth screen ("Forgot password?") | `FirebaseAuth.instance.sendPasswordResetEmail(email)` |
| **Real tournament bracket generation** | tournament detail | A Cloud Function that seeds `matches` from registered teams |
| **Live match score updates** | tournament detail | Firestore real-time listener on `matches/{id}` |
| **Follow / unfollow gamers** | profile / popular gamers | `users/{uid}/following` + counter updates |
| **In-app reporting dashboard** | settings → "Report a problem" | A moderation console (separate web admin) reading flagged `posts` |
| **Social sign-in (Google)** | auth screen | Enable Google sign-in in Firebase + `google_sign_in` package |
| **Email digest** | settings toggle | Scheduled Cloud Function reading preferences |
| **Share to other apps** | community "Share" menu | `share_plus` (already a dependency) — wire the post URL once posts have shareable links |

---

## ✅ Already complete (no backend needed)

- All 12 screens with navigation, forms, validation, loading & error states
- Animated splash + custom NEXORA logo (vector + PNG assets + launcher icons)
- Dark neon theme system, reusable widget kit, responsive layouts
- AI Creator Studio (local generators, copy-to-clipboard)
- Thumbnail Maker with templates, color/background/image controls + gallery export
- Tournament zone with registration, leaderboard table, schedule/results
- Community feed with composer, likes, comments, report/block, moderation flag
- Find Teammates with LFG posting
- Daily challenges with progress logging + XP summary
- Notifications feed with typed icons + unread badges
- Settings & help with preferences, privacy, support links, demo/backend status
