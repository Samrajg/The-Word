import 'dart:convert';

/// Represents a saved Bible verse in Favorites, ready for future SQLite integration.
class FavoriteVerse {
  const FavoriteVerse({
    required this.bookId,
    required this.bookEnglishName,
    required this.bookTamilName,
    required this.chapter,
    required this.verseNumber,
    required this.englishText,
    required this.tamilText,
    required this.savedInTamil,
  });

  final int bookId;
  final String bookEnglishName;
  final String bookTamilName;
  final int chapter;
  final int verseNumber;
  final String englishText;
  final String tamilText;
  final bool savedInTamil;

  String get id => '$bookId:$chapter:$verseNumber';

  String get reference => savedInTamil
      ? '$bookTamilName $chapter:$verseNumber'
      : '$bookEnglishName $chapter:$verseNumber';

  String get displayText => savedInTamil ? tamilText : englishText;

  Map<String, dynamic> toJson() => {
        'bookId': bookId,
        'bookEnglishName': bookEnglishName,
        'bookTamilName': bookTamilName,
        'chapter': chapter,
        'verseNumber': verseNumber,
        'englishText': englishText,
        'tamilText': tamilText,
        'savedInTamil': savedInTamil,
      };

  factory FavoriteVerse.fromJson(Map<String, dynamic> json) {
    return FavoriteVerse(
      bookId: json['bookId'] as int,
      bookEnglishName: json['bookEnglishName'] as String,
      bookTamilName: json['bookTamilName'] as String,
      chapter: json['chapter'] as int,
      verseNumber: json['verseNumber'] as int,
      englishText: json['englishText'] as String,
      tamilText: json['tamilText'] as String,
      savedInTamil: json['savedInTamil'] as bool,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory FavoriteVerse.fromJsonString(String source) =>
      FavoriteVerse.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
