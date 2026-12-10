import 'package:flutter/material.dart';

import '../../../core/state/app_state.dart';
import '../data/asset_bible_repository.dart';
import '../data/bible_books_data.dart';
import '../domain/bible_verse.dart';
import 'bible_reading_screen.dart';

/// Full-text search across all 31,102 English and Tamil Bible verses.
class BibleSearchScreen extends StatefulWidget {
  const BibleSearchScreen({super.key});

  @override
  State<BibleSearchScreen> createState() => _BibleSearchScreenState();
}

class _BibleSearchScreenState extends State<BibleSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<BibleVerse> _results = [];
  bool _isSearching = false;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = [];
        _lastQuery = '';
      });
      return;
    }
    setState(() {
      _isSearching = true;
      _lastQuery = trimmed;
    });
    final matches = await AssetBibleRepository.instance.searchVerses(trimmed);
    if (!mounted) return;
    setState(() {
      _results = matches;
      _isSearching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context
            .dependOnInheritedWidgetOfExactType<AppStateScope>()
            ?.notifier
            ?.isTamil ??
        false;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTamil ? 'வேத தேடல்' : 'Search Verses'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _runSearch,
                    decoration: InputDecoration(
                      hintText: isTamil
                          ? 'வார்த்தையைத் தேடுங்கள் (English / தமிழ்)...'
                          : 'Search any word in English or தமிழ்...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward_rounded),
                        onPressed: () => _runSearch(_controller.text),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _isSearching
                      ? const Center(child: CircularProgressIndicator())
                      : _results.isEmpty
                          ? Center(
                              child: Text(
                                _lastQuery.isEmpty
                                    ? (isTamil
                                        ? 'வசனங்களைத் தேட ஒரு வார்த்தையை உள்ளிடவும்'
                                        : 'Enter a word to search all 31,102 verses')
                                    : (isTamil
                                        ? '"$_lastQuery" க்கு முடிவுகள் இல்லை'
                                        : 'No verses found for "$_lastQuery"'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              itemCount: _results.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final verse = _results[index];
                                final book = allBibleBooks.firstWhere(
                                  (b) => b.id == verse.bookId,
                                  orElse: () => allBibleBooks.first,
                                );
                                final ref = isTamil
                                    ? '${book.tamilName} ${verse.chapter}:${verse.verse}'
                                    : '${book.englishName} ${verse.chapter}:${verse.verse}';
                                return Card(
                                  child: ListTile(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: Text(
                                      ref,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        isTamil
                                            ? verse.tamilText
                                            : verse.englishText,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => BibleReadingScreen(
                                            book: book,
                                            initialChapter: verse.chapter,
                                          ),
                                        ),
                                      );
                                    },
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
