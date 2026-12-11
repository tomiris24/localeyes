# LocalEyes

Choose the right local guide, not just any guide.

LocalEyes is a marketplace that connects travellers with independent local
guides in Almaty, built in Flutter.

Everything runs on the phone. The demo data is JSON in `assets/mock/` and
`lib/data/mock_backend.dart` plays the part of the server: it holds the rows,
applies the rules (a guide cannot book their own tour, a review needs a
confirmed booking) and writes anything that is created to the phone, so it is
still there after the app is killed. There is no account to register for and
nothing to start before `flutter run`.

Author: Tomiris Suleimenova, Narxoz University.

---

## The problem

* **Travellers** can find guides easily, but they cannot *choose* one. Profiles
  all look the same and never say the things that actually matter: difficulty,
  real group size, walking time, how good the guide's English really is.
  Travellers spend a median of 2 hours picking a guide, and 27% spend 5–24 hours.
* **Independent guides** have no steady flow of clients. 8 out of 8 independent
  guides lose a median of 4 days a month, which is about **$280 of lost income**,
  and spend up to 24 hours a week looking for clients on Instagram and TikTok.

So the app is built around one job: help the traveller **choose**, and help the
guide **fill empty dates with clients they can trust**.

## Who it is for

* **Travellers** — independent travellers aged 23–35 who search on Instagram,
  TikTok and Google Maps, read reviews, and still cannot tell which guide fits
  their interests, pace, language and group size.
* **Guides** — independent guides in Almaty and Worldwide, 23–40 years old, 1–7 years of experience, speaking RU / EN / KZ.

---

## Screens

| Discovery feed | Tour detail | Tour detail on a tablet |
| --- | --- | --- |
| ![Feed](docs/screenshots/01-feed.png) | ![Detail](docs/screenshots/02-detail.png) | ![Tablet](docs/screenshots/03-detail-tablet.png) |

1. **Explore** — search field, category chips, the matching card, and a grid of
   tour cards.
2. **Tour detail** — cover photo with a bookmark badge, title, star rating,
   price, category badges, three tabs (About / Route / Reviews), honest tour
   facts, the guide, dates, group size, and a sticky "Add to cart" bar.
3. **Saved** — everything the bookmark badge collected.
4. **Profile** — the traveller's own profile, interests and safety settings.
5. **Cart** — what was added from the detail screen, with the booking request.
6. **Sign in / Create account** — the first screen of the app when nobody is
   signed in, and where "Log out" on the profile leads back to. One form with
   two modes, full validation, a terms checkbox and a role dropdown.
7. **Locals** — the people who live here, with availability filters, their
   profiles and a meetup request form.
8. **Catalog** — the same items as a lazy list or a 2-column grid, with
   pull-to-refresh, swipe-to-delete, undo and an empty state (reached from the
   grid button in the Explore app bar).
9. **Cart** — what the badge counts: every added tour, a delete button on each
   row, the total, and "Clear All".

## Interactive features (StatefulWidget + setState)

| Feature | Where |
| --- | --- |
| Bookmark badge with a press animation | `lib/widgets/bookmark_badge.dart` |
| Category filter chips | `lib/screens/discovery_screen.dart` |
| Live search field | `lib/screens/discovery_screen.dart` |
| Matching quiz (3 questions) that filters the feed | `lib/widgets/match_sheet.dart` |
| About / Route / Reviews tab toggle | `lib/screens/tour_detail_screen.dart` |
| Group size stepper that recalculates the total price | `lib/screens/tour_detail_screen.dart` |
| Date picker chips | `lib/screens/tour_detail_screen.dart` |
| Bottom navigation with the centre action | `lib/widgets/app_bottom_nav.dart` |
| Sign in / sign up switch, live validation, password visibility, terms checkbox, role dropdown | `lib/screens/auth_screen.dart` |
| Catalog list / grid toggle, pull-to-refresh, swipe-to-delete with undo | `lib/screens/catalog_screen.dart` |
| Search that waits 300 ms after the last keystroke before filtering | `lib/screens/discovery_screen.dart`, `lib/screens/locals_screen.dart` |
| Global cart: add-to-cart toggles, live app-bar badge, total, Clear All | `lib/state/cart_controller.dart` |
| Photo from the camera or the library, uploaded as the tour's cover | `lib/screens/tour_editor_screen.dart` |

Saved tours and saved locals live in one `ChangeNotifier`
(`lib/state/app_state.dart`), the cart in another
(`lib/state/cart_controller.dart`), and both are provided above
`MaterialApp` — so a bookmark or an added tour reacts the same way on every
screen. See [State](#state-one-store-per-thing-all-provider).

## Navigation

The app has one root screen with a `BottomNavigationBar` and pushes a detail
screen on top of it.

### Root screen — four tabs

`lib/screens/home_shell.dart` holds the selected tab index in a
`StatefulWidget` and swaps the body with `setState`:

| Tab | Screen | What it shows |
| --- | --- | --- |
| 1 · Explore (feed) | `discovery_screen.dart` | 7 tours as cards with a photo, title, category and price per person |
| 2 · Saved (favourites) | `saved_screen.dart` | the tours the bookmark badge collected |
| 3 · Profile | `profile_screen.dart` | the traveller's profile, interests and settings |
| 4 · Locals | `locals_screen.dart` | the people who live here and are up for meeting |

The four tabs sit inside an `IndexedStack`, so they are built once and kept
alive. Switching tabs — or coming back from the detail screen — does **not**
rebuild them: the search text, the category chip and the scroll position are
exactly where they were left.

### Pushing the detail screen with the object

Tapping a card calls `Navigator.push` and hands the **whole `Tour` object** to
the next screen as a constructor argument, so the detail screen already has the
title, summary, photo, price and category and never has to look them up again:

```dart
// lib/screens/discovery_screen.dart
void _openTour(Tour tour) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => TourDetailScreen(tour: tour),
    ),
  );
}
```

```dart
// lib/screens/tour_detail_screen.dart
class TourDetailScreen extends StatefulWidget {
  const TourDetailScreen({super.key, required this.tour});

  final Tour tour; // the complete object that was passed in
```

The Saved tab pushes the same screen the same way, so a tour opens identically
from either tab.

### Two ways back, both `Navigator.pop`

1. **The AppBar arrow.** `TourDetailScreen` has an `AppBar` with the tour title.
   Because the screen was pushed onto the navigator, Flutter adds the back arrow
   automatically and it calls `Navigator.pop` for us.
2. **The in-body button.** At the bottom of the detail screen there is a
   "Back to tours" button:

```dart
OutlinedButton.icon(
  onPressed: () => Navigator.of(context).pop(),
  icon: const Icon(Icons.arrow_back_rounded, size: 19),
  label: const Text('Back to tours'),
)
```

Both return to the tab that opened the screen without restarting it. Saved
tours and the cart live in the shared `AppState`, and the tabs survive in the
`IndexedStack`, so anything bookmarked or added to the cart on the detail screen
is already visible when the screen pops.

`test/layout_overflow_test.dart` checks all of this: that a tap pushes
`TourDetailScreen` carrying the right tour data, that both back buttons pop it,
and that a search typed before opening a tour is still in the field afterwards.

## Dynamic lists, grids and touch gestures

The catalog screen (`lib/screens/catalog_screen.dart`) shows the same data two
ways and answers to three gestures.

| Piece | How it is built |
| --- | --- |
| **List feed** | `ListView.separated` — avatar icon, title, category tag, star rating and price per row, with a 1 px `Divider` from `separatorBuilder` |
| **Grid catalog** | `GridView.builder`, `crossAxisCount: 2`, `childAspectRatio: 0.72` |
| **Toggle** | an `IconButton` in the `AppBar` that flips `CatalogView` with `setState` |
| **Pull-to-refresh** | `RefreshIndicator` → `await Future.delayed(1500 ms)` → `_items.insert(0, …)` |
| **Swipe-to-delete** | `Dismissible` with `key: ValueKey(item.id)`, `endToStart`, red background with `Icons.delete` — in **both** the list and the grid |
| **Undo** | a floating `SnackBar` whose action does `_items.insert(index, item)`, so the item lands back on its old row, not on top |
| **Empty state** | `EmptyState` with "Catalog is Empty" and a "Reset Catalog" button that re-seeds the data |

Both builders are lazy on purpose. A `Column` inside a `SingleChildScrollView`
builds every row up front and keeps them all in memory; `ListView.separated`
and `GridView.builder` only build what is on screen plus a small cache, which
is what keeps a long catalog cheap on a phone.

The `ValueKey` is built from the item **id**, never from the index: with an
index key Flutter would animate away the wrong row once the list shifted after
a removal.

Both lists use `AlwaysScrollableScrollPhysics` and the empty state is itself a
`ListView`, so pull-to-refresh still works when the catalog is short or empty.

`test/catalog_test.dart` covers all of it: the divider and the grid delegate,
the 1500 ms refresh landing at index 0, a swipe in each view, the undo coming
back at the original position, and the empty state with its reset.

## State: one store per thing, all `provider`

Every piece of shared state is a `ChangeNotifier`, and `main.dart` puts them
all above `MaterialApp` in one `MultiProvider`, so every pushed route sees the
same objects.

```dart
// lib/main.dart
return MultiProvider(
  providers: <ChangeNotifierProvider<ChangeNotifier>>[
    ChangeNotifierProvider<DataStore>.value(value: DataStore.instance),
    ChangeNotifierProvider<AuthController>.value(value: AuthController.instance),
    ChangeNotifierProvider<NotesController>.value(value: NotesController.instance),
    ChangeNotifierProvider<SettingsController>.value(value: SettingsController.instance),
    ChangeNotifierProvider<AppState>.value(value: _appState),
    ChangeNotifierProvider<CartController>.value(value: _cart),
  ],
  child: ...,
);
```

| Store | What it owns |
| --- | --- |
| `DataStore` | the tours, locals, spots and catalog the app loaded at startup |
| `AuthController` | the session: who is signed in, whether a call is in flight, the last refusal |
| `CartController` | the booking cart, written to the phone after every change |
| `AppState` | saved tours, saved locals, interests, meetup requests |
| `SettingsController` | dark/light and the display name |
| `NotesController` | the trip notes, JSON on the phone |

### `context.watch` in `build`, `context.read` in a callback

| Where | How it reads the store |
| --- | --- |
| **The badge** | `context.select<CartController, int>((c) => c.count)` — the badge ignores a change that only moved a date |
| **The card toggle** | `context.select<CartController, bool>((c) => c.contains(tour.id))` — this button rebuilds when *its* tour goes in or out, and sits still when another card changes |
| **The cart screen** | `context.watch<CartController>()` — the whole screen is drawn from the cart |
| **Callbacks** | `context.read<CartController>().add(...)` — a tap calls a method, it does not need a subscription |

Because every screen reads the same store, deleting a tour on the cart screen
has already flipped its card back to "Add to cart" and dropped the badge by
one before the back arrow is pressed. `test/cart_test.dart` proves exactly
that: it adds two tours from the feed, opens the cart, deletes one, walks
back, and checks the badge and the button states — and does the same round
trip through the detail screen.

The sign-in form works the same way: it has no state object of its own. It
validates, awaits `AuthController.register()` / `signIn()`, and reacts to the
one boolean that comes back — the red SnackBar and the switch to the sign-in
form on `email_taken`, or nothing at all, because `AuthGate` watches the
session and replaces the screen by itself.

## Layout and responsiveness

* `Stack` — cover photo, gradients, share button and the bookmark badge
  (`lib/widgets/cover_header.dart`), and the price badge on every card.
* `Row` + `Expanded` — title next to price, rating next to duration, and the
  sticky bar where the main button takes all the remaining width
  (`lib/widgets/booking_bar.dart`).
* `Wrap` — category badges, tour facts and interest tags move to the next line
  instead of overflowing.
* `LayoutBuilder` — the detail screen is one column below 840 px and two columns
  above it; the facts grid switches between two and three columns.
* The feed uses `SliverGridDelegateWithMaxCrossAxisExtent`, so it is one column
  on a phone and two or three on a tablet.

### Zero RenderFlex overflow

`test/layout_overflow_test.dart` opens the feed, the saved screen, the profile
and **every** tour detail screen (including all three tabs and the bottom of the
page) at six screen sizes, from 320×568 to 1280×800, and fails if Flutter
reports any overflow. `test/auth_form_test.dart` does the same for the
sign-up form at four sizes, with every field in its error state — the
tallest the form can get. `test/locals_layout_test.dart` covers the locals
screens, `test/catalog_test.dart` checks both catalog views at 320×568,
390×844 and 768×1024 including the grid after a scroll, and
`test/cart_test.dart` does the same for the feed with a full cart.

```
flutter test
# All tests passed!
flutter analyze
# No issues found
```

## The look

The app follows one design system, and it ships in both appearances: light by
default, dark when the phone is dark (`ThemeMode.system`).

| Token | Light | Dark |
| --- | --- | --- |
| `canvas` — the page | `#F8FAFC` | `#0B0B0F` |
| `surface` — cards and sheets | `#FFFFFF` | `#1F2937` |
| `surfaceHigh` — chips, inputs | `#F1F5F9` | `#2A3545` |
| `ink` / `inkMuted` — type | `#0F172A` / `#64748B` | `#F1F5F9` / `#94A3B8` |
| `brand` / `brandDeep` — the one accent | `#6366F1` / `#4F46E5` | `#8E97FF` / `#4F46E5` |
| `success` / `warning` / `error` | `#10B981` / `#F59E0B` / `#EF4444` | lightened for dark |

Both palettes live in `AppPalette` (`lib/core/app_theme.dart`) as a
`ThemeExtension`, and every widget reads them through `context.palette` — no
screen contains a hex code, which is what lets one theme switch repaint the
whole app.

* **Type** — Plus Jakarta Sans, shipped with the app as one variable file
  (`assets/fonts/`, OFL). H1 30 / H2 24 / H3 20 semibold, body 16 and 14 at
  150%, caption 12.
* **Shape and size** — cards 16, buttons and chips are capsules; buttons are
  48 / 44 / 36 tall, chips 32, search 48 (`AppSize`).
* **Photo headers** — Explore, Locals and Profile open on a photograph of
  Almaty with the screen's name on it (`lib/widgets/photo_header.dart`), and
  the feature card on the Locals tab works the same way. The scrim over a
  photo is a flat colour, never a gradient.
* **The bottom bar** — four tabs around the indigo circle that opens the "add
  something" sheet: become a local, places locals love, guide picks, catalog
  (`lib/widgets/app_bottom_nav.dart`).

## Design files

Figma-ready artboards live in `design/figma/` — a UI kit plus the three screens
as SVG. Drag them into Figma and they open as editable layers.
See `design/README.md`.

## Folder structure

```
lib/
├── core/          app_theme.dart — colours, spacing, text styles
├── models/        guide.dart, review.dart, tour.dart, local_person.dart,
│                  spot.dart, catalog_item.dart, cart_item.dart, account.dart,
│                  booking.dart, meetup.dart, message.dart, plan_offer.dart
├── data/          mock_backend.dart — the backend, in the app: the rows, the
│                  rules, and what is saved to the phone
│                  localeyes_api.dart — every call the app makes, as models
│                  auth_api.dart — register, sign in, forgot password
│                  local_store.dart — SharedPreferences, opened in main()
│                  store_api.dart, route_api.dart — the gear list and the route
├── state/         app_state.dart — saved tours, locals and interests
│                  cart_controller.dart — the cart, written to the phone
│                  auth_controller.dart — the session and the token
│                  data_store.dart — the lists the app loaded, in memory
│                  settings_controller.dart — theme and name, from the phone
│                  notes_controller.dart — the notes list, JSON on the phone
├── screens/       home_shell, discovery, tour_detail, saved, cart, profile,
│                  auth_gate, auth, locals, local_profile, meetup_request, spots,
│                  become_local, catalog, trip_notes, map, chat, bookings,
│                  meetups, my_tours, tour_editor, plans, app_feedback
└── widgets/       tour_card, cover_header, booking_bar, bookmark_badge,
                   tag_chip, rating_stars, fact_tile, guide_strip,
                   quantity_stepper, avatar_circle, section_header,
                   match_sheet, empty_state, local_card, hangout_row,
                   availability_pill, spot_card, catalog_list_tile,
                   catalog_grid_card, cart_badge_button, cart_toggle_button

assets/mock/       tours.json, locals.json, spots.json, catalog.json,
                   taxonomy.json, plans.json, products.json, accounts.json —
                   the demo data, read once at launch
```

```
design/figma/      00-ui-kit, 01-explore, 02-tour-detail, 03-profile  (SVG)
docs/screenshots/  simulator screenshots used in this README
```

## Two sides of the same account

Signing up asks for a role, and that is the only fork in the app: a guide
gets the same screens as a traveller, not a separate product.

* The **profile** counts from the other side — "Tours" and "As a guide"
  instead of "Trips" and "As a guest" — and gains one row, *My public
  profile*. Saved tours, trip notes, safety and settings stay exactly where
  they were: a guide is also somebody who books things.
* **The public page** (`lib/screens/guide_profile_screen.dart`) is one screen
  with two readers. A traveller reaches it by tapping the guide on a tour; the
  guide reaches the same page from their profile and sees it as "My public
  profile" — what a traveller sees before booking. It lists their story,
  languages, response time and every tour they run.
* **Publishing** — *My tours* (`lib/screens/my_tours_screen.dart`) lists what
  this account published, with preview, edit and delete on every row, and the
  form behind it (`tour_editor_screen.dart`) asks for exactly what the feed
  and the detail screen show, including the honest facts: difficulty, time on
  your feet, the real group size, the guide's own language level and the
  meeting point. A photograph is picked from the ones that ship with the app —
  uploading needs storage the backend does not have yet.
* A tour carries `ownerId`, and the backend builds the guide block from the
  account, so a tour can never claim to be run by somebody else, and only its
  owner can change it. The seeded demo tours belong to nobody, which is what
  makes them read-only.

## Accounts

Nobody sees a tour before they have an account. `AuthGate` is the first thing
`main.dart` builds: it looks up the token kept on the device and then shows
either the app or `AuthScreen` — the sign-in form on a device that has had an
account, the sign-up form on a fresh install. "Log out" on the profile clears
the token and the same switch flips back, with no navigation of its own.

| Call | What it does |
| --- | --- |
| `AuthApi.register` | one account per email — a taken one comes back with the code `email_taken` |
| `AuthApi.signIn` | the same answer for an unknown email and a wrong password, so it does not leak who is registered |
| `AuthApi.me(token)` | is this token still good? |
| `AuthApi.forgotPassword` | the same sentence either way; the demo code is `424242` |

When the backend answers `email_taken` the sign-up form switches itself to
"Sign in" with the email still in the field — there is nothing left to create.

This is a demo build, so the accounts live in `MockBackend` and the password
is stored as it was typed. A real deployment hashes it and keeps it on a
server; nothing above `lib/data/` would change.

## Privacy, consent and what the app claims

* **Nothing is claimed that nobody earned.** A profile shows "ID not
  verified" until an identity check exists, and the three numbers on it are
  counted from real records — bookings, meetups, bookmarks — rather than
  written into the code. The earlier "6 trips · 4.9 as a guest" badges were
  exactly the kind of deceptive signal the app is supposed to remove from this
  market.
* **Consent is recorded.** The box on the sign-up form links to the policy the
  app ships (`assets/legal/privacy-policy.md`, shown by `PolicyScreen`).
* **Deletion is real.** *Profile → Privacy and data → Delete my account*
  removes the account, its bookmarks, bookings, messages, published tours and
  local profile in one call, and clears what the phone kept.
* **The session token is in the Keychain** (`flutter_secure_storage`), not in
  the preferences file; a token written by an older build is moved across on
  first launch.
* **Analytics are one line in the console** — an event name and a couple of
  short labels (`lib/data/analytics.dart`). No third-party SDK, and nothing
  leaves the phone.

Licences and IP ownership are written up in `docs/third-party-licences.md`
(including the two services that must be replaced before this can be sold:
the OSRM demo router and the Esri basemap) and `docs/ip-and-licences.md`.

## What the phone keeps (offline storage)

These live on the device itself, in `SharedPreferences`, and survive the app
being force-quit:

| Key | What it is |
| --- | --- |
| `app_theme_dark_mode` | the dark-mode switch — `bool`, absent means "follow the phone" |
| `user_display_name` | the name on the profile, read back as `Guest User` when nothing was saved |
| `trip_notes` | the whole notes list as one JSON string |
| `cart_items` | the cart, as one JSON string — a draft that survives a restart |
| `mock_db_v1` | everything the backend was given: accounts, published tours, bookings, meetups, messages |

`main()` is `async`: it calls `WidgetsFlutterBinding.ensureInitialized()` and
`await LocalStore.init()` **before** `runApp`, so the saved appearance is
known when the first frame is painted. Reading it after `runApp` would show
one light frame and then repaint dark — the flicker everybody notices on a
cold start. Because the store is already open, every later read is
synchronous and no screen needs a `FutureBuilder`.

Notes are a domain model with `toJson()` / `NoteItem.fromJson()`
(`lib/models/note_item.dart`). `NotesController` keeps them newest-first, and
after every add, toggle and delete it writes the whole list back with one
`jsonEncode` + `setString` — a handful of notes that are always read together
are cheaper, and atomic, as one value rather than a key per note. A
half-written or hand-edited file reads back as an empty list instead of
crashing the screen.

**Cold restart test.** Add two notes, turn dark mode on, swipe the app away in
the app switcher, open it again: the theme, the name and both notes are there
on the first frame.

**Why this is not a safe place for secrets.** `SharedPreferences` is a plain
`.plist` on iOS and an XML file on Android, inside the app sandbox but not
encrypted — anyone with a jailbroken or rooted device, or a file-system
backup, can read it. It is the right place for preferences and a cache, and
the wrong place for a password or a token — which is why the session token
goes to the iOS Keychain / Android Keystore through `flutter_secure_storage`
instead (`LocalStore.readToken`), and a token an older build left in the
preferences file is moved across on first launch.

## Camera and photo library

`lib/screens/tour_editor_screen.dart` is where a guide puts a cover on the
tour they publish: `image_picker` opens the camera or the library, and the
tour keeps the path to the file it returns.

| Piece | How it is built |
| --- | --- |
| **Two sources** | the sheet offers the camera and the library, both through one `ImagePicker().pickImage()` |
| **Compression** | `imageQuality: 85, maxWidth: 2000` on the picker itself — a 12 MP photo arrives as a few hundred KB |
| **Where it goes** | nowhere — there is no upload server in this build, so the tour carries the path and `TourPhoto` shows the file from the app's own folder |
| **One widget decides** | `lib/widgets/tour_photo.dart` picks between a bundled asset, a file on the phone and a web address, and falls back to a flat panel when the picture is missing |

### Permissions

| Platform | Keys |
| --- | --- |
| `android/app/src/main/AndroidManifest.xml` | `CAMERA`, `READ_MEDIA_IMAGES` (plus `READ_EXTERNAL_STORAGE` capped at SDK 32 for older phones) |
| `ios/Runner/Info.plist` | `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` |

**Why the iOS strings are mandatory.** On iOS the permission dialog *is* the
string: `NSCameraUsageDescription` is the sentence the system shows when the
camera is first opened. Without the key there is nothing to show, so iOS
terminates the app on the spot — and App Store review rejects the build before
that.

## Everything belongs to an account

Every list the app shows is a record tied to the account, not to the screen
that made it:

| In the app | Where it lives |
| --- | --- |
| Bookmarked tours and locals | `savedTourIds` / `savedLocalIds` on the account — a new phone signs in and finds them |
| "What I like" | `interests` on the account, picked from the same taxonomy a local's interests come from, which is what makes the two comparable |
| The cart's "Request to book" | one `Booking` per tour, read back on *My bookings*, answered by the guide on *Booking requests* |
| "Let's meet" | a `MeetupRequest` with a status: the traveller sees it on *My meetups*, the local answers it on *Requests to meet* |
| "Become a local" | a `LocalPerson` with an `ownerId`, listed on the Locals tab the moment the form closes |
| A guide's tours | `ownerId` on the tour; publishing, editing and deleting all check it |

The cart is a draft, so it lives in `CartController` until the traveller sends
it — written to the phone meanwhile, so closing the app does not lose it. The
prices and titles on a booking are copied from the tour when it is sent, so
what was agreed does not change when the guide edits the tour afterwards.

A write the backend refuses is handled where it matters: a failed booking
keeps the cart and says why, while a failed bookmark is left alone — the next
change sends the whole list again.

## The backend, in the app

`lib/data/mock_backend.dart` is what the screens talk to. It reads the demo
rows out of `assets/mock/*.json` once, keeps them in memory as plain JSON
maps, and writes everything that is created back to `SharedPreferences`.

```
assets/mock/*.json  →  MockBackend  →  LocalEyesApi / AuthApi  →  DataStore
      the demo data     rows + rules     JSON turned into models    the screens
```

Rows stay JSON on purpose: every model keeps its `fromJson` factory and its
fallbacks, so the parsing the app does is the parsing it would do against a
real API. Swapping `MockBackend` for an HTTP client is one file.

The rules it enforces are the ones the app's screens depend on:

| Rule | Why |
| --- | --- |
| One account per email, `email_taken` when it is taken | the sign-up form switches itself to "Sign in" |
| A tour is published, edited and deleted only by its owner | a guide's own list is theirs |
| The guide block on a tour comes from the account, not the form | a tour cannot claim to be run by somebody else |
| A booking takes the price off the tour, and may not exceed its group size | the phone cannot name its own price |
| A guide cannot book their own tour | the two sides of the marketplace stay separate |
| A review needs a confirmed booking that has not been reviewed | which is what makes the ratings worth reading |
| Renaming an account moves the name onto the rows that quote it | a booking shows who is coming, not who they used to be |
| Deleting an account takes its tours, bookings, meetups and messages with it | "we delete your data" has to mean it |

`StartupGate` makes the one load at launch and shows a spinner, or the error
with a Retry button; after that every screen reads the lists synchronously.
`MockBackend.delay` is the pause before each answer — 250 ms in the app so the
loading states are real, zero in tests.

### Deep links

`narxoz://store/product/<id>` opens that product. The scheme is registered in
`ios/Runner/Info.plist` and `android/app/src/main/AndroidManifest.xml`;
`lib/data/deep_links.dart` listens with `app_links`, parses the id and pushes
`ProductDetailScreen` on the app's navigator — and ignores the link when
nobody is signed in, so a link is not a way around the sign-in screen. The
share sheet on a product copies exactly this link (`Product.deepLink`).

```bash
# with the app installed on the simulator
xcrun simctl openurl booted narxoz://store/product/1
```

### The one real request

The gear catalogue (`lib/data/store_api.dart`) is fetched over HTTP from the
public Fake Store API — `GET https://fakestoreapi.com/products` — and parsed
by `Product.fromJson`, where the price goes through `as num` because a whole
price arrives as an `int`. The screen shows the three states: a spinner, the
feed, or the message with **Retry Connection**. When the phone is offline the
bundled copy in `assets/mock/products.json` is used instead, so the demo
works without Wi-Fi; `StoreApi.failNext = true` forces the error state when
you want to show it.

What is deliberately *not* here: there is no password hashing, no token
signing and no rate limiting, because there is no server to protect. The
places that would need them are marked in `mock_backend.dart`.

## Run it

```bash
flutter pub get
flutter run
```

That is the whole setup — no database, no API, no `--dart-define`. The first
launch seeds itself from `assets/mock/`.

Two accounts are seeded so a demo does not start with a registration form:

| Sign in as | Email | Password |
| --- | --- | --- |
| A traveller, with bookmarks and interests already set | `demo@localeyes.kz` | `123456` |
| A guide, who can publish a tour and answer booking requests | `guide@localeyes.kz` | `123456` |

Both are demo data in `assets/mock/accounts.json` — invented names and
passwords that unlock nothing outside this app. Registering a new account
works the same way and sits next to them.
*Profile → Privacy and data → Delete my account* puts the phone back to a
clean state; deleting the app does the same.

Tested with Flutter 3.47.2 (Dart 3.13.2) on the iOS Simulator.

```bash
flutter test      # the widget and unit tests
flutter analyze   # no issues
```

The launch screen is generated by `flutter_native_splash` from the block at
the bottom of `pubspec.yaml` (the brand mark on the palette's canvas, with a
dark variant); re-run `dart run flutter_native_splash:create` after changing
it.

Tests use the same JSON the app ships (`test/fixtures/seed_data.dart` reads
`assets/mock/`), so a fixture cannot drift away from what the app really
shows.

## Roadmap

* The accounts, tours, bookings, meetups and chat all work against the
  in-app backend ✅ — swapping it for a real API is one file.
* Next: a local database instead of one JSON blob, AI matching, and the
  identity check the "ID not verified" badge is waiting for.


