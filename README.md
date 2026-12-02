# MyAnime - Production-Ready Kitsu Anime Explorer

A professional Flutter application built with clean architecture, robust networking, offline error handling, authentication, search, dark mode, and user favourites powered by the [Kitsu API](https://kitsu.docs.apiary.io/).

---

## 1. Getting Started & How to Run

### Prerequisites
- Flutter SDK (>= 3.13.1)
- Google Chrome or an Android/iOS emulator

### Setup & Run Commands
```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run on Web (Chrome)
flutter run -d chrome

# 3. Analyze codebase (Zero warnings)
flutter analyze
```

### Release Build Command
To generate an Android release APK:
```bash
flutter build apk --release
```

---

## 2. Features List
- **Professional Networking (`ApiClient`)**:
  - Centralized single `Dio` instance with 10-second connect & receive timeouts.
  - Custom JSON:API `Accept: application/vnd.api+json` header.
  - Zero `Content-Type` header on GET requests to prevent CORS preflight issues on web.
- **Null-Safe Robust Parsing (`Anime` & `PageResult`)**:
  - Safe parsing for missing/null ratings, titles, descriptions, and episode counts.
  - Dynamic image fallbacks and custom `errorBuilder` image placeholders.
  - Individual item exception isolation: broken API records are skipped without crashing the list.
  - Test target support: `filter[status]=upcoming` loads smoothly without crashing.
- **Self-Explaining Error Handling (`ApiException`)**:
  - Maps server errors (400, 404, 406, 429, 5xx) and timeouts to user-friendly error messages.
  - Extracts server JSON:API `errors[0].detail` message (e.g. `page[limit]=25` produces `"Limit exceeds maximum page size of 20."`).
  - Distinguishes full-screen initial loading errors (with retry button) from append page failures (via `SnackBar`).
- **Sparse Fieldsets (`fields[anime]=...`)**:
  - Requests only required attributes (`canonicalTitle,averageRating,episodeCount,synopsis,posterImage,coverImage,status,startDate`).
- **Infinite Pagination & Pull-to-Refresh**:
  - Scroll listener with 300px threshold to load next pages dynamically.
  - Guards against duplicate requests and stops fetching when `hasNext` is false.
  - `RefreshIndicator` support across all list and error states.
- **User Authentication (`AuthService` & `LoginPage`)**:
  - Local multi-user signup/login using `SharedPreferences`.
  - Password show/hide toggle and form validation.
  - Synchronous `GoRouter` redirect guards preventing unauthenticated access.
- **Debounced Search**:
  - Top search bar querying Kitsu with `filter[text]=<query>`.
  - 500ms Timer debounce to avoid redundant API requests per keystroke.
  - Full pagination and empty state for search results.
- **User Favourites (`FavouritesService` & `FavouritesPage`)**:
  - User-specific favourites keyed by ID (`fav_<username>`).
  - Instant heart icon UI toggle on Home and Favourites pages.
  - Single-request batch fetching for favourites (`GET /anime?filter[id]=1,5,11&page[limit]=20`).
  - Immediate optimistic removal on the Favourites page.
- **Device Theme & Dark Mode (`ThemeService` & `AppTheme`)**:
  - Device-level theme persistence (`System` / `Light` / `Dark`) using `ValueNotifier<ThemeMode>` and `SharedPreferences`.
  - Instant theme updates without app restart across both Light and Dark Material 3 color schemes.
  - Drawer `SegmentedButton` theme selector and Home AppBar quick toggle (sun/moon icon).
  - Theme-aware styling across image placeholders, error views, cards, empty states, search inputs, and navigation drawers.

---

## 3. Screenshots (Placeholders)

- **Login Screen**: `![Login Screen](docs/screenshots/login.png)`
- **Home Screen (Grid)**: `![Home Screen](docs/screenshots/home_grid.png)`
- **Home Screen (Dark Mode)**: `![Home Screen Dark](docs/screenshots/home_dark.png)` TODO: my screenshot
- **Home Screen (Search - No Results)**: `![Search No Results](docs/screenshots/search_no_results.png)`
- **Home Screen (Error & Retry)**: `![Error View](docs/screenshots/error_retry.png)`
- **Favourites Screen (With Items)**: `![Favourites Page](docs/screenshots/favourites.png)`
- **Favourites Screen (Dark Mode)**: `![Favourites Screen Dark](docs/screenshots/favourites_dark.png)` TODO: my screenshot
- **Favourites Screen (Empty State)**: `![Empty Favourites](docs/screenshots/favourites_empty.png)`

---

## 4. Release Build Network Fix (A6 Answer)

### Why did the release build fail before adding the internet permission?
In Flutter Android development, debug and profile builds automatically merge development permissions (including `android.permission.INTERNET`) from internal debug/profile manifests (`android/app/src/debug/AndroidManifest.xml`). This allows Hot Reload, Flutter DevTools, and debugging sockets to connect over localhost and local networks during development.

However, when building a release APK (`flutter build apk --release`), Gradle only uses the main manifest file (`android/app/src/main/AndroidManifest.xml`). If `<uses-permission android:name="android.permission.INTERNET"/>` is missing from the main manifest outside `<application>`, the compiled release APK has no network access granted by the Android OS. As a result, every HTTP request throws a network exception on release devices.

Adding `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` grants network access for production release builds.

---

## 5. Part C: Spot the Problem & Navigation Instrumentation

### Question 1: What happens in Test 1 vs Test 2 when you remove a favourite on the Favourites page and navigate back to Home?
TODO: my answer (3-5 lines)

### Question 2: Why does Test 2 show a stale heart icon on Home?
TODO: my answer (3-5 lines)

### Question 3: How does `initState` execution differ between `context.go` and `context.push`?
TODO: my answer (3-5 lines)

### Question 4: What is the optional fix for Test 2 and how does it work?
TODO: my answer (3-5 lines)

### Question 5: Why is `context.go` preferred for drawer navigation in top-level routes?
TODO: my answer (3-5 lines)

---

## 6. Known Limitations

1. **Password Storage in SharedPreferences**:
   - Passwords are saved in plain-text JSON in `SharedPreferences`. This is done solely for offline practice exercises. In production applications, authentication tokens (JWT) should be used along with secure storage (`flutter_secure_storage` or Android EncryptedSharedPreferences / iOS Keychain).
2. **20-Favourites Fetch Limitation**:
   - Favourites are requested in a single batch query (`page[limit]=20`). If a user favourites more than 20 items, Kitsu API limits the response to 20 items. Fetching beyond 20 favourites would require chunked requests or pagination for favourite IDs.
