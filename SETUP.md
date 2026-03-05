# TeeHub Autos – Quickstart Setup

This guide shows how to get the TeeHub Autos Flutter app running with **Firebase auth + Google sign‑in** on your machine.

---

## 1. Prerequisites

- **Flutter SDK** installed and on PATH (`flutter --version` should work)
- **Android Studio** (or at least Android SDK + emulator / physical Android device)
- (Optional) Xcode + iOS device/simulator for iOS builds
- A **Google account** for Firebase

---

## 2. Clone / Open the Project

From your home directory:

```bash
cd C:\Users\Ahmadudu\teehub_autos
flutter pub get
```

If `flutter` is not recognized, install Flutter from the official docs and restart your terminal.

---

## 3. Create Firebase Project

1. Go to Firebase console.
2. Create a new project, e.g. **`teehub-autos`**.
3. In **Build → Authentication → Sign-in method**:
   - Enable **Email/Password**
   - Enable **Google** sign-in and set your support email

---

## 4. Add Android App to Firebase

1. In Firebase project → **Project settings → Your apps → Android**.
2. Register a new Android app:
   - **Android package name**: `com.teehubautos.app`
     - If you change this, you must also update the package name in `android/app/src/main/AndroidManifest.xml` and `android/app/build.gradle`.
3. Download the generated `google-services.json`.
4. Place it in:

```text
android/app/google-services.json
```

5. Add SHA keys (for Google sign-in to work properly):
   - In a terminal:

   ```bash
   cd C:\Users\Ahmadudu\teehub_autos
   keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore -storepass android -keypass android
   ```

   - Copy the **SHA-1** (and SHA-256) into Firebase Android app settings.

---

## 5. Android Gradle Configuration

These are usually already correct in a Flutter project, but verify:

In `android/build.gradle`:

```gradle
dependencies {
    classpath "com.google.gms:google-services:4.4.1"
}
```

In `android/app/build.gradle` (bottom of file):

```gradle
apply plugin: "com.google.gms.google-services"
```

Save files after changes.

---

## 6. (Optional) Add iOS App to Firebase

If you want to run on iOS:

1. In Firebase project → **Project settings → Your apps → iOS**.
2. Register an iOS app:
   - Bundle ID: `com.teehubautos.app` (or match your `Runner` bundle id).
3. Download `GoogleService-Info.plist`.
4. Add it to `ios/Runner/` via Xcode.

---

## 7. Run the App

From the project root:

```bash
cd C:\Users\Ahmadudu\teehub_autos
flutter pub get
flutter run
```

Select an emulator or physical device when prompted.

---

## 8. What to Expect

- The app opens on the **Midnight Drive** login screen.
- **Email/password**:
  - Enter a new email + password → use **“Sign up”** to create an account.
  - Use **“Continue”** on the login screen to sign in with that account.
- **Google sign-in**:
  - Tap **“Continue with Google”**.
  - You should see the Google account picker and, on success, land on the **Home** screen.

From there you can:

- Explore the **Home** screen with dark chrome and featured cards.
- Go to **Browse** via bottom nav to see the Premium Minimalist car grid.
- Tap a car to see the **Car detail** page with sticky action bar.

---

## 9. Common Issues

- **Firebase initialization error**:
  - Check that `google-services.json` is in `android/app/`.
  - Run `flutter clean && flutter pub get` then `flutter run` again.
- **Google sign-in fails**:
  - Ensure Google sign-in is enabled in Firebase Auth.
  - Make sure SHA-1 / SHA-256 fingerprints are added in Firebase Android settings.
  - Check that your package name in Firebase matches the app’s package name.

Once this is working, you can extend the app with real Firestore data, filters, and the rest of the TeeHub Autos features. 

