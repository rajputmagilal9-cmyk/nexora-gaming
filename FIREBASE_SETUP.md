# Firebase setup — NEXORA GAMING

This guide takes you from demo mode to a live Firebase backend (Auth +
Firestore + Storage). The app is already wired for it — you just flip a flag,
run the FlutterFire CLI, and implement the `TODO(backend)` branches.

> **Time:** ~20 minutes · **Cost:** Firebase free tier is sufficient for the MVP.

---

## 1. Create the Firebase project

1. Go to <https://console.firebase.google.com> → **Add project** → name it
   `nexora-gaming` (or your choice). Disable Google Analytics if you don't
   need it.
2. **Build → Authentication → Sign-in method**: enable **Email/Password**.
   (Optional: enable Google sign-in for Android later.)
3. **Build → Firestore Database → Create database**: start in **production mode**
   (we'll add rules below) and pick a region close to your users.
4. **Build → Storage → Get started** (default bucket).

## 2. Register the Android app

1. Project settings → **Add app → Android**.
2. **Package name:** `com.nexora.gaming` (must match `applicationId` in
   `android/app/build.gradle`).
3. **App nickname:** NEXORA GAMING. **SHA-1:** run
   `cd android && ./gradlew signingReport` and paste the debug SHA-1
   (add a release SHA-1 later for signed builds).
4. Download **`google-services.json`** and place it at
   `android/app/google-services.json` (it is gitignored).

## 3. Install the FlutterFire CLI & generate config

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=nexora-gaming \
  --android-package-name=com.nexora.gaming \
  --out=lib/firebase_options.dart
```

This regenerates `lib/firebase_options.dart` with your real credentials. The
shipped template file is overwritten.

## 4. Enable the Google services Gradle plugin

Edit `android/app/build.gradle` — uncomment the plugin line at the bottom of
the `plugins { }` block:

```gradle
plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
    id "com.google.gms.google-services"   // ← uncomment
}
```

The `com.google.gms.google-services` plugin is already declared (apply false)
in `android/settings.gradle` and `android/build.gradle`, so nothing else to do.

## 5. Flip the backend flag

In `lib/core/constants/app_constants.dart`:

```dart
static const bool useFirebaseBackend = true;   // was false
```

`main.dart` now calls `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
on startup, and the services route to Firebase instead of demo data.

## 6. Implement the live branches

Open each service and fill in the `TODO(backend)` blocks (search the repo):

| File | What to wire |
| --- | --- |
| `lib/services/auth_service.dart` | `signIn` → `FirebaseAuth.instance.signInWithEmailAndPassword`; `signUp` → `createUserWithEmailAndPassword` + create a `users/{uid}` doc; `signOut` → `signOut()`; persist profile from Firestore. |
| `lib/services/firestore_service.dart` | Replace the in-memory `_lists` reads/writes with `FirebaseFirestore.instance.collection(...).get()/add()/update()`; stream posts/challenges for real-time. |
| `lib/services/storage_service.dart` | `_upload()` → `FirebaseStorage.instance.ref(...).putFile(...)` then `getDownloadURL()`. |

Each service already exposes the exact public method signatures the UI calls,
so screens need no changes.

## 7. Firestore security rules

Paste into **Firestore → Rules**. They enforce per-user ownership and keep
tournaments/news read-only from the client:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{db}/documents {

    function isSignedIn() { return request.auth != null; }
    function isOwner(uid) { return isSignedIn() && request.auth.uid == uid; }

    // Users own their profile. Public fields are readable by anyone signed in.
    match /users/{uid} {
      allow read: if isSignedIn();
      allow create, update: if isOwner(uid);
      allow delete: if isOwner(uid);
    }

    // Tournaments + news are admin-managed; clients read only.
    match /tournaments/{id} {
      allow read: if true;
      allow write: if false; // via Admin SDK / console only
    }
    match /news/{id} {
      allow read: if true;
      allow write: if false;
    }

    // Community posts: any signed-in user can create; only author can edit/delete.
    // `reported` is writable by any signed-in user (flag for moderation).
    match /posts/{id} {
      allow read: if isSignedIn() && !(resource.data.hiddenByModeration == true);
      allow create: if isSignedIn()
                    && request.resource.data.authorId == request.auth.uid;
      allow update: if isSignedIn()
                    && (resource.data.authorId == request.auth.uid
                        || request.resource.data.diff(resource.data)
                                       .affectedKeys().hasOnly(['likes','likedByMe','comments','reported']));
      allow delete: if isSignedIn() && resource.data.authorId == request.auth.uid;
    }

    // Teammate listings: signed-in to read/create; owner can delete.
    match /teammates/{id} {
      allow read: if isSignedIn();
      allow create: if isSignedIn() && request.resource.data.gamerId == request.auth.uid;
      allow update: if isSignedIn(); // joining fills a slot
      allow delete: if isSignedIn() && resource.data.gamerId == request.auth.uid;
    }

    // Challenges: admin-managed content; users update only their own progress.
    match /challenges/{id} {
      allow read: if isSignedIn();
      allow write: if false; // progress tracking should live in a per-user subcollection
    }

    // Per-user notifications.
    match /notifications/{id} {
      allow read, update: if isSignedIn() && resource.data.uid == request.auth.uid;
      allow create: if isSignedIn() && request.resource.data.uid == request.auth.uid;
      allow delete: if isSignedIn() && resource.data.uid == request.auth.uid;
    }
  }
}
```

## 8. Firebase Storage rules

Paste into **Storage → Rules**:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Avatars: owner writes; anyone reads (for feed rendering).
    match /avatars/{uid}/{file} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == uid
                   && request.resource.size < 5 * 1024 * 1024
                   && request.resource.contentType.matches('image/.*');
    }
    // Post + thumbnail images: signed-in users upload under their uid folder.
    match /posts/{uid}/{file} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == uid
                   && request.resource.size < 10 * 1024 * 1024
                   && request.resource.contentType.matches('image/.*');
    }
    match /thumbnails/{uid}/{file} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == uid
                   && request.resource.size < 10 * 1024 * 1024
                   && request.resource.contentType.matches('image/.*');
    }
  }
}
```

## 9. Test it

```bash
flutter clean && flutter pub get
flutter run -d android
```

Sign up with a fresh email → a `users/{uid}` doc is created → your profile,
posts and registrations now persist across launches.
