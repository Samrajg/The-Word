import 'package:flutter/material.dart';

import '../../../shared/widgets/section_header.dart';
import '../../bible/data/asset_bible_repository.dart';
import '../../bible/domain/bible_book.dart';
import '../../bible/domain/bible_verse.dart';
import '../../bible/presentation/bible_navigation_screen.dart';

/// Main Home Screen for The Word (bilingual Tamil & English Bible).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _morningGreetings = [
    'Blessed Morning — His mercies are new today',
    'Grace-filled Morning — Walk in His light',
    'Peaceful Morning — Trust His unfailing love',
    'Joyful Morning — Rejoice in the Lord always',
    'Hopeful Morning — He orders your steps',
    'Strength for this Morning — His grace is enough',
    'Radiant Morning — His word is a lamp to you',
    'Calm Morning — Be still and know He is God',
    'Renewed Morning — Wait upon the Lord',
    'Faithful Morning — Great is His faithfulness',
    'Courageous Morning — Be strong and courageous',
    'Thankful Morning — Enter His gates with praise',
    'Guided Morning — He will direct your paths',
    'Anchored Morning — Hope in His promises',
    'Sheltered Morning — Rest under His wings',
    'Uplifted Morning — The Lord is your strength',
    'Serene Morning — His peace guards your heart',
    'Steadfast Morning — Stand firm in His truth',
    'Abundant Morning — His goodness follows you',
    'Victorious Morning — More than conquerors in Him',
  ];

  static const List<String> _afternoonGreetings = [
    'Blessed Afternoon — May His peace sustain you',
    'Grace-filled Afternoon — Keep your eyes on Him',
    'Steady Afternoon — He is your refuge and strength',
    'Hopeful Afternoon — His plans for you are good',
    'Peaceful Afternoon — Cast your cares upon Him',
    'Strengthened Afternoon — Run and not grow weary',
    'Joyful Afternoon — The joy of the Lord is yours',
    'Guided Afternoon — Lean not on your own understanding',
    'Encouraged Afternoon — He will never leave you',
    'Calm Afternoon — Rest in His presence',
    'Faithful Afternoon — Hold fast to His word',
    'Thankful Afternoon — Give thanks in all things',
    'Courageous Afternoon — Fear not, He is with you',
    'Anchored Afternoon — His word never fails',
    'Uplifted Afternoon — Lift your eyes to the hills',
    'Patient Afternoon — Wait patiently for the Lord',
    'Gracious Afternoon — Speak life and truth',
    'Sheltered Afternoon — Dwell in His secret place',
    'Renewed Afternoon — Set your mind on things above',
    'Light-filled Afternoon — Shine His love today',
  ];

  static const List<String> _eveningGreetings = [
    'Blessed Evening — Rest in His faithfulness',
    'Peaceful Evening — He gives His beloved sleep',
    'Thankful Evening — Count His blessings today',
    'Calm Evening — Lay down every burden',
    'Grace-filled Evening — His love endures forever',
    'Serene Evening — Meditate on His word',
    'Hopeful Evening — Tomorrow is in His hands',
    'Quiet Evening — Be still in His presence',
    'Protected Evening — He watches over you',
    'Joyful Evening — Sing praises to His name',
    'Reflective Evening — Hide His word in your heart',
    'Comforted Evening — He is close to the brokenhearted',
    'Anchored Evening — Trust in His unfailing care',
    'Gentle Evening — Walk in His quietness',
    'Renewed Evening — Find rest for your soul',
    'Faithful Evening — He who keeps you never slumbers',
    'Uplifted Evening — Praise Him from whom all blessings flow',
    'Steadfast Evening — Abide in His love',
    'Grateful Evening — His mercy carried you today',
    'Restful Evening — Peace be within your walls',
  ];

  static const List<String> _nightGreetings = [
    'Blessed Night — Sleep in His perfect peace',
    'Peaceful Night — His angels watch over you',
    'Calm Night — Trust Him through the night',
    'Restful Night — He never slumbers nor sleeps',
    'Protected Night — Abide under His shadow',
    'Quiet Night — Let His word bring you rest',
    'Hopeful Night — Joy comes in the morning',
    'Thankful Night — End the day with gratitude',
    'Comforted Night — His presence surrounds you',
    'Gentle Night — Cast all anxiety on Him',
    'Serene Night — Rest safely in His arms',
    'Faithful Night — His promises stand forever',
    'Anchored Night — Peace, be still',
    'Grace-filled Night — Forgiven and loved by Him',
    'Sheltered Night — He is your shield and fortress',
    'Silent Night — Hear His still small voice',
    'Renewed Night — Wake with fresh strength',
    'Steadfast Night — Your life is hidden in Christ',
    'Warm Night — His love never grows cold',
    'Sacred Night — Rest in the Lord',
  ];

  String _getGreeting() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    final index = dayOfYear % 20;
    final hour = now.hour;

    if (hour >= 5 && hour < 12) {
      return _morningGreetings[index];
    } else if (hour >= 12 && hour < 17) {
      return _afternoonGreetings[index];
    } else if (hour >= 17 && hour < 21) {
      return _eveningGreetings[index];
    } else {
      return _nightGreetings[index];
    }
  }

  void _openBibleNavigation(BuildContext context, Testament initialTestament) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BibleNavigationScreen(
          initialTestament: initialTestament,
        ),
      ),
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
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getGreeting(),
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
                      ),
                      const SizedBox(width: 12),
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

                  // Daily Bible Verse Card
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

                  // Explore Scripture (Old & New Testaments)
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
