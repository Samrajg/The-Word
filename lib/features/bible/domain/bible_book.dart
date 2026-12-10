/// Represents the two main divisions of the Bible.
enum Testament {
  oldTestament,
  newTestament,
}

/// Metadata for a single Bible book.
class BibleBook {
  const BibleBook({
    required this.id,
    required this.englishName,
    required this.tamilName,
    required this.testament,
    required this.chapterCount,
  });

  final int id;
  final String englishName;
  final String tamilName;
  final Testament testament;
  final int chapterCount;
}
