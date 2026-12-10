import 'package:flutter/material.dart';

import '../domain/bible_book.dart';
import 'bible_reading_screen.dart';

/// Displays all chapters of a selected Bible book in a clean grid layout.
class ChapterSelectionScreen extends StatelessWidget {
  const ChapterSelectionScreen({
    super.key,
    required this.book,
  });

  final BibleBook book;

  String get _testamentLabel => book.testament == Testament.oldTestament
      ? 'Old Testament • பழைய ஏற்பாடு'
      : 'New Testament • புதிய ஏற்பாடு';

  void _openChapter(BuildContext context, int chapter) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BibleReadingScreen(
          book: book,
          initialChapter: chapter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(book.englishName),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Book Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${book.englishName} • ${book.tamilName}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_testamentLabel • ${book.chapterCount} Chapters',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                // Responsive Chapter Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 76,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1,
                    ),
                    itemCount: book.chapterCount,
                    itemBuilder: (context, index) {
                      final chapterNumber = index + 1;
                      return Material(
                        color: colorScheme.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: colorScheme.outlineVariant
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _openChapter(context, chapterNumber),
                          child: Center(
                            child: Text(
                              '$chapterNumber',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
