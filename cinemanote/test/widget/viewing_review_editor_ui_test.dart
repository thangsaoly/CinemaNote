import 'package:cinemanote/model/media_title.dart';
import 'package:cinemanote/screens/review_editor_screen.dart';
import 'package:cinemanote/service/viewing_service.dart';
import 'package:cinemanote/service/watchlist_service.dart';
import 'package:cinemanote/theme/app_theme.dart';
import 'package:cinemanote/widgets/star_rating_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_catalogue.dart';

late List<MediaTitle> titles;
late WatchlistService watchlist;
late ViewingService viewing;

void createServices() {
  titles = fakeCatalogue();
  watchlist = WatchlistService(titles);
  viewing = ViewingService(titles, watchlist);
  watchlist.isCompleted = viewing.isCompleted;
}

Future<void> pumpEditor(
  WidgetTester tester, {
  ValueChanged<bool?>? onResult,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReviewEditorScreen(
                      title: titles.first,
                      viewingService: viewing,
                    ),
                  ),
                );
                onResult?.call(result);
              },
              child: const Text('open editor'),
            ),
          ),
        ),
      ),
    ),
  );

  await tester.tap(find.text('open editor'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(createServices);

  testWidgets('prefills saved rating and review', (tester) async {
    viewing.markMovieWatched('movie-1');
    viewing.saveOpinion('movie-1', rating: 4, review: 'Great');
    await pumpEditor(tester);

    final stars = tester.widget<StarRatingInput>(find.byType(StarRatingInput));
    expect(stars.rating, 4);
    expect(find.text('Great'), findsOneWidget);
    expect(find.text('5 / 500 characters'), findsOneWidget);
  });

  testWidgets('over 500 characters shows error and disables Save', (
    tester,
  ) async {
    viewing.markMovieWatched('movie-1');
    await pumpEditor(tester);

    await tester.enterText(find.byType(TextField), 'a' * 501);
    await tester.pump();
    expect(find.text('501 / 500 — Max 500 chars'), findsOneWidget);
    final disabledSave = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(disabledSave.onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'a' * 500);
    await tester.pump();
    expect(find.text('500 / 500 characters'), findsOneWidget);
    final enabledSave = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save'),
    );
    expect(enabledSave.onPressed, isNotNull);
  });

  testWidgets('Save stores trimmed review, rating and pops true', (
    tester,
  ) async {
    viewing.markMovieWatched('movie-1');
    bool? result;
    await pumpEditor(tester, onResult: (value) => result = value);

    // 4th star (all stars are empty at first)
    await tester.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '  Great movie  ');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    final opinion = viewing.record('movie-1')!.opinion!;
    expect(opinion.rating, 4);
    expect(opinion.review, 'Great movie');
    expect(find.byType(ReviewEditorScreen), findsNothing);
  });

  testWidgets('Cancel discards changes and pops false', (tester) async {
    viewing.markMovieWatched('movie-1');
    viewing.saveOpinion('movie-1', rating: 2, review: 'Meh');
    bool? result;
    await pumpEditor(tester, onResult: (value) => result = value);

    await tester.enterText(find.byType(TextField), 'Changed');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
    final opinion = viewing.record('movie-1')!.opinion!;
    expect(opinion.rating, 2);
    expect(opinion.review, 'Meh');
  });

  testWidgets('Clear next to stars clears only the rating', (tester) async {
    viewing.markMovieWatched('movie-1');
    viewing.saveOpinion('movie-1', rating: 4, review: 'Great');
    await pumpEditor(tester);

    await tester.tap(find.text('Clear'));
    await tester.pump();
    expect(
      tester.widget<StarRatingInput>(find.byType(StarRatingInput)).rating,
      isNull,
    );
    expect(find.text('Great'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final opinion = viewing.record('movie-1')!.opinion!;
    expect(opinion.rating, isNull);
    expect(opinion.review, 'Great');
  });

  testWidgets('Clear Rating & Review clears fields and stays on screen', (
    tester,
  ) async {
    viewing.markMovieWatched('movie-1');
    viewing.saveOpinion('movie-1', rating: 5, review: 'Best');
    bool? result;
    await pumpEditor(tester, onResult: (value) => result = value);

    await tester.tap(find.text('Clear Rating & Review'));
    await tester.pumpAndSettle();

    expect(result, isNull); // still on the editor, did not pop
    expect(find.byType(ReviewEditorScreen), findsOneWidget);
    expect(viewing.record('movie-1'), isNotNull);
    expect(viewing.record('movie-1')!.opinion, isNull);
    expect(
      tester.widget<StarRatingInput>(find.byType(StarRatingInput)).rating,
      isNull,
    );
    expect(find.text('0 / 500 characters'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(viewing.record('movie-1')!.opinion, isNull);
  });

  testWidgets('Ctrl+Z undoes one character at a time', (tester) async {
    viewing.markMovieWatched('movie-1');
    await pumpEditor(tester);
    final field = find.byType(TextField);

    await tester.enterText(field, 'a');
    await tester.pump();
    await tester.enterText(field, 'ab');
    await tester.pump();
    await tester.enterText(field, 'abc');
    await tester.pump();
    expect(find.text('3 / 500 characters'), findsOneWidget);

    Future<void> ctrlZ() async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    await ctrlZ();
    expect(find.text('2 / 500 characters'), findsOneWidget);
    expect(find.text('ab'), findsOneWidget);

    await ctrlZ();
    expect(find.text('1 / 500 characters'), findsOneWidget);
    expect(find.text('a'), findsOneWidget);

    await ctrlZ();
    expect(find.text('0 / 500 characters'), findsOneWidget);
  });
}
