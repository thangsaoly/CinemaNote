import 'package:cinemanote/app_shell.dart';
import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/screens/title_details_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_catalogue.dart';

// Track A smoke tests: Discover, Watchlist and Title Details wired to the services.

late WatchlistService watchlist;
late ViewingService viewing;

void createServices([List<MediaTitle>? catalogue]) {
  final titles = catalogue ?? fakeCatalogue();
  watchlist = WatchlistService(titles);
  viewing = ViewingService(titles, watchlist);
  watchlist.isCompleted = viewing.isCompleted;
}

// Phone-sized screen (360 x 780 logical pixels) so the grid lays out like on a device.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> pumpShell(WidgetTester tester) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: AppShell(watchlistService: watchlist, viewingService: viewing),
    ),
  );
}

Future<void> pumpDetails(WidgetTester tester, String titleId) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: TitleDetailsScreen(
        title: watchlist.findTitle(titleId)!,
        watchlistService: watchlist,
        viewingService: viewing,
        onDataChanged: () {},
      ),
    ),
  );
}

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(createServices);

  group('Discover', () {
    testWidgets(
      'S1 search with no matches shows empty state, Clear Search resets',
      (tester) async {
        await pumpShell(tester);
        expect(find.text('Test Movie'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'zzzz');
        await tester.pump();
        expect(find.text('No matches for "zzzz"'), findsOneWidget);
        expect(find.text('Test Movie'), findsNothing);

        await tester.tap(find.text('Clear Search'));
        await tester.pump();
        expect(find.text('Test Movie'), findsOneWidget);
      },
    );

    testWidgets('search ignores case and spaces', (tester) async {
      await pumpShell(tester);
      await tester.enterText(find.byType(TextField), '  TEST MOVIE ');
      await tester.pump();
      expect(find.text('Test Movie'), findsOneWidget);
      expect(find.text('Other Movie'), findsNothing);
    });

    testWidgets('TV chip shows only shows', (tester) async {
      await pumpShell(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'TV'));
      await tester.pump();
      expect(find.text('Test Show'), findsOneWidget);
      expect(find.text('Test Movie'), findsNothing);
    });

    testWidgets('S9 title without a poster shows the placeholder', (
      tester,
    ) async {
      await pumpShell(tester);
      expect(find.text('No artwork'), findsWidgets);
    });
  });

  group('Watchlist', () {
    testWidgets('S7 empty list offers Browse Discover, which switches tab', (
      tester,
    ) async {
      await pumpShell(tester);
      await openTab(tester, 'Watchlist');
      expect(find.text('Nothing saved yet'), findsOneWidget);

      await tester.tap(find.text('Browse Discover'));
      await tester.pumpAndSettle();
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('S6 newest first, filter, and S5 remove', (tester) async {
      var clock = DateTime(2026, 1, 1);
      final titles = fakeCatalogue();
      watchlist = WatchlistService(titles, now: () => clock);
      viewing = ViewingService(titles, watchlist);
      watchlist.isCompleted = viewing.isCompleted;

      watchlist.add('movie-1');
      clock = DateTime(2026, 1, 2);
      watchlist.add('show-1');

      await pumpShell(tester);
      await openTab(tester, 'Watchlist');

      final showY = tester.getTopLeft(find.text('Test Show')).dy;
      final movieY = tester.getTopLeft(find.text('Test Movie')).dy;
      expect(showY, lessThan(movieY));
      expect(find.textContaining('Added Jan 2, 2026'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Movies'));
      await tester.pump();
      expect(find.text('Test Show'), findsNothing);

      await tester.tap(find.byTooltip('Remove from watchlist'));
      await tester.pumpAndSettle();
      expect(watchlist.contains('movie-1'), isFalse);
      expect(find.text('No movies saved'), findsOneWidget);
    });
  });

  group('Title Details', () {
    testWidgets('add from Discover shows up in Watchlist', (tester) async {
      await pumpShell(tester);
      await tester.tap(find.text('Test Movie'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add to Watchlist'));
      await tester.pump();
      expect(watchlist.contains('movie-1'), isTrue);
      expect(find.text('Remove from Watchlist'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await openTab(tester, 'Watchlist');
      expect(find.text('Test Movie'), findsOneWidget);
    });

    testWidgets(
      'V2 Mark as Watched removes from watchlist; re-add asks to rewatch',
      (tester) async {
        watchlist.add('movie-1');
        await pumpDetails(tester, 'movie-1');

        await tester.tap(find.text('Mark as Watched'));
        await tester.pump();
        expect(watchlist.contains('movie-1'), isFalse);
        expect(find.textContaining('Watched on'), findsOneWidget);
        expect(find.text('Mark as Watched'), findsNothing);
        expect(find.text('Rate or Review'), findsOneWidget);

        // No: keeps the watched record and stays off the watchlist.
        await tester.tap(find.text('Add to Watchlist'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('already watched. Do you want to rewatch it?'),
          findsOneWidget,
        );
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();
        expect(watchlist.contains('movie-1'), isFalse);
        expect(viewing.record('movie-1'), isNotNull);

        // Yes: resets viewing data and adds to watchlist.
        await tester.tap(find.text('Add to Watchlist'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();
        expect(watchlist.contains('movie-1'), isTrue);
        expect(viewing.record('movie-1'), isNull);
        expect(find.text('Remove from Watchlist'), findsOneWidget);
        expect(find.text('Mark as Watched'), findsOneWidget);
      },
    );

    testWidgets('completed TV show re-add asks rewatch and resets episodes', (
      tester,
    ) async {
      viewing.tickEpisode('show-1', 'show-1-s1e1');
      viewing.tickEpisode('show-1', 'show-1-s1e2');
      await pumpDetails(tester, 'show-1');
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.text('Add to Watchlist'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('TV show is already watched'),
        findsOneWidget,
      );
      await tester.tap(find.text('Yes'));
      await tester.pumpAndSettle();

      expect(viewing.record('show-1'), isNull);
      expect(watchlist.contains('show-1'), isTrue);
      expect(find.text('0 of 2 episodes'), findsOneWidget);
      expect(find.text('Remove from Watchlist'), findsOneWidget);
    });

    testWidgets('inline star keeps the saved review', (tester) async {
      viewing.markMovieWatched('movie-1');
      viewing.saveOpinion('movie-1', rating: 2, review: 'Loved the ending.');
      await pumpDetails(tester, 'movie-1');

      // 4th star
      await tester.tap(find.byIcon(Icons.star_outline_rounded).at(1));
      await tester.pump();

      final opinion = viewing.record('movie-1')!.opinion!;
      expect(opinion.rating, 4);
      expect(opinion.review, 'Loved the ending.');
      expect(find.text('Loved the ending.'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(viewing.record('movie-1')!.opinion!.rating, isNull);
      expect(viewing.record('movie-1')!.opinion!.review, 'Loved the ending.');
    });

    testWidgets('TV show shows progress and no Mark as Watched', (
      tester,
    ) async {
      await pumpDetails(tester, 'show-1');
      expect(find.text('Mark as Watched'), findsNothing);
      expect(find.text('0 of 2 episodes'), findsOneWidget);
      expect(find.text('Rate or Review'), findsNothing);

      viewing.tickEpisode('show-1', 'show-1-s1e1');
      await pumpDetails(tester, 'show-1');
      expect(find.text('1 of 2 episodes'), findsOneWidget);
      expect(find.text('Rate or Review'), findsOneWidget);
    });
  });
}
