import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/screens/diary_screen.dart';
import 'package:cinemanote/screens/title_details_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/star_rating_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_catalogue.dart';

late List<MediaTitle> titles;
late WatchlistService watchlist;
late ViewingService viewing;
late DateTime currentTime;

void createServices() {
  currentTime = DateTime(2026, 12, 2, 10);
  titles = fakeCatalogue();
  watchlist = WatchlistService(titles, now: () => currentTime);
  viewing = ViewingService(titles, watchlist, now: () => currentTime);
  watchlist.isCompleted = viewing.isCompleted;
}

Future<void> pumpDiary(
  WidgetTester tester, {
  VoidCallback? onBrowseDiscover,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: DiaryScreen(
        watchlistService: watchlist,
        viewingService: viewing,
        onDataChanged: () {},
        onBrowseDiscover: onBrowseDiscover ?? () {},
      ),
    ),
  );
}

void main() {
  setUp(createServices);

  testWidgets('empty diary shows the empty state and Browse Discover', (
    tester,
  ) async {
    var browsed = false;
    await pumpDiary(tester, onBrowseDiscover: () => browsed = true);

    expect(find.text('Your diary is empty'), findsOneWidget);
    await tester.tap(find.text('Browse Discover'));
    expect(browsed, isTrue);
  });

  testWidgets('movie card shows date, stars and quoted review; tap opens details', (
    tester,
  ) async {
    viewing.markMovieWatched('movie-1');
    viewing.saveOpinion('movie-1', rating: 5, review: 'Masterpiece cinema.');
    await pumpDiary(tester);

    expect(find.text('Test Movie'), findsOneWidget);
    expect(find.textContaining('Watched Dec 2, 2026'), findsOneWidget);
    expect(find.text('"Masterpiece cinema."'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is StarRatingInput && widget.readOnly,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Test Movie'));
    await tester.pumpAndSettle();

    expect(find.byType(TitleDetailsScreen), findsOneWidget);
    expect(find.textContaining('Watched on Dec 2, 2026'), findsOneWidget);
    expect(find.text('Rate or Review'), findsOneWidget);
  });

  testWidgets('TV card shows Updated date, episode progress and Completed', (
    tester,
  ) async {
    currentTime = DateTime(2026, 12, 1, 10);
    viewing.tickEpisode('show-1', 'show-1-s1e1');
    currentTime = DateTime(2026, 12, 2, 10);
    viewing.tickEpisode('show-1', 'show-1-s1e2');
    await pumpDiary(tester);

    expect(find.text('Test Show'), findsOneWidget);
    expect(find.textContaining('Updated Dec 2, 2026'), findsOneWidget);
    expect(find.text('Progress: 2 / 2 eps'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('diary lists newest updated first', (tester) async {
    currentTime = DateTime(2026, 12, 1, 10);
    viewing.markMovieWatched('movie-1');
    currentTime = DateTime(2026, 12, 2, 10);
    viewing.tickEpisode('show-1', 'show-1-s1e1');
    await pumpDiary(tester);

    final showY = tester.getTopLeft(find.text('Test Show')).dy;
    final movieY = tester.getTopLeft(find.text('Test Movie')).dy;
    expect(showY, lessThan(movieY));
  });
}
