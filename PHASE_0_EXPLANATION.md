# CinemaNote — Phase 0 (Shared Foundation) Explained

## 1. The Big Picture: What Phase 0 Is and Why It Exists

Our team is building CinemaNote, an offline Flutter movie/TV tracking app. Milestone 2 already finished the **business logic layer**:

- `model/` — data classes (`MediaTitle`, `Episode`, `MediaType`, `WatchlistEntry`, `ViewingRecord`, `Opinion`)
- `service/` — rules and operations (`WatchlistService`, `ViewingService`, `CatalogueLoader`)

The next milestone adds the UI screens. But two people need to build five screens in parallel: Sokthearith builds Discover/Watchlist/Title Details, and Saoly builds Diary/Review Editor plus shared rating/progress widgets.

**The problem:** those screens depend on each other. Title Details embeds Saoly's widgets and opens Saoly's Review Editor; Diary embeds Sokthearith's `PosterImage` and `EmptyStateView`. If both people start by inventing their own widget names and constructor parameters, the branches won't compile together and merging becomes painful.

**Phase 0 solves that by creating a shared foundation first:**
1. A common visual theme.
2. A shared date formatting helper.
3. An app shell with working bottom navigation.
4. All shared widgets and screens as **compiling stubs with final constructor signatures**.
5. Startup wiring that loads the catalogue and creates the services.
6. Folder/file ownership so each teammate works only on their own files.

That is why the stubs exist: they are **placeholders with locked public APIs**, not half-finished features. Both teammates can branch from this foundation immediately and replace only their own files.

---

## 2. Project Rules and Why We Followed Them

### 2.1 100% Offline

**What we did:** No network packages, no `google_fonts`, no `http`, no `intl`, no remote image URLs. We only used Flutter SDK packages and the local `assets/catalogue.json`.

**Why:** The app must work in Airplane Mode and during demos without internet. `google_fonts`, for example, normally downloads fonts at runtime; that would violate the offline requirement. We also did not add any new dependency to `pubspec.yaml`, so the project stays lightweight and predictable.

### 2.2 No State-Management Packages

**What we did:** Only `StatefulWidget`, `setState`, callbacks, and `Navigator` (for later screens). No Provider, Riverpod, Bloc, GetX, etc.

**Why:** This is a course requirement and also keeps the architecture transparent. Our services are plain Dart classes that store data in memory. Rather than adding a framework, we use **constructor injection** and **callbacks**:

- `main.dart` owns the two service objects.
- `AppShell` receives them and passes them down to the three tab screens.
- When data changes, a screen calls its local `setState` and the parent's `onDataChanged` callback.
- `AppShell` rebuilds all tabs by calling `setState(() {})`.

This is a standard Flutter pattern often called **“lifting state up”** or **manual dependency injection**. It avoids hidden magic and makes behavior easy to explain.

### 2.3 Zero Business Logic in UI

**What we did:** No screen or stub validates rules. For example:

- `StarRatingInput` only shows stars and reports which star was tapped. It does **not** check whether a rating is valid or whether the title has been watched — `ViewingService.saveOpinion` does that.
- `MediaTypeFilterBar` only reports `null`, `MediaType.movie`, or `MediaType.tv`. It does not filter data — `WatchlistService.search` / `list` does that.
- `TvProgressSection` only displays the `progress`, `watchedCount`, and `isCompleted` values given to it. Completion is decided by `ViewingService.isCompleted`.
- `EpisodeChecklistSection` is only a placeholder; it does not tick episodes or open dialogs yet.
- The Phase 0 screens do not call services at all yet. They are stubs for Track A and Track B to implement.

**Why:** Business rules must live in one place — the services already tested in Milestone 2. If screens duplicated validation, the rules could drift and tests would no longer guarantee correct behavior. UI should only **call service methods, show returned error strings, and refresh the screen**.

---

## 3. Git Branching and File Ownership

### What we did
Created branch `feature/ui-foundation` from `main` and committed the work as:

```text
303abfc Add Phase 0 UI foundation: theme, shell, stubs and wiring
```

18 files changed/created, all inside `cinemanote/`. Root documentation was not modified.

### Why
The plan requires Phase 0 to be merged into `main` before the team splits into two feature branches:

- Sokthearith → `feature/catalogue-watchlist-ui`
- Saoly → `feature/viewing-diary-ui`

Because each file in `widgets/` and `screens/` has a single owner, and the shared files (`main.dart`, `app_shell.dart`, `theme/`, `utils/`) are already finished in Phase 0, both branches should merge without touching each other's files. That is the **“zero merge conflicts”** strategy.

---

## 4. File-by-File Explanation

### 4.1 `cinemanote/pubspec.yaml`

**What changed:**
- Kept `- assets/catalogue.json` under `flutter: assets:`.
- Added TODO comments for registering posters and Inter fonts once real files exist.
- Did **not** add any dependencies.

**Why no font/poster registration yet?**
Flutter bundles assets declared in `pubspec.yaml`. If we list `assets/fonts/Inter-Regular.ttf` or `- assets/posters/` before those files exist, Flutter can fail builds or warn about missing files. Right now:

- `assets/fonts/` does not exist.
- `assets/posters/` has no actual images yet.

So we created `assets/posters/.gitkeep`.

**What is `.gitkeep` and why?** Git does not track empty folders. Putting `.gitkeep` inside `assets/posters/` lets Git record that the folder exists so teammates can add posters there later. It is not an image and is not registered as an asset.

When posters/fonts arrive, we simply uncomment/register them in `pubspec.yaml`. The theme already uses `fontFamily: 'Inter'`; if the font isn't bundled, Flutter safely falls back to the system font, so nothing breaks now.

---

### 4.2 `cinemanote/lib/theme/app_theme.dart`

**What it contains:**

```dart
AppTheme.dark
```

A central dark theme with:

- **Colors:**
  - `background` — near-black `#0E0E14`
  - `surface` — dark panel `#16161F`
  - `card` — slightly lighter card background `#1E1E2A`
  - `border` — subtle outline `#2E2E3D`
  - `primary` — warm coral/orange `#FF8A5B` (the “afterglow” accent)
  - `mutedText`, `textPrimary`, `textSecondary` for hierarchy
  - `danger`, `success` for error/completion feedback
- **Corner radii:** `radiusSm = 8`, `radiusMd = 12`, `radiusLg = 16`, plus a reusable `cardBorderRadius`.
- **Spacing scale:** `spaceXs = 4`, `spaceSm = 8`, `spaceMd = 16`, `spaceLg = 24`, `spaceXl = 32`.
- **ThemeData configuration:**
  - `useMaterial3: true`
  - `brightness: Brightness.dark`
  - `ColorScheme.dark(...)` mapping primary/surface/error/outline roles
  - `scaffoldBackgroundColor: background`
  - `textTheme` with Inter family and text colors
  - component themes for `AppBar`, `Card`, `Divider`, `BottomNavigationBar`, text input fields, `SnackBar`, and progress indicators.

**Why this design?**

1. **Single source of truth for design tokens.** Instead of hardcoding `Color(0xFF0E0E14)` or `16` in every screen, teammates reference `AppTheme.primary`, `AppTheme.spaceMd`, etc. This makes the UI consistent and easy to change.
2. **Dark “Afterglow” aesthetic.** The plan specifies this look. A near-black background with warm coral accent creates strong contrast, and light text on dark background keeps readability high.
3. **Material 3 theming.** Flutter's `ThemeData` lets us define colors once and have widgets like `AppBar`, `Card`, `BottomNavigationBar`, `TextField`, and `SnackBar` automatically inherit them.
4. **Flutter 3.47 API compatibility.** In this installed Flutter version, some theme classes use the newer data types (`CardThemeData`, `AppBarThemeData`, `InputDecorationThemeData`, `SnackBarThemeData`). We used the types the analyzer expects so `flutter analyze` reports zero issues.
5. **Font fallback is safe.** Setting `fontFamily: 'Inter'` without bundled fonts does not crash; Flutter uses the default font until the files are registered. The TODO explains the future step.

---

### 4.3 `cinemanote/lib/utils/date_formatter.dart`

**What it contains:**

```dart
String formatDate(DateTime date)
```

Example: `DateTime(2026, 12, 2)` → `"Dec 2, 2026"`.

It uses a private 12-item list of month abbreviations and reads `date.month - 1` because Dart months are 1-based (`1 = January`), while list indexes are 0-based.

**Why write our own instead of using `intl`?**
- The project forbids unnecessary/third-party packages, and `intl` is not in the existing dependencies.
- The app only needs one simple format, so a small pure Dart helper is enough.
- Both Title Details (`Watched on ...`) and Diary (`Watched ...` / `Updated ...`) call the same function, so dates look identical everywhere.

**Why a standalone util file?**
It keeps formatting logic out of screens/widgets and makes it easy to reuse and test. It contains no Flutter dependency, so it is pure Dart.

---

### 4.4 Shared Widget Stubs

All widgets are placed in `lib/widgets/` because they are reused across multiple screens.

#### `app_bottom_navigation.dart`

**Constructor:**

```dart
const AppBottomNavigation({
  required int currentIndex,
  required ValueChanged<int> onTabSelected,
});
```

**Behavior:**
A `BottomNavigationBar` with three items:
- index 0 → Discover (`Icons.explore`)
- index 1 → Watchlist (`Icons.bookmark`)
- index 2 → Diary (`Icons.menu_book`)

It reads `currentIndex` to highlight the active tab and calls `onTabSelected(index)` when a tab is tapped.

**Why a separate widget?**
All three main screens share the same bottom navigation. Phase 1 screens can embed this same widget (`AppBottomNavigation(currentIndex: 0, ...)`) without duplicating bar code. `ValueChanged<int>` is a standard Flutter callback type: `void Function(int)`.

#### `poster_image.dart`

**Constructor:**

```dart
const PosterImage({
  required String? assetPath,
  required double width,
  required double height,
  double borderRadius = 8,
});
```

**Behavior:**
- If `assetPath == null`, shows a styled `"No artwork"` placeholder box.
- Otherwise tries `Image.asset(assetPath!, fit: BoxFit.cover)` inside a `ClipRRect` with the requested radius.
- If the asset file is missing or fails to decode, `errorBuilder` also falls back to the placeholder.

**Why both null and `errorBuilder`?**
Milestone 2 rule S9 requires at least one catalogue title with `posterAsset = null`, so the UI must show a placeholder. But even when a path is present, the file might not exist yet in our repo. `errorBuilder` prevents a red error box/crash and displays the placeholder instead. This makes the app resilient while posters are still being added.

**Why default `borderRadius = 8`?**
Matches the agreed contract from the plan; callers can override it when needed. `const` allows compile-time optimization when arguments are constant.

#### `media_type_filter_bar.dart`

**Constructor:**

```dart
const MediaTypeFilterBar({
  required MediaType? selectedType,
  required ValueChanged<MediaType?> onChanged,
});
```

**Behavior:**
Three `ChoiceChip`s:
- `All` → value `null`
- `Movies` → `MediaType.movie`
- `TV` → `MediaType.tv`

A chip is selected when `selectedType` equals its type. Tapping calls `onChanged(type)`.

**Why `MediaType?` instead of a String like `'all'`?**
Milestone 2 explicitly chose an enum plus nullable type. `null` means “all”; there is no string to misspell. The compiler catches invalid values.

**Why doesn't this widget filter anything itself?**
Filtering is a service rule (`WatchlistService.search` / `list`). The bar only reports selection. The owning screen decides whether to call the service.

#### `empty_state_view.dart`

**Constructor:**

```dart
const EmptyStateView({
  required IconData icon,
  required String title,
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
});
```

**Behavior:**
Centered icon, title, muted message, and an optional `FilledButton` when both `actionLabel` and `onAction` are provided.

**Why?**
The plan reuses one empty-state component in three places:
- Discover “No matches” + Clear Search
- Empty Watchlist + Browse Discover
- Empty Diary + Browse Discover

Having one widget keeps those states visually consistent and avoids repetition. The action button only shows if both label and handler exist, preventing a button that does nothing.

#### `star_rating_input.dart` (Saoly's contract, stubbed in Phase 0)

**Constructor:**

```dart
const StarRatingInput({
  required int? rating,
  ValueChanged<int?>? onChanged,
  bool showClear = false,
  bool readOnly = false,
});
```

**Behavior:**
- Renders 5 star icons; filled when `i <= rating ?? 0`, outlined otherwise.
- When not `readOnly`, tapping star `i` calls `onChanged?.call(i)`.
- When `showClear && rating != null`, shows a `"Clear"` button calling `onChanged?.call(null)` (unless read-only).

**Why nullable `onChanged` and `rating`?**
- `rating == null` means “no rating yet”.
- `onChanged == null` allows a purely display-only usage.
- `readOnly: true` is used by Diary to show stars without allowing taps.
- `showClear: true` is used by the Review Editor / Title Details to remove a rating.
- Clear passes `null`, because the service treats `rating: null` as clearing the rating.

**Why no validation inside?**
Rating range rules (1–5), wishlist rules, and “must be watched first” are in `ViewingService.saveOpinion`. The widget just reports user intent.

#### `tv_progress_section.dart`

**Constructor:**

```dart
const TvProgressSection({
  required int watchedCount,
  required int totalCount,
  required double progress,
  required bool isCompleted,
});
```

**Behavior:**
- Shows a status pill: Completed / Watching / Unwatched.
- Shows percentage derived from `progress`.
- Shows `"$watchedCount of $totalCount episodes"`.
- Shows a `LinearProgressIndicator` using the passed `progress`.

**Why pass `progress` and `isCompleted` from outside?**
Because completion/progress rules live in `ViewingService` (`progress(showId)`, `isCompleted(showId)`). The widget is a **presentation component**: Title Details computes those values via the service and passes them in. It does not duplicate V7 rules like “zero episodes is never completed”.

**Why `clamp(0.0, 1.0)`?**
Flutter's `LinearProgressIndicator.value` expects `0.0–1.0`. Clamping is defensive display safety; the service should already return a valid ratio. It does not change business logic.

**Handling zero episodes:** if `totalCount == 0`, it displays `0 of 0 episodes`, progress 0, and `isCompleted == false` comes from the service, so it never falsely shows Completed.

#### `episode_checklist_section.dart`

**Constructor:**

```dart
const EpisodeChecklistSection({
  required MediaTitle show,
  required ViewingService viewingService,
  required VoidCallback onChanged,
});
```

**Behavior in Phase 0:**
It shows a temporary title `"Episodes (N)"` and `"Episode checklist coming soon."`.

**Why keep `viewingService` and `onChanged` parameters if unused?**
Because the constructor signature is a **locked contract**. Track A's `TitleDetailsScreen` will construct this widget with:

```dart
EpisodeChecklistSection(
  show: title,
  viewingService: widget.viewingService,
  onChanged: _refresh,
)
```

If the stub didn't accept those parameters, Title Details wouldn't compile. Keeping the final signature now means Saoly can replace the internals of this file in Track B without changing any call sites in Track A.

**Why is it only a placeholder?**
That widget's real behavior is substantial (season grouping, checkboxes, last-episode confirmation dialog per rule V10, ticking/unticking through `ViewingService`). It belongs to Phase 1 Track B, so we deliberately did not implement it now.

---

### 4.5 Screen Stubs

All screens are in `lib/screens/` and are `StatefulWidget`s with minimal placeholder bodies.

#### `discover_screen.dart`

```dart
const DiscoverScreen({
  required WatchlistService watchlistService,
  required ViewingService viewingService,
  required VoidCallback onDataChanged,
});
```

Shows an `AppBar(title: "Discover")` and placeholder text.

**Why `StatefulWidget` already?**
Phase 1 Discover will need local state: search query, selected media type, `TextEditingController`, and refreshing after navigation. Starting with a stub State class lets Track A fill in state and `setState` without changing the widget's class contract.

**Why receive both services and `onDataChanged`?**
- `watchlistService` will provide `search(query, type: ...)`.
- `viewingService` is part of the agreed screen contract and will be passed when opening `TitleDetailsScreen`.
- `onDataChanged` tells the parent shell to refresh other tabs when this tab changes shared service data.

#### `watchlist_screen.dart`

```dart
const WatchlistScreen({
  required WatchlistService watchlistService,
  required ViewingService viewingService,
  required VoidCallback onDataChanged,
  required VoidCallback onBrowseDiscover,
});
```

Placeholder screen.

**Why `onBrowseDiscover`?**
When the Watchlist is empty, its `EmptyStateView` has a “Browse Discover” button. Pressing it must switch the bottom navigation to tab 0. Screens don't own `_currentIndex`; `AppShell` does. So `AppShell` passes a callback that sets `_currentIndex = 0`, and Watchlist simply calls `widget.onBrowseDiscover()`.

#### `title_details_screen.dart`

```dart
const TitleDetailsScreen({
  required MediaTitle title,
  required WatchlistService watchlistService,
  required ViewingService viewingService,
  required VoidCallback onDataChanged,
});
```

Placeholder screen with `AppBar` title set to `widget.title.title`.

**Why `title` is passed as a `MediaTitle` object rather than an ID?**
The caller already has the chosen title from search/watchlist/diary lists, so passing the model avoids an extra lookup. The screen can still use `title.id` for service calls. This also matches the agreed contract.

#### `diary_screen.dart`

```dart
const DiaryScreen({
  required WatchlistService watchlistService,
  required ViewingService viewingService,
  required VoidCallback onDataChanged,
  required VoidCallback onBrowseDiscover,
});
```

Placeholder screen.

**Why `onBrowseDiscover`?**
Same reason as Watchlist: the empty Diary state has a “Browse Discover” button that must switch tabs via the parent shell.

#### `review_editor_screen.dart`

```dart
const ReviewEditorScreen({
  required MediaTitle title,
  required ViewingService viewingService,
});
```

Placeholder screen.

**Why no `watchlistService` or `onDataChanged`?**
The Review Editor only reads and saves opinions through `ViewingService` (`record`, `saveOpinion`, `clearOpinion`). It doesn't modify the watchlist. It returns `true/false` through `Navigator.pop` (in Phase 1), and the caller refreshes on return. Matching the plan's exact signature matters because Title Details will push this screen later.

---

### 4.6 `cinemanote/lib/app_shell.dart`

**What it does:**

- `StatefulWidget` receiving `WatchlistService` and `ViewingService`.
- Holds `int _currentIndex = 0;` (0 = Discover, 1 = Watchlist, 2 = Diary).
- Defines:
  - `_onDataChanged()` → `setState(() {})`
  - `_onBrowseDiscover()` → `setState(() => _currentIndex = 0)`
- Builds an outer `Scaffold`:
  - `body: IndexedStack(index: _currentIndex, children: [DiscoverScreen, WatchlistScreen, DiaryScreen])`
  - `bottomNavigationBar: AppBottomNavigation(currentIndex: _currentIndex, onTabSelected: ...)`

**Why `IndexedStack` instead of only rendering the selected screen?**

`IndexedStack` keeps all three screens mounted and preserves each tab's `State` — for example, search text, selected filter, and scroll position when Phase 1 adds them. If we simply did `body: _screens[_currentIndex]`, switching tabs would dispose the old screen's state and lose what the user typed.

**Why does `AppShell` own `_currentIndex`?**

The bottom navigation bar and the tab bodies must agree on which tab is active. Putting the index in the parent avoids trying to synchronize three separate screens. The screens request navigation through `onBrowseDiscover`, and the shell decides what that means.

**Why `onDataChanged: () => setState(() {})`?**

Services store data in plain objects, not in Flutter state. When Watchlist removes a title, or Title Details marks a movie watched, other tabs may now display stale data. The child calls `onDataChanged`, which triggers `AppShell.setState`, rebuilding all tabs so they re-read the service state.

**Why pass `ViewingService` to `WatchlistScreen` and `WatchlistService` to `DiaryScreen` even if a tab may not need both?**

Because the agreed contracts pass the services needed to navigate into `TitleDetailsScreen`, which needs both. Passing both through the shell keeps screen constructors consistent and allows Phase 1 screens to push Details without changing signatures.

**Why nested `Scaffold`s (outer shell + each screen's own Scaffold/AppBar)?**

Each tab owns its own `AppBar` and body (Discover, Watchlist, Diary have different titles and layouts), while the shell owns the persistent bottom navigation bar. That gives the desired visual structure: each tab looks like a full screen, and the bottom bar stays fixed across tabs.

---

### 4.7 `cinemanote/lib/main.dart`

**What it does:**

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CinemaNoteApp());
}
```

`CinemaNoteApp` is now a `StatefulWidget` instead of the default Flutter counter demo.

State fields:

```dart
bool _isLoading = true;
Object? _error;
WatchlistService? _watchlistService;
ViewingService? _viewingService;
```

Startup flow:

1. `initState()` calls `_loadCatalogue()`.
2. `_loadCatalogue()` awaits `CatalogueLoader.loadFromAssets()`.
3. On success:
   ```dart
   final watchlistService = WatchlistService(catalogue);
   final viewingService = ViewingService(catalogue, watchlistService);
   watchlistService.isCompleted = viewingService.isCompleted;
   ```
   Then stores them in state and sets `_isLoading = false`.
4. On failure, catches the error, stores it in `_error`, stops loading.
5. `_retry()` resets to loading/error-free state and calls `_loadCatalogue()` again.

UI structure:

```dart
MaterialApp(
  title: 'CinemaNote',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.dark,
  home: _buildHome(),
)
```

`_buildHome()` returns:
- loading → `Scaffold` with `CircularProgressIndicator`
- error → friendly error view (`"Couldn't load catalogue"`) with a `Try Again` button
- success → `AppShell(watchlistService: ..., viewingService: ...)`

**Why `WidgetsFlutterBinding.ensureInitialized()`?**
Asset loading and Flutter's engine services need the binding initialized. Calling it before `runApp` ensures the Flutter binding is ready before `initState` begins asynchronous asset loading.

**Why create services inside `State`, not inside `build`?**

Services hold user data in memory:

- `WatchlistService._entries`
- `ViewingService._records`

If we constructed them in `build()`, every `setState` (for example, switching tabs or refreshing) would create new empty services and erase the watchlist/diary. `main.dart` creates them **once** after loading, stores them in State fields, and passes the same instances down forever during the app session. This is why the plan says “`main.dart` creates the two services once.”

**Why wire `watchlistService.isCompleted = viewingService.isCompleted`?**

There is a circular relationship in the domain:

- `WatchlistService.add` must refuse a title that's already completed (rule S4).
- `ViewingService` needs the watchlist to auto-remove a title when a movie is marked watched or the last episode is ticked (rules V2, V8).
- So `WatchlistService` holds a function pointer `isCompleted`, and `ViewingService.isCompleted` is plugged in after both objects exist.

**Why an error fallback instead of letting it crash?**

`CatalogueLoader.loadFromAssets()` can throw if the asset is missing or JSON is malformed (`FormatException`). A clean error screen with a retry button is better UX and keeps the app from showing a red error screen. It also makes our handling explicit and easy to explain.

**Why the `mounted` checks after `await`?**

`_loadCatalogue()` is asynchronous. If the widget were disposed while loading, calling `setState` would throw. Checking `if (!mounted) return;` before `setState` is the standard safe pattern.

**Why doesn't `_loadCatalogue` call `setState` to set `_isLoading = true` at the start?**

The initial state already has `_isLoading = true`, and calling `setState` synchronously during `initState` is unnecessary/undesirable. For retries, `_retry()` explicitly sets loading/error state before calling `_loadCatalogue()`.

---

## 5. Verification and Why It Matters

Run from `cinemanote/`:

1. `flutter analyze`
   - Result: **No issues found**
   - Checks types, imports, lints, unused code, and Flutter API usage. Confirms all stubs and signatures compile cleanly.

2. `flutter test`
   - Result: **All tests passed (0 failures)**
   - Milestone 2's service tests were not modified or broken. Since all model/service behavior remained untouched, the rule tests continue passing.

We did not add widget UI tests in Phase 0 because full screens don't exist yet; the plan places basic widget smoke tests in Phase 2.

---

## 6. Why the Constructor Signatures Are So Important

The exact signatures in Phase 0 are the team's API contract. For example:

```dart
TitleDetailsScreen(
  title: title,
  watchlistService: widget.watchlistService,
  viewingService: widget.viewingService,
  onDataChanged: widget.onDataChanged,
)
```

will later be written by Sokthearith, and

```dart
StarRatingInput(
  rating: record?.opinion?.rating,
  showClear: true,
  onChanged: ...,
)
```

will be written inside that screen. Because Saoly's `StarRatingInput` and Sokthearith's `TitleDetailsScreen` already have matching constructor fields, the two branches compile together even before their internals are finished. Changing a signature later means editing another teammate's file, which risks conflicts — so we locked them now.

---

## 7. What Was Deliberately Left for Phase 1

To respect the “Phase 0 only” rule, we did **not** implement:

- Search, clear button, grid layout, navigation in `DiscoverScreen`
- Watchlist filtering, row list, removal in `WatchlistScreen`
- Full details UI, watchlist toggle, mark watched, star wiring in `TitleDetailsScreen`
- Diary list/cards in `DiaryScreen`
- Review editor fields, save/clear/cancel logic in `ReviewEditorScreen`
- Full `EpisodeChecklistSection` with V10 dialog
- Poster/font asset registration until actual files exist

Those belong to Sokthearith's Track A and Saoly's Track B, each working only in their own files after branching from `feature/ui-foundation`.

---

## 8. Short “Teacher Explanation” Version

If you need a concise spoken explanation:

> “We finished the business logic in Milestone 2. Before splitting the UI work between two developers, we built a one-hour shared foundation on branch `feature/ui-foundation`. It contains a dark Afterglow theme with shared colors/spacing/radii, a date formatter that avoids external packages, an app shell with three-tab bottom navigation, and all screens/widgets as compiling stubs with finalized constructor signatures. `main.dart` loads `assets/catalogue.json` locally once, creates both services once so in-memory data is preserved, wires `watchlistService.isCompleted` to `viewingService.isCompleted` to solve the circular dependency, and shows loading/error states if loading fails. We used only `StatefulWidget`, `setState`, and callbacks — no state-management packages, no network, no business logic in UI. The stubs let both teammates branch immediately and work on separate files without merge conflicts. `flutter analyze` reports zero issues and all existing service tests pass.”

And for the key “why” points:
- **Why stubs?** Lock cross-team APIs before parallel work.
- **Why no Provider?** Project rule; callbacks + `setState` are enough and transparent.
- **Why services created once in `main`?** They hold in-memory app data; rebuilding them would wipe watchlist/diary.
- **Why `isCompleted` wiring?** Breaks the circular dependency between watchlist checks and viewing completion.
- **Why no `intl`/`google_fonts`?** Offline requirement and no unnecessary packages.
- **Why `.gitkeep`?** Git doesn't track empty folders; it reserves `assets/posters/` until real images arrive.
- **Why `IndexedStack`?** Preserves each tab's state when switching tabs.
- **Why no validation in widgets?** Rules live in tested services; UI only displays results and calls services.
