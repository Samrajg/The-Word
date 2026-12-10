import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/state/app_state.dart';
import '../../bible/data/bible_books_data.dart';
import '../../bible/data/demo_scripture_data.dart';
import '../../bible/domain/bible_book.dart';
import '../../favorites/domain/favorite_verse.dart';

/// Daily Inspiration Screen featuring a daily/random demonstration verse,
/// Tamil/English display, copy, share, and favorite actions.
class DailyInspirationScreen extends StatefulWidget {
  const DailyInspirationScreen({super.key});

  @override
  State<DailyInspirationScreen> createState() => _DailyInspirationScreenState();
}

class _DailyInspirationScreenState extends State<DailyInspirationScreen> {
  final Random _random = Random();
  late BibleBook _currentBook;
  late int _currentChapter;
  late DemoVerse _currentVerse;
  bool _isDailyMode = true;

  @override
  void initState() {
    super.initState();
    _loadDailyVerse();
  }

  void _loadDailyVerse() {
    // Deterministic daily selection from valid books
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    final book = allBibleBooks[dayOfYear % allBibleBooks.length];
    final chapter = (dayOfYear % book.chapterCount) + 1;
    final verses = DemoScriptureData.getDemoVerses(book, chapter);
    setState(() {
      _currentBook = book;
      _currentChapter = chapter;
      _currentVerse = verses.first;
      _isDailyMode = true;
    });
  }

  void _loadRandomVerse() {
    final book = allBibleBooks[_random.nextInt(allBibleBooks.length)];
    final chapter = _random.nextInt(book.chapterCount) + 1;
    final verses = DemoScriptureData.getDemoVerses(book, chapter);
    final verse = verses[_random.nextInt(verses.length)];
    setState(() {
      _currentBook = book;
      _currentChapter = chapter;
      _currentVerse = verse;
      _isDailyMode = false;
    });
  }

  FavoriteVerse _toFavoriteVerse(bool isTamil) {
    return FavoriteVerse(
      bookId: _currentBook.id,
      bookEnglishName: _currentBook.englishName,
      bookTamilName: _currentBook.tamilName,
      chapter: _currentChapter,
      verseNumber: _currentVerse.number,
      englishText: _currentVerse.englishText,
      tamilText: _currentVerse.tamilText,
      savedInTamil: isTamil,
    );
  }

  Future<void> _copyVerse(bool isTamil) async {
    final ref = isTamil
        ? '${_currentBook.tamilName} $_currentChapter:${_currentVerse.number}'
        : '${_currentBook.englishName} $_currentChapter:${_currentVerse.number}';
    final text = isTamil ? _currentVerse.tamilText : _currentVerse.englishText;
    await Clipboard.setData(ClipboardData(text: '$text\n— $ref'));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isTamil ? 'வசனம் நகலெடுக்கப்பட்டது' : 'Verse copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareVerse(bool isTamil) async {
    final ref = isTamil
        ? '${_currentBook.tamilName} $_currentChapter:${_currentVerse.number}'
        : '${_currentBook.englishName} $_currentChapter:${_currentVerse.number}';
    final text = isTamil ? _currentVerse.tamilText : _currentVerse.englishText;
    await Share.share('$text\n— $ref (The Word • வார்த்தை)');
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isTamil = appState.isTamil;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final verseId = '${_currentBook.id}:$_currentChapter:${_currentVerse.number}';
    final isFav = appState.isFavorite(verseId);
    final reference = isTamil
        ? '${_currentBook.tamilName} $_currentChapter:${_currentVerse.number}'
        : '${_currentBook.englishName} $_currentChapter:${_currentVerse.number}';
    final verseText = isTamil ? _currentVerse.tamilText : _currentVerse.englishText;
    final explanation = DemoScriptureData.getDemoExplanation(
      book: _currentBook,
      chapter: _currentChapter,
      isTamil: isTamil,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(isTamil ? 'தினசரி தியானம்' : 'Daily Inspiration'),
        actions: [
          IconButton(
            tooltip: isTamil ? 'தினசரி வசனம்' : 'Daily Verse',
            onPressed: _loadDailyVerse,
            icon: const Icon(Icons.today_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Inspirational Verse Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _isDailyMode
                                      ? (isTamil ? 'தினசரி மாதிரி' : 'DAILY DEMO')
                                      : (isTamil ? 'சீரற்ற மாதிரி' : 'RANDOM DEMO'),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: isFav
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                onPressed: () =>
                                    appState.toggleFavorite(_toFavoriteVerse(isTamil)),
                                icon: Icon(
                                  isFav
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: isFav
                                      ? colorScheme.error
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            verseText,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontSize: appState.fontSize,
                              height: isTamil ? 1.75 : 1.65,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            reference,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _copyVerse(isTamil),
                                  icon: const Icon(Icons.copy_rounded, size: 18),
                                  label: Text(isTamil ? 'நகலெடு' : 'Copy'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _shareVerse(isTamil),
                                  icon: const Icon(Icons.share_rounded, size: 18),
                                  label: Text(isTamil ? 'பகிர்' : 'Share'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Random Verse Button
                  FilledButton.icon(
                    onPressed: _loadRandomVerse,
                    icon: const Icon(Icons.shuffle_rounded),
                    label: Text(
                      isTamil ? 'மற்றொரு மாதிரி வசனம்' : 'Random Demo Verse',
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Separate Explanation Section
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil
                              ? 'எளிய விளக்கம் (மாதிரி)'
                              : 'SIMPLE EXPLANATION (DEMO)',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: colorScheme.secondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          explanation,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: isTamil ? 1.7 : 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
