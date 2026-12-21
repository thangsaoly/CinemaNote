import 'package:cinemanote/model/episode.dart';
import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/model/media_type.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/episode_checklist_section.dart';
import 'package:cinemanote/widgets/tv_progress_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_catalogue.dart';

late WatchlistService watchlist;
late ViewingService viewing;

MediaTitle multiSeasonShow() => MediaTitle(
  id: 'multi-show',
  title: 'Multi Season Show',
  type: MediaType.tv,
  year: 2020,
  synopsis: '...',
  episodes: const [
    Episode(
      id: 'm-s2e1',
      season: 2,
      episodeNumber: 1,
      title: 'Second Season Start',
    ),
    Episode(
      id: 'm-s1e2',
      season: 1,
      episodeNumber: 2,
      title: 'First Season Second',
    ),
    Episode(
      id: 'm-s1e1',
      season: 1,
      episodeNumber: 1,
      title: 'First Season First',
    ),
  ],
);

Future<void> pumpChecklist(
  WidgetTester tester, {
  required List<MediaTitle> catalogue,
  required MediaTitle show,
  VoidCallback? onChanged,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  watchlist = WatchlistService(catalogue);
  viewing = ViewingService(catalogue, watchlist);
  watchlist.isCompleted = viewing.isCompleted;

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceMd),
            child: EpisodeChecklistSection(
              show: show,
              viewingService: viewing,
              onChanged: () {
                setState(() {});
                onChanged?.call();
              },
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('groups seasons ascending and episodes in order', (
    tester,
  ) async {
    final show = multiSeasonShow();
    await pumpChecklist(tester, catalogue: [show], show: show);

    expect(find.text('Season 1'), findsOneWidget);
    expect(find.text('Season 2'), findsOneWidget);
    expect(find.text('1. First Season First'), findsOneWidget);
    expect(find.text('2. First Season Second'), findsOneWidget);
    expect(find.text('1. Second Season Start'), findsOneWidget);
    expect(find.text('Episodes (0/3)'), findsOneWidget);

    final s1 = tester.getTopLeft(find.text('Season 1')).dy;
    final e1 = tester.getTopLeft(find.text('1. First Season First')).dy;
    final e2 = tester.getTopLeft(find.text('2. First Season Second')).dy;
    final s2 = tester.getTopLeft(find.text('Season 2')).dy;
    final e3 = tester.getTopLeft(find.text('1. Second Season Start')).dy;
    expect(s1, lessThan(e1));
    expect(e1, lessThan(e2));
    expect(e2, lessThan(s2));
    expect(s2, lessThan(e3));
  });

  testWidgets('ticking and unticking a non-last episode has no dialog', (
    tester,
  ) async {
    final show = multiSeasonShow();
    var changes = 0;
    await pumpChecklist(
      tester,
      catalogue: [show],
      show: show,
      onChanged: () => changes++,
    );

    Future<void> tapEpisode(String id) async {
      await tester.tap(find.byKey(ValueKey('episode-$id')));
      await tester.pumpAndSettle();
    }

    await tapEpisode('m-s1e1');
    expect(changes, 1);
    expect(viewing.record(show.id)!.watchedCount, 1);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const ValueKey('episode-m-s1e1')),
          )
          .value,
      isTrue,
    );
    expect(find.text('Episodes (1/3)'), findsOneWidget);

    await tapEpisode('m-s1e2');
    expect(viewing.record(show.id)!.watchedCount, 2);
    expect(find.text('Episodes (2/3)'), findsOneWidget);

    // Untick one of two watched episodes: no confirmation dialog.
    await tapEpisode('m-s1e1');
    expect(find.text('Remove from Diary?'), findsNothing);
    expect(viewing.record(show.id)!.watchedCount, 1);
    expect(
      viewing.record(show.id)!.watchedEpisodes.any((e) => e.id == 'm-s1e2'),
      isTrue,
    );
    expect(find.text('Episodes (1/3)'), findsOneWidget);
  });

  testWidgets('unticking the only watched episode asks, Cancel keeps it', (
    tester,
  ) async {
    final show = multiSeasonShow();
    var changes = 0;
    await pumpChecklist(
      tester,
      catalogue: [show],
      show: show,
      onChanged: () => changes++,
    );

    await tester.tap(find.byKey(const ValueKey('episode-m-s1e1')));
    await tester.pumpAndSettle();
    expect(changes, 1);

    await tester.tap(find.byKey(const ValueKey('episode-m-s1e1')));
    await tester.pumpAndSettle();
    expect(find.text('Remove from Diary?'), findsOneWidget);
    expect(
      find.textContaining('delete your viewing record'),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Remove from Diary?'), findsNothing);
    expect(viewing.record(show.id)!.watchedCount, 1);
    expect(changes, 1);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const ValueKey('episode-m-s1e1')),
          )
          .value,
      isTrue,
    );
  });

  testWidgets('unticking the only watched episode, Remove deletes record', (
    tester,
  ) async {
    final show = multiSeasonShow();
    await pumpChecklist(tester, catalogue: [show], show: show);

    await tester.tap(find.byKey(const ValueKey('episode-m-s1e1')));
    await tester.pumpAndSettle();
    expect(viewing.record(show.id), isNotNull);

    await tester.tap(find.byKey(const ValueKey('episode-m-s1e1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(viewing.record(show.id), isNull);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const ValueKey('episode-m-s1e1')),
          )
          .value,
      isFalse,
    );
    expect(find.text('Episodes (0/3)'), findsOneWidget);
  });

  testWidgets('service error shows a SnackBar and does not call onChanged', (
    tester,
  ) async {
    final show = multiSeasonShow();
    var changes = 0;
    // The service's catalogue does not contain multi-show.
    await pumpChecklist(
      tester,
      catalogue: fakeCatalogue(),
      show: show,
      onChanged: () => changes++,
    );

    await tester.tap(find.byKey(const ValueKey('episode-m-s1e1')));
    await tester.pumpAndSettle();

    expect(find.text('Show not found.'), findsOneWidget);
    expect(changes, 0);
  });

  testWidgets('TvProgressSection with zero episodes is never Completed', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: TvProgressSection(
            watchedCount: 0,
            totalCount: 0,
            progress: 0,
            isCompleted: true,
          ),
        ),
      ),
    );

    expect(find.text('Unwatched'), findsOneWidget);
    expect(find.text('Completed'), findsNothing);
    expect(find.text('0 of 0 episodes'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });

  testWidgets('TvProgressSection still shows Completed for real completion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: TvProgressSection(
            watchedCount: 6,
            totalCount: 6,
            progress: 1,
            isCompleted: true,
          ),
        ),
      ),
    );

    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('6 of 6 episodes'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });
}
