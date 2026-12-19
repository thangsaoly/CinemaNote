# CinemaNote — UI & Service Wiring Plan (Parallel Work Split)

A step-by-step coding plan to build all 5 Flutter screens, wire every button and list to `WatchlistService` and `ViewingService`, and split work between **Sokthearith** and **Saoly** so both can code **in parallel with zero merge conflicts**.

> **Project Rules (Never Break These):**
>
> - **100% offline** — bundled `assets/catalogue.json`, local posters, local Inter font (no `google_fonts`, no HTTP).
> - **No state-management packages** — `StatefulWidget`, `setState`, callbacks, and `Navigator` only.
> - **Zero business logic in UI** — screens only call service methods, show returned `String?` errors via `SnackBar`, and refresh via `setState`.

---

## 1. Architecture: How Screens Connect to Services (Zero Packages)

Because there is no Provider/Riverpod, **`main.dart` creates the two services once** and passes them down through `AppShell` with one refresh callback (`onDataChanged`).

```text
main.dart (CinemaNoteApp)
  ├── Loads CatalogueLoader.loadFromAssets() once on startup
  ├── Creates WatchlistService(catalogue)
  ├── Creates ViewingService(catalogue, watchlistService)
  ├── Wires circular check: watchlistService.isCompleted = viewingService.isCompleted
  └── Renders AppShell(watchlistService, viewingService)
        ├── Tab 0: DiscoverScreen     ──push──▶ TitleDetailsScreen
        ├── Tab 1: WatchlistScreen    ──push──▶ TitleDetailsScreen
        └── Tab 2: DiaryScreen        ──push──▶ TitleDetailsScreen ──push──▶ ReviewEditorScreen
```

### The Sync Rule (Prevents Stale UI Across Tabs)

1. `AppShell` holds `int _currentIndex` and passes `onDataChanged: () => setState(() {})` and `onBrowseDiscover: () => setState(() => _currentIndex = 0)` to its tab screens.
2. Whenever a screen pushes `TitleDetailsScreen` or `ReviewEditorScreen`, it **awaits** the route and calls `setState(() {})` + `onDataChanged()` on return:
   ```dart
   await Navigator.push(
     context,
     MaterialPageRoute(
       builder: (_) => TitleDetailsScreen(
         title: title,
         watchlistService: widget.watchlistService,
         viewingService: widget.viewingService,
         onDataChanged: widget.onDataChanged,
       ),
     ),
   );
   setState(() {}); // refresh immediately when coming back
   ```
3. Every service call that returns `String?` follows one pattern:
   ```dart
   final error = widget.watchlistService.add(widget.title.id);
   if (error != null) {
     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
     return;
   }
   setState(() {});
   widget.onDataChanged();
   ```

---

## 2. Target Folder Structure & File Ownership

Every file has **one clear owner** during parallel work — no two people edit the same file at the same time.

```text
cinemanote/lib/
├── main.dart                                  # Phase 0 (Together)
├── app_shell.dart                             # Phase 0 (Together)
├── theme/
│   └── app_theme.dart                         # Phase 0 (Together)
├── utils/
│   └── date_formatter.dart                    # Phase 0 (Together)
├── model/                                     # ✅ DONE (Milestone 2)
├── service/                                   # ✅ DONE (Milestone 2)
├── widgets/                                   # Shared reusable widgets
│   ├── app_bottom_navigation.dart             # Sokthearith
│   ├── poster_image.dart                      # Sokthearith
│   ├── media_type_filter_bar.dart             # Sokthearith
│   ├── empty_state_view.dart                  # Sokthearith
│   ├── star_rating_input.dart                 # Saoly
│   ├── tv_progress_section.dart               # Saoly (embedded in TitleDetailsScreen)
│   └── episode_checklist_section.dart         # Saoly (embedded in TitleDetailsScreen)
└── screens/                                   # One file per screen (+ private tiles)
    ├── discover_screen.dart                   # Sokthearith
    ├── watchlist_screen.dart                  # Sokthearith
    ├── title_details_screen.dart              # Sokthearith (embeds Saoly's 3 widgets)
    ├── diary_screen.dart                      # Saoly
    └── review_editor_screen.dart              # Saoly
```

---

## 3. Phase 0 — Shared Foundation (Do Together First, ~1 Hour)

**Branch:** `feature/ui-foundation` → merge to `main` before splitting.

The goal of Phase 0 is to create the theme, app shell, and **typed widget stubs** so both teammates can compile, run the app, and test their screens immediately without waiting on each other.

### Tasks

- [X] **Assets & `pubspec.yaml`**
  - Add Inter `.ttf` files under `assets/fonts/` (Regular, Medium, SemiBold, Bold) and register in `pubspec.yaml`.
  - Add `assets/posters/` folder (export posters from Figma or add placeholders; register `- assets/posters/` in `pubspec.yaml`).
  - Poster files are named `<title-id>.jpg` to match `posterAsset` in `catalogue.json`. Titles whose file is missing fall back to `"No artwork"`.
- [X] **`lib/theme/app_theme.dart`**
  - Define the dark "Afterglow" `ThemeData` (background, card surface, primary accent, border, text styles, corner radii, `fontFamily: 'Inter'`).
- [X] **`lib/utils/date_formatter.dart`**
  - Single helper `String formatDate(DateTime date)` → e.g. `"Dec 2, 2026"` so Movie Details (`Watched on [date]`) and Diary (`Watched [date]` / `Updated [date]`) format dates identically.
- [X] **`lib/main.dart` & `lib/app_shell.dart`**
  - `main.dart` loads `CatalogueLoader.loadFromAssets()` asynchronously (shows a clean loading indicator, handles error gracefully), constructs `WatchlistService` + `ViewingService`, sets `watchlistService.isCompleted = viewingService.isCompleted`, and renders `AppShell`.
  - `AppShell` mounts `DiscoverScreen`, `WatchlistScreen`, and `DiaryScreen` via bottom navigation.
- [X] **Create empty/stub files with FINAL constructor signatures** (see Section 4 below) for all screens and shared widgets so both branches compile cleanly from minute one.

> **Checkpoint:** Run `flutter run` on `main`. The app boots offline, loads `catalogue.json`, and switches between 3 placeholder tabs with zero errors.

---

## 4. Agreed Widget Contracts (Do Not Change Signatures Without Telling Each Other)

Because **Thearith's** `TitleDetailsScreen` embeds **Saoly's** widgets and pushes `ReviewEditorScreen`, lock these exact constructors in Phase 0:

```dart
// ── Saoly's widgets used inside Thearith's TitleDetailsScreen ────────────────

class StarRatingInput extends StatelessWidget {
  final int? rating;                  // 1..5 or null
  final ValueChanged<int?>? onChanged;
  final bool showClear;
  final bool readOnly;
  const StarRatingInput({
    super.key,
    required this.rating,
    this.onChanged,
    this.showClear = false,
    this.readOnly = false,
  });
}

class TvProgressSection extends StatelessWidget {
  final int watchedCount;
  final int totalCount;
  final double progress;              // from viewingService.progress(showId)
  final bool isCompleted;             // from viewingService.isCompleted(showId)
  const TvProgressSection({
    super.key,
    required this.watchedCount,
    required this.totalCount,
    required this.progress,
    required this.isCompleted,
  });
}

class EpisodeChecklistSection extends StatelessWidget {
  final MediaTitle show;
  final ViewingService viewingService;
  final VoidCallback onChanged;       // parent calls setState + widget.onDataChanged()
  const EpisodeChecklistSection({
    super.key,
    required this.show,
    required this.viewingService,
    required this.onChanged,
  });
}

class ReviewEditorScreen extends StatefulWidget {
  final MediaTitle title;
  final ViewingService viewingService;
  const ReviewEditorScreen({
    super.key,
    required this.title,
    required this.viewingService,
  });
}

// ── Thearith's widgets used inside Saoly's DiaryScreen & ReviewEditorScreen ──

class PosterImage extends StatelessWidget {
  final String? assetPath;
  final double width;
  final double height;
  final double borderRadius;
  const PosterImage({
    super.key,
    required this.assetPath,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });
}
```

---

## 5. Parallel Coding Tracks (Phase 1 — Work Independently)

Once `feature/ui-foundation` is merged to `main`, create two separate branches:

- **Sokthearith:** `git checkout -b feature/catalogue-watchlist-ui`
- **Saoly:** `git checkout -                                     b feature/viewing-diary-ui`

---

### Track A — Sokthearith (`Catalogue, Details & Watchlist`)

#### A1. Reusable Widgets (`lib/widgets/`)

- [X] **`poster_image.dart`**: Renders `Image.asset(assetPath!, fit: BoxFit.cover, errorBuilder: ...)` when non-null, and falls back to a styled `"No artwork"` placeholder box when `assetPath == null` OR if the asset file fails to load (covers rule **S9** safely).
- [X] **`empty_state_view.dart`**: Centered icon, bold title, muted subtitle, and optional CTA button (reused in Discover No Results, Empty Watchlist, Empty Diary).
- [X] **`media_type_filter_bar.dart`**: 3 chips — `All` (`null`), `Movies` (`MediaType.movie`), `TV` (`MediaType.tv`). Calls `onChanged(MediaType?)`.
- [X] **`app_bottom_navigation.dart`**: 3-tab bottom bar (`Discover`, `Watchlist`, `Diary`).

#### A2. `DiscoverScreen` (`lib/screens/discover_screen.dart`)

- **State:** `String _query = ''`, `MediaType? _selectedType`, `TextEditingController _searchController`.
- **Service wiring:**
  - Every build/change calls `widget.watchlistService.search(_query, type: _selectedType)` (**S1**).
- **UI & Edge States:**
  - Search input with clear (`✕`) button visible whenever `_query.isNotEmpty`.
  - `MediaTypeFilterBar` below search.
  - 2-column `GridView.builder` showing `PosterImage`, title, year, type badge (`MOVIE` / `TV`).
  - If results are empty → render `EmptyStateView` with `"No matches for \"$_query\""` and `"Clear Search"` button.
  - Tapping a tile navigates to `TitleDetailsScreen` (and calls `setState(() {})` on return).

#### A3. `WatchlistScreen` (`lib/screens/watchlist_screen.dart`)

- **State:** `MediaType? _selectedType`.
- **Service wiring:**
  - Reads `widget.watchlistService.list(type: _selectedType)` (already sorted newest `addedAt` first, **S6–S7**).
  - Bookmark/Remove button calls `widget.watchlistService.remove(entry.title.id)` → `setState` + `widget.onDataChanged()` (**S5**).
- **UI & Edge States:**
  - `MediaTypeFilterBar` (`All / Movies / TV`).
  - `ListView.builder` rows with `PosterImage`, title, year, type badge, formatted `Added [date]`, and remove button.
  - Tap row → push `TitleDetailsScreen` (refresh on return).
  - If list is empty:
    - When `_selectedType == null`: `EmptyStateView` → `"Nothing saved yet"` + `"Browse Discover"` button calling `widget.onBrowseDiscover()`.
    - When filtered and empty: `"No movies/TV shows saved"` with option to switch back to `All`.

#### A4. `TitleDetailsScreen` (`lib/screens/title_details_screen.dart`)

Handles **both** Movie and TV views via `widget.title.isMovie`.

- **Service wiring:**
  - `final isInWatchlist = widget.watchlistService.contains(id);`
  - `final isCompleted = widget.viewingService.isCompleted(id);`
  - `final record = widget.viewingService.record(id);`
  - **Watchlist button:**
    - If `isInWatchlist` → tap calls `watchlistService.remove(id)` (**S5**).
    - Else → tap calls `final err = watchlistService.add(id);` — if `err != null` (e.g. `"You already watched this."` **S4**), show `SnackBar(content: Text(err))`.
  - **Movie section (`widget.title.isMovie`):**
    - If `record == null`: show `"Mark as Watched"` button → calls `viewingService.markMovieWatched(id)` (**V1–V2**, auto-removes from Watchlist!). Show `SnackBar` on error; `setState` + `onDataChanged()` on success.
    - If `record != null`: show `"Watched on ${formatDate(record.watchedAt)}"`, inline `StarRatingInput`, `"Rate or Review"` button (pushes `ReviewEditorScreen`), and saved review preview if `record.opinion?.review != null`.
  - **TV section (`!widget.title.isMovie`):**
    - Render `TvProgressSection(...)` using `record?.watchedCount ?? 0`, `title.episodeCount`, `viewingService.progress(id)`, `isCompleted`.
    - If `record != null` (≥1 episode watched): show inline `StarRatingInput`, `"Rate or Review"` button (pushes `ReviewEditorScreen`), and saved review preview.
    - Render `EpisodeChecklistSection(show: title, viewingService: viewingService, onChanged: _refresh)`.
  - **CRITICAL Inline Star Wiring Rule (`MILESTONE_2.md`):**
    - When tapping a star (or Clear) directly on `TitleDetailsScreen`, **preserve the existing review**:

      ```dart
      final currentReview = widget.viewingService.record(id)?.opinion?.review;
      final err = widget.viewingService.saveOpinion(
        id,
        rating: newRating, // 1..5 or null when Clear tapped
        review: currentReview,
      );
      ```

      *(If you omit `review:`, `saveOpinion` treats it as `null` and wipes the saved review!)*

---

### Track B — Saoly (`Tracking, Diary & Review Editor`)

#### B1. `StarRatingInput` (`lib/widgets/star_rating_input.dart`)

- Renders 5 star icons (filled vs outlined based on `rating ?? 0`).
- When `!readOnly`: tapping star `i` (1–5) calls `onChanged?.call(i)`.
- When `showClear && rating != null`: displays a compact `"Clear"` button that calls `onChanged?.call(null)`.
- Reused in `TitleDetailsScreen`, `ReviewEditorScreen`, and `DiaryScreen` (`readOnly: true`).

#### B2. `TvProgressSection` (`lib/widgets/tv_progress_section.dart`)

- Displays status badge:
  - `isCompleted == true` → `"Completed"`
  - `watchedCount > 0` → `"Watching"`
  - `watchedCount == 0` → `"Unwatched"` (or subtle neutral pill)
- Displays `"$watchedCount of $totalCount episodes"` + `LinearProgressIndicator(value: progress)`.
- Handles `totalCount == 0` cleanly (`"0 of 0 episodes"`, `0%`, never Completed — **V7**).

#### B3. `EpisodeChecklistSection` (`lib/widgets/episode_checklist_section.dart`)

- Groups `show.episodes` by `episode.season` (sorted ascending by season, then `episodeNumber`).
- Reads `final watched = viewingService.record(show.id)?.watchedEpisodes ?? {};`.
- On checkbox tap for `episode`:
  - **If unticking AND `watched.length == 1 && watched.contains(episode)` (Rule V10):**
    1. Open `showDialog<bool>` (`AlertDialog`):
       - Title: `"Remove from Diary?"`
       - Content: `"Unticking the last watched episode will delete your viewing record and any saved rating or review."`
       - Actions: `"Cancel"` (returns `false`) and `"Remove"` (returns `true`).
    2. Only if confirmed (`true`), call `viewingService.untickEpisode(show.id, episode.id)`.
  - **If unticking any other episode:** call `viewingService.untickEpisode(show.id, episode.id)` directly (**V6, V9**).
  - **If ticking:** call `viewingService.tickEpisode(show.id, episode.id)` (**V3–V5, V8** — auto-removes from watchlist on final episode).
  - If an error string is returned → show `SnackBar`. Otherwise call `onChanged()`.

#### B4. `ReviewEditorScreen` (`lib/screens/review_editor_screen.dart`)

- **State (`initState`):**
  - Pre-fill from `final existing = widget.viewingService.record(widget.title.id)?.opinion;`
  - `int? _rating = existing?.rating;`
  - `final _reviewController = TextEditingController(text: existing?.review ?? '');`
- **Live validation feedback (mirrors V11–V14):**
  - Compute `final charCount = _reviewController.text.trim().length;` (or raw length; note `ViewingService` checks `review.trim().length > 500`).
  - `final isOverLimit = charCount > 500;`
  - Show counter `"$charCount / 500"` — turns error red when `isOverLimit`, and **disable** the `Save` button while `isOverLimit`.
- **Actions:**
  - **`Save`:** calls `final err = widget.viewingService.saveOpinion(widget.title.id, rating: _rating, review: _reviewController.text);`. If `err != null`, show `SnackBar(content: Text(err))`; else `Navigator.pop(context, true)`.
  - **`Cancel`:** `Navigator.pop(context, false)` — changes nothing (Milestone 1 US-5 AC).
  - **`Clear Rating & Review`:** calls `widget.viewingService.clearOpinion(widget.title.id)` (**V15** — clears opinion, keeps progress) and `Navigator.pop(context, true)`.
- **UI Layout:**
  - AppBar (`Cancel`, `"Review"`, `Save`), compact title card using `PosterImage`, `StarRatingInput(showClear: true)`, multiline `TextField`, character counter, and secondary `"Clear Rating & Review"` button.

#### B5. `DiaryScreen` (`lib/screens/diary_screen.dart`)

- **Service wiring:**
  - Reads `final records = widget.viewingService.diary();` (already sorted newest `updatedAt` first, **V16**).
- **UI & Edge States:**
  - If `records.isEmpty` → `EmptyStateView`: `"Your diary is empty"`, `"Mark a movie watched or tick an episode to start."`, button `"Browse Discover"` calling `widget.onBrowseDiscover()`.
  - Otherwise `ListView.builder` of `DiaryCard`s showing:
    - `PosterImage(assetPath: record.title.posterAsset, ...)`
    - Title + type/year
    - Date label:
      - If `record.updatedAt == record.watchedAt` → `"Watched ${formatDate(record.watchedAt)}"`
      - Else → `"Updated ${formatDate(record.updatedAt)}"`
    - If `record.opinion?.rating != null` → `StarRatingInput(rating: ..., readOnly: true)`
    - If `record.opinion?.review != null` → 2-line review snippet (`maxLines: 2, overflow: TextOverflow.ellipsis`)
    - If `!record.title.isMovie` → compact progress summary (`"${record.watchedCount} of ${record.title.episodeCount} episodes"` + mini bar or `Completed` tag)
  - Tap card → `Navigator.push` to `TitleDetailsScreen` (call `setState(() {})` + `widget.onDataChanged()` on return).

---

## 6. Complete Service-to-Screen Wiring Checklist

Verify every single Milestone 2 method is connected to at least one screen:

| Service Method                                 | Connected Screen / Widget                              | Ownerx`     |
| :--------------------------------------------- | :----------------------------------------------------- | :---------- |
| `CatalogueLoader.loadFromAssets()`           | `main.dart` startup                                  | Together    |
| `WatchlistService.isCompleted = ...`         | `main.dart` wiring                                   | Together    |
| `WatchlistService.search(query, type:)`      | `DiscoverScreen`                                     | Sokthearith |
| `WatchlistService.add(titleId)`              | `TitleDetailsScreen`                                 | Sokthearith |
| `WatchlistService.remove(titleId)`           | `TitleDetailsScreen`, `WatchlistScreen`            | Sokthearith |
| `WatchlistService.contains(titleId)`         | `TitleDetailsScreen`                                 | Sokthearith |
| `WatchlistService.list(type:)`               | `WatchlistScreen`                                    | Sokthearith |
| `ViewingService.markMovieWatched(id)`        | `TitleDetailsScreen` (Movie)                         | Sokthearith |
| `ViewingService.record(id)`                  | `TitleDetailsScreen`, `ReviewEditorScreen`         | Both        |
| `ViewingService.tickEpisode(showId, epId)`   | `EpisodeChecklistSection`                            | Saoly       |
| `ViewingService.untickEpisode(showId, epId)` | `EpisodeChecklistSection` (with V10 dialog)          | Saoly       |
| `ViewingService.progress(showId)`            | `TvProgressSection`, `DiaryScreen`                 | Saoly       |
| `ViewingService.isCompleted(id)`             | `TitleDetailsScreen`, `TvProgressSection`          | Both        |
| `ViewingService.saveOpinion(id, ...)`        | `TitleDetailsScreen` (stars), `ReviewEditorScreen` | Both        |
| `ViewingService.clearOpinion(id)`            | `ReviewEditorScreen`                                 | Saoly       |
| `ViewingService.diary()`                     | `DiaryScreen`                                        | Saoly       |

---

## 7. Phase 2 — Merge, Integration & QA (Together)

### Merge Order (Zero Conflicts)

1. **PR 1 (Thearith):** `feature/catalogue-watchlist-ui` → Saoly reviews & merges to `main`.
2. **PR 2 (Saoly):** `feature/viewing-diary-ui` → rebase/merge `main`, Thearith reviews & merges to `main`.
3. Because every file had one owner and Phase 0 locked the constructor signatures, **both PRs should merge cleanly with zero conflicts**.

### End-to-End Test Walkthrough (Run Together on Airplane Mode)

- [ ] **Journey 1 (US-1):** Search `"taxi driver"` with spaces/uppercase → finds movie; filter `TV` → only shows; search `"zzzz"` → `"No matches"` + Clear works; confirm at least 1 title displays `"No artwork"` placeholder.
- [ ] **Journey 2 (US-2):** Add `Dune: Part Two` & `Breaking Bad` to Watchlist → Watchlist shows newest added first → filter by `TV` → remove one → remove last → `"Nothing saved yet"` + `Browse Discover` jumps to Discover tab.
- [ ] **Journey 3 (US-3):** Add `Taxi Driver` to Watchlist → open Details → tap `Mark as Watched` → confirm it **disappears from Watchlist**, shows `"Watched on [date]"`, and trying to re-add to Watchlist is rejected (`"You already watched this."`).
- [ ] **Journey 4 (US-4):** Add `Breaking Bad` to Watchlist → tick E1 (`Watching`, `1 of 6`, appears in Diary) → untick E1 → confirm `"Remove from Diary?"` dialog appears → Cancel keeps E1 → Remove deletes it from Diary → tick all 6 episodes → switches to `Completed` and **disappears from Watchlist** → untick E6 → returns to `Watching` and does **NOT** reappear in Watchlist.
- [ ] **Journey 5 (US-5):** Open `ReviewEditorScreen` → type 501 chars → counter turns red & `Save` disables → shorten to ≤500 & pick 4 stars → `Save` → returns to Details with updated stars/review → tap star directly on Details → confirm **review is NOT wiped** → open editor & tap `Clear Rating & Review` → opinion clears while watched status/episodes stay intact.
- [ ] **Journey 6 (US-6):** Open `Diary` → confirm newest updated item is at the top → tap a diary card → opens `TitleDetailsScreen`.
- [ ] **Offline & Tests:** Turn on **Airplane Mode**, reinstall app, repeat above; run `flutter test` (all 60 service tests + new smoke widget tests pass with 0 failures) and `flutter analyze` (0 errors).

---

## 8. Suggested Timeline

| Phase                   | Owner                 | Work                                                                                                                                                  |
| :---------------------- | :-------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Day 1 (1–2h)** | Together              | Phase 0: theme, fonts/posters setup, `main.dart`, `AppShell`, widget stubs → merge `feature/ui-foundation`                                     |
| **Days 2–4**     | Sokthearith (Track A) | `PosterImage`, `EmptyStateView`, `MediaTypeFilterBar`, `AppBottomNavigation`, `DiscoverScreen`, `WatchlistScreen`, `TitleDetailsScreen` |
| **Days 2–4**     | Saoly (Track B)       | `StarRatingInput`, `TvProgressSection`, `EpisodeChecklistSection` (with V10 dialog), `ReviewEditorScreen`, `DiaryScreen`                    |
| **Day 5**         | Together              | Cross-review PRs, merge both branches, run full End-to-End QA in Airplane Mode, add basic widget smoke tests                                          |
