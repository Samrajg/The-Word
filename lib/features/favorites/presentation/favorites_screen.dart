import 'package:flutter/material.dart';

import '../../../core/state/app_state.dart';
import '../../bible/data/bible_books_data.dart';
import '../../bible/presentation/bible_reading_screen.dart';
import '../domain/favorite_verse.dart';

/// Displays saved favorite verses with options to open in the reader or remove.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _openInReader(BuildContext context, FavoriteVerse fav) {
    final book = allBibleBooks.firstWhere(
      (b) => b.id == fav.bookId,
      orElse: () => allBibleBooks.first,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BibleReadingScreen(
          book: book,
          initialChapter: fav.chapter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isTamil = appState.isTamil;
    final favorites = appState.favorites;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTamil ? 'பிடித்தவை' : 'Favorites'),
      ),
      body: SafeArea(
        child: favorites.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.favorite_border_rounded,
                        size: 56,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isTamil ? 'பிடித்த வசனங்கள் இல்லை' : 'No Favorites Yet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isTamil
                            ? 'வேத வாசிப்பு அல்லது தினசரி தியானத்திலிருந்து வசனங்களைச் சேமிக்கவும்.'
                            : 'Tap the heart icon on any verse in the Bible Reader or Daily Inspiration to save it here.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: favorites.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final fav = favorites[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _openInReader(context, fav),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      fav.reference,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Chip(
                                          label: Text(
                                            fav.savedInTamil
                                                ? 'தமிழ்'
                                                : 'English',
                                            style: theme.textTheme.labelSmall,
                                          ),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        IconButton(
                                          tooltip: 'Remove favorite',
                                          onPressed: () =>
                                              appState.removeFavorite(fav.id),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            color: colorScheme.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  fav.displayText,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}
