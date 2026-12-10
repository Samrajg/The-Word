import '../domain/bible_book.dart';

/// Demonstration verse model for Phase 2 UI only.
/// Clearly labelled as placeholder content until licensed datasets are integrated.
class DemoVerse {
  const DemoVerse({
    required this.number,
    required this.englishText,
    required this.tamilText,
  });

  final int number;
  final String englishText;
  final String tamilText;
}

/// Provides clearly labelled demonstration Scripture and explanation placeholders.
class DemoScriptureData {
  DemoScriptureData._();

  static List<DemoVerse> getDemoVerses(BibleBook book, int chapter) {
    return [
      DemoVerse(
        number: 1,
        englishText:
            '[Demo Scripture Placeholder] ${book.englishName} $chapter:1 — '
            'This is a demonstration placeholder representing the opening verse of '
            '${book.englishName} chapter $chapter. Licensed Bible text will be integrated in Phase 3.',
        tamilText:
            '[மாதிரி வேத வசனம்] ${book.tamilName} $chapter:1 — '
            'இது ${book.tamilName} அதிகாரம் $chapter-ன் முதல் வசனத்திற்கான மாதிரிப் பகுதியாகும். '
            'அங்கீகரிக்கப்பட்ட வேதாகம உரை அடுத்த கட்டத்தில் இணைக்கப்படும்.',
      ),
      DemoVerse(
        number: 2,
        englishText:
            '[Demo Scripture Placeholder] ${book.englishName} $chapter:2 — '
            'Designed for peaceful, distraction-free reading with clear verse numbering '
            'and comfortable line spacing.',
        tamilText:
            '[மாதிரி வேத வசனம்] ${book.tamilName} $chapter:2 — '
            'தெளிவான வசன எண்கள் மற்றும் இனிமையான வாசிப்பு அனுபவத்திற்கான மாதிரி உரை.',
      ),
      DemoVerse(
        number: 3,
        englishText:
            '[Demo Scripture Placeholder] ${book.englishName} $chapter:3 — '
            'Use the language toggle above to switch between English and Tamil demonstration views, '
            'or adjust the font size for comfortable reading.',
        tamilText:
            '[மாதிரி வேத வசனம்] ${book.tamilName} $chapter:3 — '
            'மேலே உள்ள மொழி மாற்றியைப் பயன்படுத்தி தமிழ் மற்றும் ஆங்கில மாதிரி காட்சிகளை மாற்றலாம்.',
      ),
    ];
  }

  static String getDemoExplanation({
    required BibleBook book,
    required int chapter,
    required bool isTamil,
  }) {
    if (isTamil) {
      return '[மாதிரி விளக்கம்] ${book.tamilName} அதிகாரம் $chapter-க்கான எளிய விளக்கம் '
          'இங்கு தனிப் பிரிவாகக் காட்டப்படும். மூல வேத வசனங்களுடன் விளக்கம் எப்போதும் கலக்கப்படாது.';
    }
    return '[Demo Explanation] A simple, separate explanation for ${book.englishName} '
        'Chapter $chapter will appear here. Explanations are always kept strictly separate '
        'from the original Scripture text.';
  }
}
