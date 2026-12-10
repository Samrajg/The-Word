import 'package:flutter/material.dart';

import '../data/bible_books_data.dart';
import '../domain/bible_book.dart';
import 'bible_search_screen.dart';
import 'chapter_selection_screen.dart';

/// Displays all 66 Bible books separated into Old and New Testaments with search.
class BibleNavigationScreen extends StatefulWidget {
  const BibleNavigationScreen({
    super.key,
    this.initialTestament = Testament.oldTestament,
  });

  final Testament initialTestament;

  @override
  State<BibleNavigationScreen> createState() => _BibleNavigationScreenState();
}

class _BibleNavigationScreenState extends State<BibleNavigationScreen> {
  late Testament _selectedTestament;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedTestament = widget.initialTestament;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BibleBook> get _filteredBooks {
    final query = _searchQuery.trim().toLowerCase();
    return allBibleBooks.where((book) {
      if (book.testament != _selectedTestament) return false;
      if (query.isEmpty) return true;
      return book.englishName.toLowerCase().contains(query) ||
          book.tamilName.toLowerCase().contains(query);
    }).toList();
  }

  void _openBook(BibleBook book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChapterSelectionScreen(book: book),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final books = _filteredBooks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bible Books'),
        actions: [
          IconButton(
            tooltip: 'Search all verses',
            icon: const Icon(Icons.manage_search_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BibleSearchScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Column(
                    children: [
                      // Testament Segmented Control
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<Testament>(
                          segments: const [
                            ButtonSegment<Testament>(
                              value: Testament.oldTestament,
                              label: Text('Old Testament (39)'),
                            ),
                            ButtonSegment<Testament>(
                              value: Testament.newTestament,
                              label: Text('New Testament (27)'),
                            ),
                          ],
                          selected: {_selectedTestament},
                          onSelectionChanged: (selection) {
                            setState(() {
                              _selectedTestament = selection.first;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Search book in English or தமிழ்...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),

                // Book List
                Expanded(
                  child: books.isEmpty
                      ? Center(
                          child: Text(
                            'No books match "$_searchQuery"',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: books.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return Card(
                              child: ListTile(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: colorScheme.primaryContainer
                                      .withValues(alpha: 0.6),
                                  child: Text(
                                    '${book.id}',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                      color: colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  book.englishName,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  book.tamilName,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.secondary,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${book.chapterCount} ch',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                                onTap: () => _openBook(book),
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
