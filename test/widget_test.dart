import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:reelplay/core/network/tmdb_dio_client.dart';
import 'package:reelplay/main.dart';
import 'package:reelplay/model/popular.dart' as pop;
import 'package:reelplay/repository/tmdb_repository.dart';
import 'helpers/test_fixtures.dart';

class MockTmdbRepository extends Mock implements TmdbRepository {}

void main() {
  late MockTmdbRepository mockRepo;

  setUp(() {
    mockRepo = MockTmdbRepository();
    when(() => mockRepo.getNowPlaying()).thenAnswer((_) async => sampleNowPlaying);
    when(() => mockRepo.getPopular()).thenAnswer((_) async => samplePopular);
    when(() => mockRepo.getTopRated()).thenAnswer((_) async => sampleTopRated);
    when(() => mockRepo.getUpcoming()).thenAnswer((_) async => sampleUpcoming);
    when(() => mockRepo.getGenres()).thenAnswer((_) async => sampleGenres);
    when(() => mockRepo.getMovieDetails(any())).thenAnswer((_) async => sampleMovieDetails);
    when(() => mockRepo.getMovieImages(any())).thenAnswer((_) async => sampleMovieImages);
    when(() => mockRepo.getMovieVideos(any())).thenAnswer((_) async => sampleMovieVideos);
  });

  testWidgets('ReelPlay home screen displays branding, genres, and movie sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    expect(find.text('ReelPlay'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Interstellar Odyssey'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Popular'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Now Playing'), findsOneWidget);
    expect(find.text('Popular'), findsOneWidget);
    expect(find.text('Neon Horizon'), findsOneWidget);
  });

  testWidgets('Tapping Explore Movie navigates to MovieDetailScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore Movie'));
    await tester.pumpAndSettle();

    expect(find.text('Watch Trailer'), findsOneWidget);
    expect(find.text('Synopsis'), findsOneWidget);
    expect(find.text('"Beyond the stars lies destiny."'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ReelPlay Studios'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ReelPlay Studios'), findsOneWidget);
  });

  testWidgets('HomeScreen shows ErrorView and retries on tap', (
    WidgetTester tester,
  ) async {
    var shouldFail = true;
    when(() => mockRepo.getNowPlaying()).thenAnswer((_) async {
      if (shouldFail) {
        throw const TmdbException('Network unavailable');
      }
      return sampleNowPlaying;
    });

    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    expect(find.text('Something Went Wrong'), findsOneWidget);
    expect(find.text('Network unavailable'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Try Again'));
    await tester.pumpAndSettle();

    expect(find.text('ReelPlay'), findsOneWidget);
    expect(find.text('Interstellar Odyssey'), findsWidgets);
  });

  testWidgets('Search tab searches and renders movie results', (
    WidgetTester tester,
  ) async {
    when(() => mockRepo.searchMovies('neon')).thenAnswer((_) async => samplePopular);
    when(() => mockRepo.searchMovies('none')).thenAnswer(
      (_) async => pop.Popular(page: 1, results: const [], totalPages: 1, totalResults: 0),
    );

    await tester.pumpWidget(ReelPlayApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Discover & Search'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'neon');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();

    expect(find.text('Neon Horizon'), findsWidgets);
  });
}
