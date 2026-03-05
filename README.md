# TeeHub MVP

TeeHub MVP is a Flutter-based automotive marketplace prototype focused on premium inventory discovery, modern UX, and Firebase-powered authentication.

This project is designed as a production-style MVP foundation for:
- dealer and private vehicle listing workflows,
- buyer-side search and discovery experiences,
- scalable Firebase-backed auth and app configuration.

## Core Features

- Authentication
  - Firebase initialization with generated platform options.
  - Email/password authentication flow.
  - Google Sign-In integration for web/mobile targets.

- Inventory Discovery
  - Responsive browse catalog (grid adapts across screen sizes).
  - Search by model/year/location.
  - Body type filters (Sedan, SUV, Coupe, Truck, Hatchback, Convertible).
  - Sorting options (recommended, price, mileage, newest year).
  - Empty-state handling and filter reset.

- Listing Experience
  - Listing cards with pricing and summary metadata.
  - Detail screen with key specs and structured listing information.
  - CTA shell for compare/contact actions.

- Product UX Foundation
  - Consistent visual theme and reusable typography/colors.
  - Bottom navigation architecture for Home/Browse/Compare/Saved/Profile.
  - Animated tab transitions and integrated discovery flows.

## Tech Stack

- Flutter + Dart
- Firebase Core / Auth / Firestore / Storage / Messaging / Analytics
- Google Sign-In

## Project Structure

- `lib/presentation/` UI screens and widgets
- `lib/data/` service layer (auth)
- `lib/core/` shared theme/constants
- `lib/routes/` app routing
- `android/`, `ios/`, `web/` platform scaffolding and Firebase app configs

## Local Setup

1. Install Flutter SDK (stable channel).
2. From project root:

```bash
flutter pub get
```

3. Ensure Firebase is configured for your target platforms:
   - `lib/firebase_options.dart`
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
4. Run:

```bash
flutter run -d chrome
```

## Current Scope

This is an MVP foundation and includes demo inventory data for product flow validation.
Next planned iterations:
- production-grade compare/saved flows,
- live Firestore-backed listing data,
- expanded seller workflows and media upload pipeline,
- tighter analytics and lifecycle instrumentation.
