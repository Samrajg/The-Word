import 'package:flutter/material.dart';

import '../../../core/state/app_state.dart';
import '../../favorites/domain/favorite_verse.dart';
import '../data/asset_bible_repository.dart';
import '../data/demo_scripture_data.dart';
import '../domain/bible_book.dart';
import '../domain/bible_verse.dart';

/// Distraction-free Bible reading interface with separate Scripture and
/// Explanation sections, Tamil/English toggle, font size controls, and
/// chapter boundary navigation.
class BibleReadingScreen extends StatefulWidget {
  const BibleReadingScreen({
    super.key,
    required this.book,
    required this.initialChapter,
  });

  final BibleBook book;
  final int initialChapter;

  @override
  State<BibleReadingScreen> createState() => _BibleReadingScreenState();
}

class _BibleReadingScreenState extends State<BibleReadingScreen> {
  late int _currentChapter;
  bool _isTamil = false;
  double _fontSize = 18.0;
  bool _initializedFromState = false;

  static const double _minFontSize = 14.0;
  static const double _maxFontSize = 26.0;

  @override
  void initState() {
    super.initState();
    _currentChapter = widget.initialChapter.clamp(1, widget.book.chapterCount);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedFromState) {
      final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
      if (scope != null) {
        _isTamil = scope.notifier!.isTamil;
        _fontSize = scope.notifier!.fontSize;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            scope.notifier!.setLastRead(widget.book.id, _currentChapter);
          }
        });
      }
      _initializedFromState = true;
    }
  }

  bool get _hasPreviousChapter => _currentChapter > 1;
  bool get _hasNextChapter => _currentChapter < widget.book.chapterCount;

  void _goToPreviousChapter() {
    if (_hasPreviousChapter) {
      setState(() {
        _currentChapter--;
      });
      context
          .dependOnInheritedWidgetOfExactType<AppStateScope>()
          ?.notifier
          ?.setLastRead(widget.book.id, _currentChapter);
    }
  }

  void _goToNextChapter() {
    if (_hasNextChapter) {
      setState(() {
        _currentChapter++;
      });
      context
          .dependOnInheritedWidgetOfExactType<AppStateScope>()
          ?.notifier
          ?.setLastRead(widget.book.id, _currentChapter);
    }
  }

  void _decreaseFontSize() {
    if (_fontSize > _minFontSize) {
      setState(() {
        _fontSize -= 2.0;
      });
    }
  }

  void _increaseFontSize() {
    if (_fontSize < _maxFontSize) {
      setState(() {
        _fontSize += 2.0;
      });
    }
  }

  void _showHighlightSheet(
    BuildContext context,
    AppState appState,
    String verseId,
    int verseNumber,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isTamil
                      ? 'வசனம் $verseNumber — நிறமிடு'
                      : 'Highlight Verse $verseNumber',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _HighlightChip(
                      label: 'Gold',
                      color: const Color(0xFFC7A45A),
                      onTap: () {
                        appState.setHighlight(verseId, 'gold');
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    _HighlightChip(
                      label: 'Blue',
                      color: const Color(0xFF233E63),
                      onTap: () {
                        appState.setHighlight(verseId, 'blue');
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    _HighlightChip(
                      label: 'Sage',
                      color: const Color(0xFF4A6B5D),
                      onTap: () {
                        appState.setHighlight(verseId, 'sage');
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    TextButton(
                      onPressed: () {
                        appState.setHighlight(verseId, null);
                        Navigator.of(sheetContext).pop();
                      },
                      child: const Text('Clear'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color? _resolveHighlightColor(String? key) {
    return switch (key) {
      'gold' => const Color(0xFFC7A45A).withValues(alpha: 0.22),
      'blue' => const Color(0xFF233E63).withValues(alpha: 0.16),
      'sage' => const Color(0xFF4A6B5D).withValues(alpha: 0.20),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final explanation = DemoScriptureData.getDemoExplanation(
      book: widget.book,
      chapter: _currentChapter,
      isTamil: _isTamil,
    );

    final bookTitle =
        _isTamil ? widget.book.tamilName : widget.book.englishName;
    final chapterLabel =
        _isTamil ? 'அதிகாரம் $_currentChapter' : 'Chapter $_currentChapter';

    return Scaffold(
      appBar: AppBar(
        title: Text('$bookTitle $_currentChapter'),
        actions: [
          // Font Size Controls
          IconButton(
            tooltip: 'Decrease font size',
            onPressed: _fontSize > _minFontSize ? _decreaseFontSize : null,
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: 'Increase font size',
            onPressed: _fontSize < _maxFontSize ? _increaseFontSize : null,
            icon: const Icon(Icons.text_increase_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Language Toggle Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        chapterLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment<bool>(
                            value: false,
                            label: Text('English'),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            label: Text('தமிழ்'),
                          ),
                        ],
                        selected: {_isTamil},
                        onSelectionChanged: (selection) {
                          setState(() {
                            _isTamil = selection.first;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Scrollable Reading Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Original Scripture Section
                        Text(
                          _isTamil ? 'வேத வசனம்' : 'SCRIPTURE',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FutureBuilder<List<BibleVerse>>(
                          future: AssetBibleRepository.instance
                              .getChapterVerses(widget.book.id, _currentChapter),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                    ConnectionState.waiting &&
                                !snapshot.hasData) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 32),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            final verses = snapshot.data ?? [];
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: verses.map((verse) {
                                final scope =
                                    context.dependOnInheritedWidgetOfExactType<
                                        AppStateScope>();
                                final appState = scope?.notifier;
                                final verseId =
                                    '${widget.book.id}:$_currentChapter:${verse.verse}';
                                final isFav =
                                    appState?.isFavorite(verseId) ?? false;
                                final highlightBg = _resolveHighlightColor(
                                  appState?.highlightFor(verseId),
                                );

                                return InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: appState == null
                                      ? null
                                      : () => _showHighlightSheet(
                                            context,
                                            appState,
                                            verseId,
                                            verse.verse,
                                          ),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: highlightBg != null
                                        ? const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 8,
                                          )
                                        : const EdgeInsets.only(bottom: 4),
                                    decoration: BoxDecoration(
                                      color: highlightBg,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: RichText(
                                          text: TextSpan(
                                            style: theme.textTheme.bodyLarge
                                                ?.copyWith(
                                              fontSize: _fontSize,
                                              height: _isTamil ? 1.75 : 1.65,
                                              color: colorScheme.onSurface,
                                            ),
                                            children: [
                                              TextSpan(
                                                text: '${verse.verse}  ',
                                                style: TextStyle(
                                                  fontSize: _fontSize * 0.78,
                                                  fontWeight: FontWeight.w700,
                                                  color: colorScheme.primary,
                                                ),
                                              ),
                                              TextSpan(
                                                text: _isTamil
                                                    ? verse.tamilText
                                                    : verse.englishText,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (appState != null)
                                        IconButton(
                                          tooltip: isFav
                                              ? 'Remove from favorites'
                                              : 'Add to favorites',
                                          visualDensity: VisualDensity.compact,
                                          onPressed: () {
                                            appState.toggleFavorite(
                                              FavoriteVerse(
                                                bookId: widget.book.id,
                                                bookEnglishName:
                                                    widget.book.englishName,
                                                bookTamilName:
                                                    widget.book.tamilName,
                                                chapter: _currentChapter,
                                                verseNumber: verse.verse,
                                                englishText: verse.englishText,
                                                tamilText: verse.tamilText,
                                                savedInTamil: _isTamil,
                                              ),
                                            );
                                          },
                                          icon: Icon(
                                            isFav
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            size: 20,
                                            color: isFav
                                                ? colorScheme.error
                                                : colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),

                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),

                        // Separately Labelled Explanation Area
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer
                                .withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colorScheme.outlineVariant
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isTamil
                                    ? 'எளிய விளக்கம் (மாதிரி)'
                                    : 'SIMPLE EXPLANATION (DEMO)',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: colorScheme.secondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                explanation,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: _fontSize * 0.9,
                                  height: _isTamil ? 1.7 : 1.6,
                                  color: colorScheme.onSurface,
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

            // Bottom Chapter Boundary Navigation
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        onPressed:
                            _hasPreviousChapter ? _goToPreviousChapter : null,
                        icon: const Icon(Icons.arrow_back_rounded, size: 18),
                        label: const Text('Previous'),
                      ),
                      Text(
                        '$_currentChapter / ${widget.book.chapterCount}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _hasNextChapter ? _goToNextChapter : null,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Next'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightChip extends StatelessWidget {
  const _HighlightChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 18, backgroundColor: color),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
