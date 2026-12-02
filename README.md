# Jaipur Pharmacy Pickup App (Demo)

A demo Flutter Android application for a Jaipur neighbourhood pharmacy (*Johari Bazar, Jaipur*). Customers can browse over-the-counter (OTC) essentials, search items, manage an offline pickup cart, and reserve an in-store counter pickup slot.

> **Demo Notice:** This app is a portfolio/demo project only. There are no real payments, no medical advice or patient data, and no real prescriptions. All products are fictional OTC items priced in Indian Rupees (₹).

---

## Features

- **Mock Sign-In & Persistent Session:** Sign in with any valid email address and a password of 6+ characters. Session state is remembered locally in SQLite, with a Sign-Out confirmation dialog.
- **OTC Catalogue (Grid & List Views):** Browse 10 OTC products with category filter chips, pull-to-refresh, and grid/list layout toggle.
- **Instant Search:** Filter OTC products by English or Hindi name and category.
- **Product Details:** View pack size, category, availability badge, INR pricing (`₹`), full description, and quantity selector.
- **Offline Pickup Cart:** Add, increment, decrement, or remove items with live subtotal calculation in `₹`, persisted locally in SQLite.
- **Validated Pickup Form:** Enter customer name, 10-digit Indian mobile number, and future pickup date/time slot to submit a pickup reservation.
- **My Requests:** View submitted in-store pickup slips with confirmation IDs (`JPR-1001+`), status chips, and itemized totals.
- **Offline Support:** Catalogue products, cart items, auth session, and pickup requests are cached in SQLite (`sqflite`) so the app continues to work without internet.
- **Bilingual Localization (EN / हिं):** Full English and Hindi UI and product translations via `flutter gen-l10n` ARB files with an in-app language switcher.
- **Material 3 Light & Dark Themes:** Warm teal and terracotta Material 3 palette with a theme toggle.
- **Accessibility:** TalkBack `Semantics` labels on buttons, product images, quantity controls, and navigation actions.

---

## Architecture Overview

The project follows a layered **MVVM + Repository** architecture using **Riverpod** and **GoRouter**:

```text
lib/
├── app.dart                          # MaterialApp.router, M3 light/dark theme, l10n
├── main.dart                         # ProviderScope bootstrap
├── l10n/                             # English & Hindi ARB files + generated localizations
├── data/
│   ├── models/                       # JSON-serializable DTOs (ProductDto, CartItemDto, etc.)
│   ├── services/
│   │   ├── mock_dio_adapter.dart     # Local Dio HttpClientAdapter mocking backend endpoints
│   │   ├── pharmacy_api_service.dart # Dio API client
│   │   └── local_database_service.dart # SQLite (sqflite) schema & queries
│   └── repositories/                 # Repository implementations with offline cache fallback
├── domain/
│   ├── models/                       # Clean immutable domain entities
│   └── repositories/                 # Repository contracts
└── presentation/
    ├── core/                         # Router (auth redirect + bottom tabs), theme, formatters, shared widgets
    └── features/                     # 7 feature modules (auth, catalogue, search, product_details, cart, pickup_form, my_requests)
        └── <feature>/
            ├── view_models/          # Riverpod StateNotifiers / Providers
            └── views/                # Screen widgets
```

---

## How to Run

1. **Prerequisites:** Flutter SDK (stable, Dart 3), Android SDK.
2. **Install dependencies & generate l10n:**
   ```bash
   flutter pub get
   ```
3. **Run on an Android device or emulator:**
   ```bash
   flutter run
   ```

---

## How to Run Tests

Run static analysis and all unit, widget, and golden tests:

```bash
flutter analyze
flutter test
```

To regenerate golden image snapshots (if UI changes intentionally):

```bash
flutter test --update-goldens
```

To run the end-to-end integration test on a connected Android device or emulator:

```bash
flutter test integration_test/app_test.dart
```

---

## How to Build the APK

To build a release Android APK (signed locally via `android/key.properties`, or fallback debug signing when `key.properties` is absent in CI):

```bash
flutter build apk --release
```

Output path:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Screenshots

Place captured device screenshots inside the [`screenshots/`](screenshots/) folder:

| Sign-In | Catalogue | Product Details |
| --- | --- | --- |
| ![Sign-In](screenshots/sign_in.png) | ![Catalogue](screenshots/catalogue.png) | ![Product Details](screenshots/product_details.png) |

| Cart | Pickup Form | My Requests |
| --- | --- | --- |
| ![Cart](screenshots/cart.png) | ![Pickup Form](screenshots/pickup_form.png) | ![My Requests](screenshots/my_requests.png) |
