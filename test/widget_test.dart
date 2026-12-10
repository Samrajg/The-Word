import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:the_word/core/state/app_state.dart';
import 'package:the_word/core/theme/app_theme.dart';
import 'package:the_word/features/bible/data/asset_bible_repository.dart';
import 'package:the_word/features/bible/data/bible_books_data.dart';
import 'package:the_word/features/bible/domain/bible_book.dart';
import 'package:the_word/features/bible/presentation/bible_navigation_screen.dart';
import 'package:the_word/features/bible/presentation/bible_reading_screen.dart';
import 'package:the_word/features/bible/presentation/chapter_selection_screen.dart';
import 'package:the_word/features/favorites/domain/favorite_verse.dart';
import 'package:the_word/features/favorites/presentation/favorites_screen.dart';
import 'package:the_word/features/home/presentation/home_screen.dart';
import 'package:the_word/features/navigation/presentation/main_shell.dart';
import 'package:the_word/features/quiet_time/presentation/quiet_time_screen.dart';
import 'package:the_word/features/settings/presentation/settings_screen.dart';
import 'package:the_word/features/splash/presentation/splash_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Bible Book Metadata Verification', () {
    test('contains exactly 66 books (39 OT + 27 NT)', () {
      expect(allBibleBooks.length, 66);
      final ot = allBibleBooks
          .where((b) => b.testament == Testament.oldTestament)
          .length;
      final nt = allBibleBooks
          .where((b) => b.testament == Testament.newTestament)
          .length;
      expect(ot, 39);
      expect(nt, 27);
    });

    test('verifies key chapter counts', () {
      final genesis = allBibleBooks.firstWhere((b) => b.englishName == 'Genesis');
      final psalms = allBibleBooks.firstWhere((b) => b.englishName == 'Psalms');
      final matthew = allBibleBooks.firstWhere((b) => b.englishName == 'Matthew');
      final john = allBibleBooks.firstWhere((b) => b.englishName == 'John');

      expect(genesis.chapterCount, 50);
      expect(psalms.chapterCount, 150);
      expect(matthew.chapterCount, 28);
      expect(john.chapterCount, 21);
    });

    test('AssetBibleRepository loads real English and Tamil verses', () async {
      final repo = AssetBibleRepository();
      final verses = await repo.getChapterVerses(43, 1);
      expect(verses, isNotEmpty);
      expect(verses.first.bookId, 43);
      expect(verses.first.chapter, 1);
      expect(verses.first.englishText, contains('In the beginning was the Word'));
      expect(verses.first.tamilText, isNotEmpty);
    });
  });

  group('AppState & Local Persistence Tests', () {
    test('defaults to ThemeMode.system and persists language, theme, font size, and favorites', () async {
      final state1 = AppState();
      await state1.load();
      expect(state1.themeMode, ThemeMode.system);

      await state1.setLanguage(isTamil: true);
      await state1.setThemeMode(ThemeMode.dark);
      await state1.setFontSize(22.0);
      await state1.toggleFavorite(
        const FavoriteVerse(
          bookId: 43,
          bookEnglishName: 'John',
          bookTamilName: 'யோவான்',
          chapter: 1,
          verseNumber: 1,
          englishText: 'Demo English',
          tamilText: 'மாதிரி தமிழ்',
          savedInTamil: true,
        ),
      );

      // Simulate app restart with a fresh AppState instance
      final state2 = AppState();
      await state2.load();

      expect(state2.isTamil, isTrue);
      expect(state2.themeMode, ThemeMode.dark);
      expect(state2.fontSize, 22.0);
      expect(state2.favorites.length, 1);
      expect(state2.favorites.first.id, '43:1:1');

      // Return to System Default
      await state2.setThemeMode(ThemeMode.system);
      final state3 = AppState();
      await state3.load();
      expect(state3.themeMode, ThemeMode.system);
    });
  });

  group('Phase 2 Core UI & Navigation Tests', () {
    testWidgets('SplashScreen displays branding and navigates to MainShell', (
      WidgetTester tester,
    ) async {
      final appState = AppState();
      await appState.load();

      await tester.pumpWidget(
        AppStateScope(
          appState: appState,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const SplashScreen(
              splashDuration: Duration(milliseconds: 100),
            ),
          ),
        ),
      );

      expect(find.text('The Word'), findsOneWidget);
      expect(find.text('வார்த்தை'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(find.byType(MainShell), findsOneWidget);
    });

    testWidgets('HomeScreen displays all required sections and shortcuts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      );

      expect(find.text('The Word • வார்த்தை'), findsOneWidget);
      expect(find.text('Daily Verse'), findsOneWidget);
      expect(find.text('Continue Reading'), findsOneWidget);
      expect(find.text('Old Testament'), findsOneWidget);
      expect(find.text('New Testament'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
    });

    testWidgets('BibleNavigationScreen separates testaments and searches books', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const BibleNavigationScreen(),
        ),
      );

      expect(find.text('Genesis'), findsOneWidget);
      expect(find.text('ஆதியாகமம்'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Psalms');
      await tester.pump();
      expect(find.text('சங்கீதம்'), findsOneWidget);
      expect(find.text('Genesis'), findsNothing);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump();
      await tester.tap(find.text('New Testament (27)'));
      await tester.pump();
      expect(find.text('Matthew'), findsOneWidget);
      expect(find.text('மத்தேயு'), findsOneWidget);
    });

    testWidgets('ChapterSelectionScreen displays chapters and opens reader', (
      WidgetTester tester,
    ) async {
      final john = allBibleBooks.firstWhere((b) => b.englishName == 'John');

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ChapterSelectionScreen(book: john),
        ),
      );

      expect(find.text('John • யோவான்'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('21'), findsOneWidget);

      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(find.byType(BibleReadingScreen), findsOneWidget);
    });

    testWidgets(
      'BibleReadingScreen supports language toggle, font size, and chapter navigation',
      (WidgetTester tester) async {
        final john = allBibleBooks.firstWhere((b) => b.englishName == 'John');

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: BibleReadingScreen(book: john, initialChapter: 1),
          ),
        );

        expect(find.text('Chapter 1'), findsOneWidget);
        expect(find.text('SCRIPTURE'), findsOneWidget);
        expect(find.text('SIMPLE EXPLANATION (DEMO)'), findsOneWidget);

        await tester.tap(find.text('தமிழ்'));
        await tester.pump();
        expect(find.text('அதிகாரம் 1'), findsOneWidget);
        expect(find.text('வேத வசனம்'), findsOneWidget);
        expect(find.text('எளிய விளக்கம் (மாதிரி)'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(find.text('அதிகாரம் 2'), findsOneWidget);

        await tester.tap(find.text('Previous'));
        await tester.pump();
        expect(find.text('அதிகாரம் 1'), findsOneWidget);
      },
    );
  });

  group('Phase 3 Feature Tests', () {
    testWidgets('MainShell switches between all 5 bottom navigation tabs', (
      WidgetTester tester,
    ) async {
      final appState = AppState();
      await appState.load();

      await tester.pumpWidget(
        AppStateScope(
          appState: appState,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MainShell(),
          ),
        ),
      );

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(appState.currentTabIndex, 0);

      await tester.tap(find.text('Bible'));
      await tester.pump();
      expect(appState.currentTabIndex, 1);

      await tester.tap(find.text('Quiet Time').last);
      await tester.pump();
      expect(appState.currentTabIndex, 2);

      await tester.tap(find.text('Favorites').last);
      await tester.pump();
      expect(appState.currentTabIndex, 3);

      await tester.tap(find.text('Settings'));
      await tester.pump();
      expect(appState.currentTabIndex, 4);
    });

    testWidgets('QuietTimeScreen shows calendar, ASPECT/SOAP, and journal fields', (
      WidgetTester tester,
    ) async {
      final appState = AppState();
      await appState.load();

      await tester.pumpWidget(
        AppStateScope(
          appState: appState,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const QuietTimeScreen(),
          ),
        ),
      );

      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Skipped'), findsOneWidget);
      expect(find.text('ASPECT'), findsOneWidget);
      expect(find.text('SOAP'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      await tester.ensureVisible(find.text('Next'));
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('About God — What did you understand?'), findsOneWidget);
      expect(find.text('Save Quiet Time'), findsOneWidget);
      expect(find.text('Share'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);

      await tester.ensureVisible(find.text('Save Quiet Time'));
      await tester.tap(find.text('Save Quiet Time'));
      await tester.pumpAndSettle();
      expect(find.text('Saved'), findsOneWidget);
    });

    testWidgets('FavoritesScreen shows empty state and removes saved verses', (
      WidgetTester tester,
    ) async {
      final appState = AppState();
      await appState.load();

      await tester.pumpWidget(
        AppStateScope(
          appState: appState,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const FavoritesScreen(),
          ),
        ),
      );

      expect(find.text('No Favorites Yet'), findsOneWidget);

      await appState.toggleFavorite(
        const FavoriteVerse(
          bookId: 43,
          bookEnglishName: 'John',
          bookTamilName: 'யோவான்',
          chapter: 1,
          verseNumber: 1,
          englishText: 'Demo English',
          tamilText: 'மாதிரி தமிழ்',
          savedInTamil: false,
        ),
      );
      await tester.pump();

      expect(find.text('John 1:1'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pump();
      expect(find.text('No Favorites Yet'), findsOneWidget);
    });

    testWidgets('SettingsScreen updates language and theme mode', (
      WidgetTester tester,
    ) async {
      final appState = AppState();
      await appState.load();

      await tester.pumpWidget(
        AppStateScope(
          appState: appState,
          child: ListenableBuilder(
            listenable: appState,
            builder: (context, _) => MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: appState.themeMode,
              home: const SettingsScreen(),
            ),
          ),
        ),
      );

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);

      await tester.tap(find.text('தமிழ்'));
      await tester.pump();
      expect(appState.isTamil, isTrue);
      expect(find.text('அமைப்புகள்'), findsOneWidget);

      await tester.tap(find.text('இருள்'));
      await tester.pump();
      expect(appState.themeMode, ThemeMode.dark);

      await tester.tap(find.text('கணினி'));
      await tester.pump();
      expect(appState.themeMode, ThemeMode.system);
    });
  });
}
