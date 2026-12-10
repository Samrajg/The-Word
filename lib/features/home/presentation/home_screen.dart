import 'package:flutter/material.dart';

import '../../../core/state/app_state.dart';
import '../../../shared/widgets/section_header.dart';
import '../../bible/data/asset_bible_repository.dart';
import '../../bible/data/bible_books_data.dart';
import '../../bible/domain/bible_book.dart';
import '../../bible/domain/bible_verse.dart';
import '../../bible/presentation/bible_navigation_screen.dart';
import '../../bible/presentation/bible_reading_screen.dart';

/// Main Home Screen for The Word (bilingual Tamil & English Bible).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openBibleNavigation(BuildContext context, Testament initialTestament) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BibleNavigationScreen(
          initialTestament: initialTestament,
        ),
      ),
    );
  }

  void _openContinueReading(BuildContext context, BibleBook book, int chapter) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BibleReadingScreen(
          book: book,
          initialChapter: chapter,
        ),
      ),
    );
  }

  void _openFavorites(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    if (scope != null) {
      scope.notifier!.setTabIndex(3);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Favorites'),
          content: const Text(
            'Open the Favorites tab from the bottom navigation bar.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome & Identity Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Peace be with you',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'The Word • வார்த்தை',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      ClipOval(
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Daily Bible Verse Preview Card
                  const SectionHeader(
                    title: 'Daily Verse',
                    subtitle: 'Scripture for today',
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<BibleVerse?>(
                    future: AssetBibleRepository.instance.getVerse(43, 3, 16),
                    builder: (context, snapshot) {
                      final verse = snapshot.data;
                      final text = verse?.englishText ??
                          'For God so loved the world, that he gave his only begotten Son, that whosoever believeth in him should not perish, but have everlasting life.';
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.tertiary
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: colorScheme.tertiary
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Text(
                                  'DAILY VERSE',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.tertiary,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                '“$text”',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.6,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'John 3:16 • யோவான் 3:16',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Continue Reading Section
                  const SectionHeader(
                    title: 'Continue Reading',
                    subtitle: 'Resume where you left off',
                  ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (context) {
                      final scope = context
                          .dependOnInheritedWidgetOfExactType<AppStateScope>();
                      final appState = scope?.notifier;
                      final bookId = appState?.lastReadBookId ?? 43;
                      final chapter = appState?.lastReadChapter ?? 1;
                      final lastBook = allBibleBooks.firstWhere(
                        (b) => b.id == bookId,
                        orElse: () => allBibleBooks.first,
                      );

                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () =>
                              _openContinueReading(context, lastBook, chapter),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primaryContainer
                                        .withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.auto_stories_rounded,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${lastBook.englishName} • ${lastBook.tamilName}',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Chapter $chapter',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 16,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Bible Navigation Shortcuts
                  const SectionHeader(
                    title: 'Explore Scripture',
                    subtitle: 'Browse Old and New Testaments',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.library_books_outlined,
                          title: 'Old Testament',
                          subtitle: 'பழைய ஏற்பாடு • 39 Books',
                          onTap: () => _openBibleNavigation(
                            context,
                            Testament.oldTestament,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ShortcutCard(
                          icon: Icons.menu_book_outlined,
                          title: 'New Testament',
                          subtitle: 'புதிய ஏற்பாடு • 27 Books',
                          onTap: () => _openBibleNavigation(
                            context,
                            Testament.newTestament,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _ShortcutCard(
                    icon: Icons.favorite_border_rounded,
                    title: 'Favorites',
                    subtitle: 'View your saved verses',
                    onTap: () => _openFavorites(context),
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

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: colorScheme.primary, size: 26),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
