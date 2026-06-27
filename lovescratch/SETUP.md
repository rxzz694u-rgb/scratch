# LoveScratch — Setup Guide (Foundation Build)

This is a **hand-written foundation**, not output from `flutter create` — I
don't have the Flutter SDK available in my execution environment, so I
couldn't run or compile-check this myself. Treat the first setup step
below as mandatory, not optional, before you assume anything is broken.

## What's included in this pass

- Data models: `AppUser`, `Couple`, `Activity`, `DailyCard`
- Services: `AuthService`, `CoupleService`, `DailyCardService`
- Riverpod providers wiring it all together (`providers.dart`)
- Custom scratch-card engine (`ScratchPainter` + `ScratchCard` widget) —
  built from scratch with `CustomPainter`, not a third-party package
- 6 themes (Romantic Pink, Midnight Black, Lavender, Ocean Blue,
  Valentine's Edition, Anniversary Gold)
- Home screen: today's card, streak, countdown, partner status, love points
- Auth screen (sign up / sign in)
- Couple-linking screen (generate or redeem invite code)
- Firestore security rules
- 19 seed activities across all 4 categories + a Node seed script

## What's NOT yet built (next passes)

- Achievement system & badges
- Calendar view
- Statistics screen
- Notification handling (FCM token refresh, message handlers)
- Admin dashboard
- Memory gallery, mood tracker, journal (premium features)
- Sound effects / Lottie animations (hooks exist, assets don't)
- iOS/Android platform folders (created by `flutter create`, step 1 below)

---

## Step 1 — Create the real Flutter project shell

I could not run `flutter create` myself. Do this once, locally:

```bash
flutter create --org com.dxinr lovescratch
cd lovescratch
```

This generates `android/`, `ios/`, `web/`, and a default `lib/main.dart`
plus `pubspec.yaml` — all the platform plumbing I can't hand-write
reliably (Gradle files, Info.plist, etc).

Then:

1. **Delete** the generated `lib/main.dart` and the generated
   `pubspec.yaml`'s `dependencies:` block.
2. **Copy in** every file from this build's `lib/` folder into your new
   project's `lib/` folder, preserving the subfolder structure
   (`models/`, `services/`, `screens/auth/`, `screens/home/`,
   `widgets/`, `theme/`, `utils/`).
3. **Replace** your new `pubspec.yaml`'s dependency list with the one I
   wrote (keep the `name:`, `flutter create` already set that correctly).

## Step 2 — Verify it compiles

```bash
flutter pub get
flutter analyze
```

Fix anything `flutter analyze` flags — since I couldn't run this myself,
there may be small issues (an unused import, a type mismatch) that a
real compiler will catch immediately and a human eye might miss. Treat
analyzer output as ground truth over my comments.

## Step 3 — Firebase project setup

1. Create a Firebase project at https://console.firebase.google.com
2. Enable **Authentication** -> Email/Password provider
3. Enable **Cloud Firestore** -> start in production mode
4. Enable **Cloud Storage**
5. Enable **Cloud Messaging**
6. Install the FlutterFire CLI and run the configure wizard from your
   project root:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This generates `lib/firebase_options.dart` and wires up
   `android/app/google-services.json` +
   `ios/Runner/GoogleService-Info.plist` automatically.
7. In `lib/main.dart`, uncomment the `firebase_options.dart` import and
   the `options: DefaultFirebaseOptions.currentPlatform` line — both are
   commented out right now since that file doesn't exist until you run
   step 6.

## Step 4 — Deploy Firestore security rules

```bash
firebase deploy --only firestore:rules
```

(Requires `firebase-tools`: `npm install -g firebase-tools`, then
`firebase login` and `firebase init` to link this folder to your project
if you haven't already. Point it at `firestore/firestore.rules`.)

## Step 5 — Seed the activities collection

```bash
cd firestore
npm install firebase-admin
# Place serviceAccountKey.json here (see comment at top of seed script)
node seed_activities.js
```

Without this step, `DailyCardService` will throw "No active activities
found" — the home screen has nothing to assign as today's card.

## Step 6 — Run it

```bash
flutter run
```

---

## Design notes / why things are built this way

- **Scratch mechanic**: rather than depend on the `scratcher` package
  (which has had maintenance gaps historically), I built the foil +
  erase + glitter system directly on `CustomPainter` with
  `BlendMode.clear` inside a `saveLayer`. This gives full control over
  the metallic gradient, sheen lines, and particle physics, and avoids
  a dependency risk for a feature this central to the app.
- **Streak logic**: the streak only increments the moment *both*
  partners have scratched the same day's card — this matches the spec's
  "shared streak" requirement. It's handled inside a Firestore
  transaction in `DailyCardService.markScratched` to avoid race
  conditions if both partners complete it within the same second.
- **Invite codes**: 6-character codes excluding visually-ambiguous
  characters (`0`, `O`, `1`, `I`), generated with collision-retry logic
  and validated via a Firestore transaction so a code can't be redeemed
  twice.
- **Daily card creation**: uses the date string (`yyyy-MM-dd`) as the
  Firestore document ID under each couple, so "does today's card exist"
  is a direct document read, not a query — cheaper and naturally
  prevents duplicate cards for the same day.

## Honest limitations to flag

- I have not compiled or run any of this code. Flutter/Dart syntax
  errors are possible despite care taken; `flutter analyze` will catch
  them quickly.
- The reveal-percentage estimate in `ScratchCard` samples a coarse grid
  rather than reading actual pixel alpha — it's a deliberate
  performance tradeoff, but tune `gridStep` in
  `scratch_card.dart` if the threshold feels off on real devices.
- Push notification handlers (foreground/background FCM listeners) are
  not wired up yet — `firebase_messaging` is a dependency but unused
  beyond the token field on `AppUser`.
