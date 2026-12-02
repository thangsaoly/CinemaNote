# CinemaNote — Milestone 3: UI & Flutter Widget Specification

**Course:** Mobile Dev Term 1 · Gen 11  
**Team:** Kheng Sokthearith (Catalogue & Watchlist) · Thang Saoly (Viewing & Diary)  
**Diagrams (draw.io):**
- [`docs/cinemanote_wireframes.drawio`](docs/cinemanote_wireframes.drawio) — 4 tabs: `1.2 Wireframes (Low-Fi)`, `1.1 User Flows (US-1 to US-6)`, `1.3 User Flows with Wireframes`, `2.0 App Widgets (2.1 & 2.2)`
- [`docs/cinemanote_uml.drawio`](docs/cinemanote_uml.drawio) — 2 tabs: `UML Class Diagram (Codebase)` + `UML Activity / User Flows (US-1..6)`

---

## 1. UI Specification

### 1.1 User Flows (US-1 to US-6)

All 6 flows are drawn in [`docs/cinemanote_wireframes.drawio`](docs/cinemanote_wireframes.drawio) (Tab `1.1 User Flows (US-1 to US-6)`) and [`docs/cinemanote_uml.drawio`](docs/cinemanote_uml.drawio) (Tab `UML Activity / User Flows (US-1..6)`). Every flow maps directly to Milestone 2 service rules.

| User Story | Flow Summary (Happy Path) | Alternative / Error Path (Acceptance Criteria) | Service Calls |
| :--- | :--- | :--- | :--- |
| **US-1 – Find a title** | `DiscoverScreen` → type query and/or tap `All / Movies / TV` chip → matches found → tap title tile → `TitleDetailsScreen` | No matches → `DiscoverScreen (No Results)` shows `"No matches for '...'"` + Clear button → resets list (**S1**) | `WatchlistService.search(query, type: ...)` |
| **US-2 – Plan what to watch** | `TitleDetailsScreen` → tap `"+ Add to Watchlist"` → entry saved → open `WatchlistScreen` → filter (`All / Movies / TV`) or tap `✕` to remove | Refuses duplicate (`"Already in your watchlist."`, **S3**) or completed title (`"You already watched this."`, **S4**); removing last item shows `WatchlistScreen (Empty)` (**S5–S7**) | `WatchlistService.add`, `remove`, `list` |
| **US-3 – Log a movie as watched** | `TitleDetailsScreen (Movie)` → tap `"Mark as Watched"` → creates `ViewingRecord`, removes from Watchlist → shows `"Watched on [date]"` + Stars + `"Rate or Review"` | Already watched or non-movie ID → error banner `"Already watched."` / `"Not a movie."` (**V1–V2**) | `ViewingService.markMovieWatched` |
| **US-4 – Track TV progress** | `TitleDetailsScreen (TV)` → tap episode checkbox → updates progress bar & `Watching` badge; ticking final episode marks `Completed` & removes from Watchlist (**V8**) | Unticking the **last watched episode** → shows `"Remove from Diary?"` confirmation dialog → Confirm deletes `ViewingRecord` & `Opinion` (**V10**), never re-added to Watchlist (**V9**); Cancel keeps checked | `ViewingService.tickEpisode`, `untickEpisode`, `progress`, `isCompleted` |
| **US-5 – Record my opinion** | `TitleDetailsScreen (Watched)` → tap `"Rate or Review"` → `ReviewEditorScreen` → select 1–5 stars and/or type ≤500 chars → tap `Save` → trims text, updates `Opinion` & `updatedAt` | Review > 500 chars → error counter `"512 / 500"` & Save disabled (**V12/V14**); tap `"Clear"` → clears `Opinion` while keeping watch progress (**V15**) | `ViewingService.saveOpinion`, `clearOpinion` |
| **US-6 – Revisit and persist diary** | Bottom nav → tap `Diary` → `DiaryScreen` lists all `ViewingRecord` cards newest `updatedAt` first (**V16**) → tap card → `TitleDetailsScreen` | 0 records → `DiaryScreen (Empty)` displays `"Your diary is empty"` + `Browse Discover` button | `ViewingService.diary()` |

---

### 1.2 Low-Fidelity Wireframes

Drawn in strict monochrome using basic shapes only (rectangles, circles, lines, text, X-box placeholders) in [`docs/cinemanote_wireframes.drawio`](docs/cinemanote_wireframes.drawio) (Tab `1.2 Wireframes (Low-Fi)`).

**Core Views (reverse-engineered to low-fi from Figma "Afterglow"):**
1. `DiscoverScreen` — Search bar with clear (`✕`), `All / Movies / TV` chips, 2-column poster grid (including a `No artwork` placeholder tile for rule **S9**), bottom navigation bar.
2. `TitleDetailsScreen (Movie)` — Back button, poster placeholder, `MOVIE` badge, title/year/synopsis, `+ Add to Watchlist` & `Mark as Watched`; watched state swaps to `Watched on [date]`, inline 5-star row + `Clear`, and `Rate or Review →`.
3. `TitleDetailsScreen (TV)` — Back button, header, `+ Watchlist`, `Watching` / `Completed` badge + progress bar (`3 of 6 episodes`), inline stars + `Rate / Review`, season-grouped episode checklist.
4. `WatchlistScreen` — `All / Movies / TV` filter chips, newest-first rows with thumbnail placeholder and remove (`✕`) icon, bottom navigation bar.
5. `DiaryScreen` — Newest-first (`updatedAt DESC`) diary cards showing poster, title, `Watched / Updated [date]`, stars, and review snippet or episode progress, bottom navigation bar.
6. `ReviewEditorScreen` — `Cancel` / `Save` app bar, compact title summary card, 1–5 star selector with `Clear`, multiline review box, `142 / 500` counter, and `Clear Rating & Review` button.

**Alternative, Empty & Error States Included:**
- `DiscoverScreen (No Results)` (**S1**)
- `WatchlistScreen (Empty)` (**S7**)
- `TitleDetails (Error Banner)` (**S3 / S4**)
- `Untick Confirm Dialog` (**V10**)
- `DiaryScreen (Empty)` (**V16**)
- `ReviewEditor (Too Long)` (**V12 / V14**)

---

### 1.3 User Flows with Wireframes

Drawn in [`docs/cinemanote_wireframes.drawio`](docs/cinemanote_wireframes.drawio) (Tab `1.3 User Flows with Wireframes`), with **one dedicated wireframe flow per user story (`US-1` through `US-6`)**. Every screen box is replaced with its low-fidelity wireframe, arrows are labeled with exact user actions, and error/empty screens appear directly on the branch paths.

---

## 2. Flutter App Widgets

### 2.1 Screen Decomposition

All rules live in `WatchlistService` and `ViewingService`; screens only invoke service methods, handle errors, and refresh via `setState`.

```text
DiscoverScreen
├── AppBar (title: "Discover")
├── SearchInputBar (query, onChanged, onClear)
├── MediaTypeFilterBar ★
├── GridView
│   └── CatalogueTile (repeated per title)
│       └── PosterImage ★
├── EmptyStateView ★ (when results are empty)
└── AppBottomNavigation ★ (currentIndex: 0)

TitleDetailsScreen
├── AppBar (Back button)
├── TitleHeaderSection
│   ├── PosterImage ★
│   └── TitleMetadataColumn (type badge, title, year, synopsis)
├── WatchlistToggleButton
├── MovieActionSection (when title.isMovie)
│   ├── MarkWatchedButton / WatchedDateBanner
│   ├── StarRatingInput ★
│   └── RateOrReviewButton
├── TvProgressSection (when !title.isMovie)
│   ├── StatusBadge ("Watching" / "Completed")
│   ├── EpisodeProgressBar ("3 of 6 episodes")
│   ├── StarRatingInput ★
│   └── RateOrReviewButton
└── EpisodeChecklistSection (TV only, grouped by season)
    └── EpisodeTile (checkbox + episode title; triggers UntickConfirmDialog on last watched episode)

WatchlistScreen
├── AppBar (title: "Watchlist")
├── MediaTypeFilterBar ★
├── ListView
│   └── WatchlistRowTile (repeated per WatchlistEntry)
│       ├── PosterImage ★
│       └── RemoveBookmarkButton
├── EmptyStateView ★ (when list is empty)
└── AppBottomNavigation ★ (currentIndex: 1)

DiaryScreen
├── AppBar (title: "Diary")
├── ListView
│   └── DiaryCard (repeated per ViewingRecord, sorted by updatedAt DESC)
│       ├── PosterImage ★
│       ├── StarRatingInput ★ (readOnly: true)
│       └── ReviewSnippet / ProgressSummaryRow
├── EmptyStateView ★ (when diary is empty)
└── AppBottomNavigation ★ (currentIndex: 2)

ReviewEditorScreen
├── AppBar (Cancel, title: "Review", Save button — disabled when > 500 chars)
├── CompactTitleBanner
│   └── PosterImage ★
├── StarRatingInput ★ (showClear: true)
├── ReviewTextField (multiline input + live "X / 500" character counter)
└── ClearOpinionButton
```

---

### 2.2 Reusable Widgets (`lib/widgets/`)

All reusable widgets live in the shared `lib/widgets/` folder, separate from screen-specific widgets in `lib/screens/`.

| Widget | Used In (≥ 2 Screens) | Parameters |
| :--- | :--- | :--- |
| `AppBottomNavigation` | `DiscoverScreen`, `WatchlistScreen`, `DiaryScreen` | `currentIndex: int`, `onTabSelected: ValueChanged<int>` |
| `PosterImage` | `DiscoverScreen`, `TitleDetailsScreen`, `WatchlistScreen`, `DiaryScreen`, `ReviewEditorScreen` | `assetPath: String?`, `width: double`, `height: double` |
| `MediaTypeFilterBar` | `DiscoverScreen`, `WatchlistScreen` | `selectedType: MediaType?`, `onChanged: ValueChanged<MediaType?>` |
| `EmptyStateView` | `DiscoverScreen`, `WatchlistScreen`, `DiaryScreen` | `title: String`, `message: String`, `actionLabel: String?`, `onAction: VoidCallback?` |
| `StarRatingInput` | `TitleDetailsScreen`, `ReviewEditorScreen`, `DiaryScreen` | `rating: int?`, `onChanged: ValueChanged<int?>?`, `showClear: bool`, `readOnly: bool` |

---

## 3. UML Class Diagram (From Existing Codebase)

Derived directly from `cinemanote/lib/model/` (`MediaType`, `MediaTitle`, `Episode`, `WatchlistEntry`, `ViewingRecord`, `Opinion`) and `cinemanote/lib/service/` (`CatalogueLoader`, `WatchlistService`, `ViewingService`) — see [`docs/cinemanote_uml.drawio`](docs/cinemanote_uml.drawio).
