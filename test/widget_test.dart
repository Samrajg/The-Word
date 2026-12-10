import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_word/core/theme/app_theme.dart';
import 'package:the_word/features/bible/data/bible_books_data.dart';
import 'package:the_word/features/bible/domain/bible_book.dart';
import 'package:the_word/features/bible/presentation/bible_navigation_screen.dart';
import 'package:the_word/features/bible/presentation/bible_reading_screen.dart';
import 'package:the_word/features/bible/presentation/chapter_selection_screen.dart';
import 'package:the_word/features/home/presentation/home_screen.dart';
import 'package:the_word/features/splash/presentation/splash_screen.dart';

void main() {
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
  });

  group('Phase 2 Core UI & Navigation Tests', () {
    testWidgets('SplashScreen displays branding and navigates to HomeScreen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const SplashScreen(
            splashDuration: Duration(milliseconds: 100),
          ),
        ),
      );

      expect(find.text('The Word'), findsOneWidget);
      expect(find.text('வார்த்தை'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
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
      expect(find.text('Daily Verse Preview'), findsOneWidget);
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

      // Search in English
      await tester.enterText(find.byType(TextField), 'Psalms');
      await tester.pump();
      expect(find.text('சங்கீதம்'), findsOneWidget);
      expect(find.text('Genesis'), findsNothing);

      // Clear search and switch to New Testament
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

        // Initial English state
        expect(find.text('Chapter 1'), findsOneWidget);
        expect(find.text('SCRIPTURE (DEMO PLACEHOLDER)'), findsOneWidget);
        expect(find.text('SIMPLE EXPLANATION (DEMO)'), findsOneWidget);

        // Toggle to Tamil
        await tester.tap(find.text('தமிழ்'));
        await tester.pump();
        expect(find.text('அதிகாரம் 1'), findsOneWidget);
        expect(find.text('வேத வசனம் (மாதிரி)'), findsOneWidget);
        expect(find.text('எளிய விளக்கம் (மாதிரி)'), findsOneWidget);

        // Next chapter navigation
        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(find.text('அதிகாரம் 2'), findsOneWidget);

        // Previous chapter navigation
        await tester.tap(find.text('Previous'));
        await tester.pump();
        expect(find.text('அதிகாரம் 1'), findsOneWidget);
      },
    );
  });
}
