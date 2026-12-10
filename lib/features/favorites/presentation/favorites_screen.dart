import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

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

  Future<void> _shareVerseCard(BuildContext context, FavoriteVerse fav) async {
    final cardKey = GlobalKey();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colorScheme = theme.colorScheme;
        return AlertDialog(
          contentPadding: const EdgeInsets.all(16),
          content: RepaintBoundary(
            key: cardKey,
            child: Container(
              width: 300,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary,
                    colorScheme.primary.withValues(alpha: 0.85),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'The Word • வார்த்தை',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.tertiary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '“${fav.displayText}”',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    fav.reference,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.tertiary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () async {
                try {
                  final boundary = cardKey.currentContext?.findRenderObject()
                      as RenderRepaintBoundary?;
                  if (boundary != null) {
                    final image = await boundary.toImage(pixelRatio: 2.5);
                    final byteData =
                        await image.toByteData(format: ui.ImageByteFormat.png);
                    if (byteData != null) {
                      await Share.shareXFiles(
                        [
                          XFile.fromData(
                            byteData.buffer.asUint8List(),
                            mimeType: 'image/png',
                            name: 'verse_card.png',
                          ),
                        ],
                        text: '${fav.reference} — The Word (வார்த்தை)',
                      );
                    }
                  }
                } catch (_) {}
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              icon: const Icon(Icons.share_rounded, size: 18),
              label: const Text('Share Image'),
            ),
          ],
        );
      },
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
                                          tooltip: 'Share as image card',
                                          onPressed: () =>
                                              _shareVerseCard(context, fav),
                                          icon: Icon(
                                            Icons.image_outlined,
                                            color: colorScheme.primary,
                                          ),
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
