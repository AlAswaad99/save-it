# 04. Mobile app (Flutter)

One Flutter app for iOS 16+ and Android 9+ (API 28+) (NF-01). Customer mode and Business mode share the codebase; which one the app opens depends on the role of the logged-in user.

## 1. Packages

Use the latest stable versions at project start, and pin them in `pubspec.lock`.

| Purpose | Package |
|---|---|
| Backend | `supabase_flutter` |
| State | `flutter_riverpod`, `riverpod_annotation`, `riverpod_generator` |
| Routing | `go_router` |
| Models | `freezed`, `freezed_annotation`, `json_serializable` |
| Location | `geolocator` |
| Directions, links | `url_launcher` |
| Photos | `image_picker`, `flutter_image_compress` |
| Images | `cached_network_image` |
| QR | `qr_flutter` (show), `mobile_scanner` (scan) |
| Push | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` (to show notifications while the app is open) |
| Crashes | `firebase_crashlytics` |
| Local storage | `shared_preferences` (basket, area), `flutter_secure_storage` (account-scoped pickup passes) |
| Connectivity | `connectivity_plus` |
| Files | `path_provider`, `share_plus` (report download) |
| Formatting, l10n | `intl`, `flutter_localizations` (`gen-l10n`) |
| Lints and tests | `flutter_lints` (strict set in `analysis_options.yaml`), `mocktail` |

Do not add analytics, payment or maps SDKs (they are out of scope).

## 2. Folder structure (feature-first)

```
app/lib/
├── main.dart                   # reads FLAVOR from --dart-define-from-file, calls bootstrap()
├── bootstrap.dart              # Firebase, Supabase, Crashlytics, ProviderScope
├── core/
│   ├── config/                 # Env (from --dart-define-from-file), flavor
│   ├── router/                 # app_router.dart, route names, redirects
│   ├── theme/                  # tokens, ThemeData, text styles
│   ├── widgets/                # buttons, cards, badges, empty/error/loading, offline banner
│   ├── errors/                 # AppException, SIxxx → message map
│   ├── supabase/               # client provider, rpc helper
│   ├── push/                   # FCM init, token upsert, tap routing
│   └── utils/                  # money (AED), time (Asia/Dubai display), validators
├── l10n/app_en.arb
└── features/
    ├── onboarding/             # walkthrough (C-29)
    ├── auth/                   # email-first sign-in, code, complete profile, session, business login, terms
    ├── location/               # permission explainer, area picker, current origin
    ├── discovery/              # explore list, filters, search
    ├── restaurant/             # restaurant page, item sheet
    ├── basket/                 # basket state + screen, confirm reservation
    ├── orders/                 # orders list, details, pickup pass, offline cache
    ├── profile/                # profile, edit, delete account, legal
    ├── notifications/          # push handling and route validation
    └── business/
        ├── shared/             # shared business UI
        └── today/  pickup_window/  listings/  orders/  scan/  reports/  account/
```

Use the [engineering conventions](engineering-standards.md) for each feature. Create layers as needed.

- `domain/` holds immutable values, models and repository contracts.
- `data/` implements the contracts and provides storage, gateways and adapter providers.
- `application/` coordinates operations with Riverpod controllers, queries and mappers.
- `presentation/` renders screens and widgets, handles navigation and keeps temporary UI state.

Screens never call Supabase directly.

## 3. Flavors and config (no Mac)

- **Two flavors:** `dev` and `prod`.
  - **Android:** real `productFlavors` (`dev` and `prod`), each with its own application ID and `google-services.json` under `android/app/src/{flavor}/`.
  - **iOS:** a single Runner target with no extra schemes, because those need Xcode. Codemagic sets the bundle ID and display name before each build (see `13-ci-cd.md` §4). iOS builds never pass `--flavor`.
- **Env files:** `app/env/{dev,prod}.json` hold `FLAVOR`, `SUPABASE_URL` and `SUPABASE_ANON_KEY`, and are loaded with `--dart-define-from-file`.
  - The files are git-ignored; `env/example.json` is committed.
  - Pipelines write them from secrets.
  - `FILE_LOG` writes an on-device log (`save-it.log`) that Profile can export. `true` turns it on, `false` turns it off. When the key is omitted, dev is on and prod is off. A prod build with the log uses `"FILE_LOG": "true"` in `app/env/prod.json`. While it is on, the log records every redirect decision and the route that results, navigator pushes and pops, every Riverpod state add and update, the session, lifecycle, crashes, and every Supabase request and response: URL, headers, and body. Shaking the phone opens the share sheet for that file. Profile also has Export logs. An exported file therefore contains the anon key, the session token, and any login code from that session.
- **App name:** "Save It" in the app, the stores, and emails (Q-04). Dev builds are "Save It Dev". Both platforms are built now. On-device acceptance waits until a test phone is available.
- **Firebase:** initialised in Dart with `lib/firebase_options_dev.dart` or `lib/firebase_options_prod.dart` (generated by `flutterfire configure`), picked by `FLAVOR`. Android also keeps `google-services.json` per flavor. The iOS `GoogleService-Info.plist` copies in `app/ios/config/{dev,prod}/` are used only to upload Crashlytics symbols. None of these files are secret.

## 4. Routes and screens

| Route | Screen IDs | Guard | Req |
|---|---|---|---|
| `/splash` | C-01 | — | — |
| `/welcome` | C-29 (3 slides) | first launch only | CA-19 |
| (sheet over `/explore`) | C-02 | after the walkthrough, or when no origin is saved | CA-02 |
| `/area` | C-03 | — | CA-02 |
| `/explore` (tab) | C-04, C-05, C-06, C-07 | — | CA-06, CA-07 |
| `/restaurant/:id` | C-08, C-09 (sheet), C-10 (dialog) | — | CA-08–CA-10 |
| `/basket` | C-11, C-12 (sign-in gate sheet when guest) | — | CA-10, CA-12 |
| `/auth/email` → `/auth/code` → `/auth/profile` | C-14, C-15, then C-13 only for new emails | guest, or signed in with an incomplete profile | CA-03, CA-04 |
| `/checkout` | C-16, C-17 | customer | CA-11, CA-12 |
| `/orders` (tab) | C-20 (guest variant shows the sign-in prompt) | — | CA-14 |
| `/orders/:id` | C-19 (reserved) or C-21 | customer | CA-13, CA-14 |
| `/profile` (tab) `/profile/edit` | C-22 (with guest variant), C-23, C-24 (with active-order state) | — | CA-05 |
| `/dev/gallery` | — | dev flavor only. Profile links here. Not registered in prod | NF-09 |
| `/business/login` `/business/terms` | B-01, B-02 | — | BM-01 |
| `/business/today` | B-03 (with window-not-set and suspended states), B-04 | restaurant | BM-02, BM-12 |
| `/business/listings` `/business/listings/new` `/:id` `/business/listings/repeat` | B-05–B-08 | restaurant | BM-03–BM-06 |
| `/business/orders` `/:id` | B-09–B-11 | restaurant | BM-08, BM-10 |
| `/business/scan` `/business/scan/code` `/business/scan/result` | B-12–B-14 | restaurant | BM-09 |
| `/business/reports` | B-15 | restaurant | BM-11 |
| `/business/account` | B-16 (Log out returns to `/explore` as a guest) | restaurant | BM-01 |

**Redirect rules:**
- A restaurant user is always sent to `/business/*`.
- A customer is never sent there.
- A logged-in restaurant user who hasn't accepted the terms is sent to `/business/terms`.
- A signed-in customer with an incomplete profile is sent to `/auth/profile` before anything that needs an account.
- A guest who taps Reserve sees C-12, and returns to `/checkout` after signing in. The basket is kept. The same return-to-origin applies when sign-in starts from Orders or Profile.

## 5. Behaviour notes

- **Location (CA-02):**
  - Ask permission after the explainer screen.
  - If permission is denied, or no position arrives within 8 seconds, go to the area picker.
  - Store the chosen origin (GPS or area) and show it in the Explore header. The area list starts with Current location, which stores a GPS origin again.
  - Refresh the GPS position on app resume if it is older than 10 minutes.
- **Explore (NF-03):** a single `nearby_restaurants` call, then pull-to-refresh. Show skeleton cards while loading and use cached logos. Target: list on screen within 3 seconds on 4G. `logo_url` and `photo_url` are storage object paths; the app builds the public URL. While the phone is offline, Explore and the restaurant page keep the last result from this session and show "No internet connection. Showing what was last loaded."
- **Basket (CA-10):**
  - Riverpod notifier, saved to `shared_preferences` so it survives restarts.
  - Holds `restaurant_id` and `{listing_id, qty, name, price}`.
  - When the restaurant page loads, the basket is checked again against current stock and limits.
- **Reserve (CA-11):** call `reserve_order`.
  - On SI005 or SI006, highlight the item named in `detail.listing_id`, update its available quantity, and show C-17.
  - On SI002, show C-26.
- **Pickup pass (CA-13):**
  - The QR payload is `saveit:v1:{pickup_token}`. The token is 32 hex characters from `reserve_order` and is not the six-character code. The logo sits in the centre. Error correction is high so the logo can be covered. A pass with no token still shows the typed code.
  - After a successful reservation and on every orders refresh, the app stores the pass in account-scoped secure storage. It keeps active orders only, with code, pickup token, restaurant name, address, lat/lng, window, items and total. A refresh keeps a token the server does not send again.
  - When offline, `/orders/:id` shows the cached pass with the offline banner.
  - The countdown uses the stored `window_end` and server time when available. Refresh status at closing.
  - The active list loads independently. The Past tab uses `my_orders_page` with a timestamp and ID cursor. A failed page keeps existing rows and offers a retry.
  - Legacy tokens become available only after matching an active order ID and code returned for this customer.
- **Profile (CA-05):** a signed-in customer updates `full_name` and `phone` on their own `profiles` row. The phone is E.164. A number typed with `+` or `00` keeps that country code. A 9-digit number, or one that starts with 971, is a UAE number. Any other number keeps the country code in the digits. Email stays read-only. Terms, privacy, and the support address from `public_settings` open from the profile. The same screen opens Business mode login.
- **Business login (BM-01):** the code is sent with sign-up disabled. A customer email is signed out after the code and does not stay in Business mode. The first restaurant login stays on `/business/terms` until `accept_restaurant_terms`. The terms page stays empty until Arise sends the document.
- **Session (CA-04):** Supabase refreshes tokens automatically. The 30-day inactivity timeout is configured in Supabase Auth (Pro). When the session expires, the app returns to the guest state and keeps the basket.
- **Push (CA-15, BM-07):**
  - Ask for permission after the first reservation (C-18). The choice is remembered in `shared_preferences` as `notification_prompt_seen`, so the prompt is not shown again. Allow saves the FCM token. Not now does not ask the operating system. Restaurants are asked at first login.
  - Save the FCM token with `device_tokens`; delete it on logout.
  - While the app is open, show notifications with `flutter_local_notifications` on the Android channel `orders` ("Orders", high importance). That channel is also the FCM default, so a background message uses it. The plugin does not ask for permission when it starts. The prompt after the first reservation calls `FirebaseMessaging.requestPermission`, which is the Android 13 notification permission.
  - Tapping a notification, including one that opened the app from a killed state, opens the screen named in its data payload: `{route: "/orders/<id>"}` or `{route: "/business/orders/<id>"}`. Any other route is ignored.
- **Photos (BM-03):**
  - Take a photo or choose one from the gallery.
  - Compress to max 1200 px, JPEG quality 80, then upload to `listing-photos/{restaurant_id}/{uuid}.jpg`.
  - Listings without a photo show a default image by category.
- **Delete account (CA-05):** Profile asks for confirmation (C-24), then calls `delete-account`. SI060 opens the active-order dialog, and View order opens `/orders/{order_id}`. After a deletion the app signs out to Explore. Past orders keep their amounts and show "Deleted customer".
- **Suspended restaurant (BM-12):** `today_summary` returns the restaurant status. When suspended, show the banner and disable Add listing, Repeat yesterday and Publish; scanning and orders still work.
- **Orders (BM-08, BM-10):** today's orders, newest first, filtered by status. A reserved order opens the cancel sheet. The reason is required, and Other needs a note. Today shows `cancellation_warning` as a banner. The banner does not name the counts; those stay in `app_settings`.
- **Scan (BM-09):**
  - `mobile_scanner` with a torch toggle.
  - Accept only the `saveit:v1:` prefix, and stop scanning after the first match. Send that whole payload to `confirm_pickup`.
  - Manual entry is the six-character code. It is case-insensitive and ignores spaces.
  - The result screen shows success, SI030, and SI031–SI035. SI030 and SI035 are the returned `{error}` payloads. SI031–SI034 are the raised errors. Too early uses `starts_at` from SI034.
- **Reports (BM-11, B-15):** start at the Dubai month from `today_summary.date`. Previous and next month controls stop at the current month. Pull down to refresh. Show the AED totals from `payout_summary` unchanged and list collections newest first by date, code and sale. The commission amount covers all saved rates in the month. A successful pickup invalidates the report.
  - Download PDF and Download CSV use an authenticated GET to `payout-report` with the selected month and format. Keep the response as bytes, check the MIME type, then write a temporary file and open the native share sheet. The pressed button anchors the sheet on tablets.
- **Restaurant account (BM-01, B-16):** the header account button opens the signed-in restaurant's read-only address, manager phone, login email and weekly opening hours. Adjacent days with identical hours are grouped. The contact link uses the support address from public settings. Log out uses the app session sign-out flow and returns to guest Explore, even when the account details could not be loaded.
- **Accessibility (NF-09):**
  - Text follows the system text size, limited to 1.3× only where the layout would break.
  - All buttons have semantics labels.
  - Colour contrast meets AA (checked in T11.3). Primary and accent fills stay `#5B7B3A` and `#B5543A` with white text. Text on the off-white background uses `#587738` and `#B15239`, because the brand hexes sit just under 4.5:1 there. Secondary text is `#6B635C`. Type is Titillium Web (regular, semibold, bold). The logo is `La Logo.png`.
- **Permissions strings:**
  - iOS needs `NSLocationWhenInUseUsageDescription`, `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`.
  - Android 13+ needs `POST_NOTIFICATIONS` (requested at runtime).
- **Prices:** shown as `AED 15.00 incl. VAT`. Prices are VAT-inclusive (Q-02).
- **Supplied copy and art** live in `docs/businessrules-and-contents/`. Use these strings rather than placeholder copy:
  - Walkthrough (C-29), with the illustrations named beside them: "Save food, Save money!" and "Join many others in reducing food waste as food venues around Abu Dhabi share their surplus food every evening at a discounted rate! Why let good food go to waste?" (`Cycle.png`); "Make your reservation" and "Select what you want and get a unique pick up code, in just a few taps!" (`La point.png`); "Collect and pay at location" and "Simply go to your selected food venue, show your unique code between the pick up time & collect your order!" (`La pay.png`).
  - Location sheet (C-02): "See food venues near you." and "Allow location to see all the food venues with discounts available today!" (`image_7e411891.jpg`).
  - Empty explore list: "Find food venues near you".
  - Too early (B-14): "Pick up starts at {time}. Come back again soon!"
  - Logo: `La Logo.png`.
- **Support:** `contact@arisehub.org` (BR-19). Terms and the privacy policy are still to come from Arise Ltd. (BR-17, BR-18). Link the screens, and leave the pages empty until those documents arrive.
- **Times:** shown in Asia/Dubai time, 24-hour.
