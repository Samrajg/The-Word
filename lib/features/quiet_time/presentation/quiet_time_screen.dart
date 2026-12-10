import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/state/app_state.dart';

enum MeditationMethod { aspect, soap }

/// Quiet Time Screen with color-coded Calendar (Green = completed, Red = skipped),
/// 2-option Meditation Method (ASPECT / SOAP), per-letter text boxes,
/// private on-device storage, and image sharing for both Calendar and Journal.
class QuietTimeScreen extends StatefulWidget {
  const QuietTimeScreen({super.key});

  @override
  State<QuietTimeScreen> createState() => _QuietTimeScreenState();
}

class _QuietTimeScreenState extends State<QuietTimeScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  MeditationMethod _selectedMethod = MeditationMethod.aspect;
  bool _showJournalStep = false;
  bool _isSaved = false;

  final Set<String> _completedDates = {};
  final Map<String, TextEditingController> _controllers = {};
  final GlobalKey _calendarRepaintKey = GlobalKey();
  final GlobalKey _journalRepaintKey = GlobalKey();

  static const List<MapEntry<String, String>> _aspectFields = [
    MapEntry('A', 'About God — What did you understand?'),
    MapEntry('S', 'S'),
    MapEntry('P', 'P'),
    MapEntry('E', 'E'),
    MapEntry('C', 'C'),
    MapEntry('T', 'T'),
  ];

  static const List<MapEntry<String, String>> _soapFields = [
    MapEntry('S', 'Scripture'),
    MapEntry('O', 'Observation'),
    MapEntry('A', 'Application'),
    MapEntry('P', 'Prayer'),
  ];

  List<MapEntry<String, String>> get _activeFields =>
      _selectedMethod == MeditationMethod.aspect ? _aspectFields : _soapFields;

  String _dateKey(DateTime date) =>
      'quiet_time_${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _formattedDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int _calculateStreak() {
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!_completedDates.contains(_dateKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (_completedDates.contains(_dateKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  void initState() {
    super.initState();
    for (final key in {'A', 'S', 'P', 'E', 'C', 'T', 'O'}) {
      _controllers[key] = TextEditingController();
    }
    _loadAllCompletedDates();
    _loadEntryForDate(_selectedDate);
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadAllCompletedDates() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('quiet_time_'));
    if (!mounted) return;
    setState(() {
      _completedDates
        ..clear()
        ..addAll(keys);
    });
  }

  Future<void> _loadEntryForDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dateKey(date));
    for (final c in _controllers.values) {
      c.clear();
    }
    if (raw != null) {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _selectedMethod = (data['method'] as String?) == 'soap'
          ? MeditationMethod.soap
          : MeditationMethod.aspect;
      final entries = data['entries'] as Map<String, dynamic>? ?? {};
      for (final e in entries.entries) {
        _controllers[e.key]?.text = e.value as String? ?? '';
      }
      _isSaved = true;
    } else {
      _isSaved = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveEntry() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <String, String>{};
    for (final field in _activeFields) {
      entries[field.key] = _controllers[field.key]?.text ?? '';
    }
    final key = _dateKey(_selectedDate);
    final payload = jsonEncode({
      'method': _selectedMethod == MeditationMethod.aspect ? 'aspect' : 'soap',
      'entries': entries,
    });
    await prefs.setString(key, payload);
    if (!mounted) return;
    setState(() {
      _isSaved = true;
      _completedDates.add(key);
    });
    final isTamil = AppStateScope.of(context).isTamil;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTamil ? 'நன்றி! சேமிக்கப்பட்டது.' : 'Thank you! Quiet Time saved.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _shareWidgetImage(GlobalKey key, String filename, String text) async {
    try {
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      await Share.shareXFiles(
        [XFile.fromData(bytes, mimeType: 'image/png', name: filename)],
        text: text,
      );
    } catch (_) {
      // Ignore share errors on unsupported test platforms
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = AppStateScope.of(context).isTamil;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTamil ? 'அமைதி நேரம்' : 'Quiet Time'),
        leading: _showJournalStep
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _showJournalStep = false),
              )
            : null,
        actions: [
          if (!_showJournalStep)
            IconButton(
              tooltip: isTamil ? 'நாட்காட்டியைப் பகிர்' : 'Share Calendar',
              icon: const Icon(Icons.share_rounded),
              onPressed: () => _shareWidgetImage(
                _calendarRepaintKey,
                'quiet_time_calendar.png',
                'My Quiet Time Progress — The Word (வார்த்தை)',
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: _showJournalStep
                  ? _buildJournalStep(theme, colorScheme, isTamil)
                  : _buildCalendarStep(theme, colorScheme, isTamil),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarStep(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isTamil,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final firstDayOfMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final daysInMonth =
        DateUtils.getDaysInMonth(_displayedMonth.year, _displayedMonth.month);
    final leadingEmpty = firstDayOfMonth.weekday % 7; // Sunday = 0

    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const weekDays = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    final streak = _calculateStreak();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: colorScheme.tertiary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  isTamil
                      ? 'தொடர் நாட்கள்: $streak'
                      : 'Current Streak: $streak ${streak == 1 ? 'Day' : 'Days'}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          key: _calendarRepaintKey,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: 'Previous month',
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                        onPressed: () {
                          setState(() {
                            _displayedMonth = DateTime(
                              _displayedMonth.year,
                              _displayedMonth.month - 1,
                            );
                          });
                        },
                      ),
                      Text(
                        '${monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next month',
                        icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
                        onPressed: () {
                          setState(() {
                            _displayedMonth = DateTime(
                              _displayedMonth.year,
                              _displayedMonth.month + 1,
                            );
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: weekDays
                        .map(
                          (d) => Expanded(
                            child: Center(
                              child: Text(
                                d,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: leadingEmpty + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < leadingEmpty) return const SizedBox.shrink();
                      final day = index - leadingEmpty + 1;
                      final date = DateTime(
                        _displayedMonth.year,
                        _displayedMonth.month,
                        day,
                      );
                      final key = _dateKey(date);
                      final isCompleted = _completedDates.contains(key);
                      final isPastSkipped =
                          date.isBefore(today) && !isCompleted;
                      final isSelected = date.year == _selectedDate.year &&
                          date.month == _selectedDate.month &&
                          date.day == _selectedDate.day;

                      Color? bgColor;
                      Color textColor = colorScheme.onSurface;
                      if (isCompleted) {
                        bgColor = Colors.green.withValues(alpha: 0.22);
                        textColor = Colors.green.shade800;
                      } else if (isPastSkipped) {
                        bgColor = Colors.red.withValues(alpha: 0.16);
                        textColor = Colors.red.shade700;
                      }

                      return InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          setState(() {
                            _selectedDate = date;
                          });
                          _loadEntryForDate(date);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected
                                ? Border.all(
                                    color: colorScheme.primary,
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: isSelected || isCompleted
                                    ? FontWeight.w700
                                    : FontWeight.normal,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendDot(
                        color: Colors.green.withValues(alpha: 0.5),
                        label: isTamil ? 'முடிந்தது' : 'Completed',
                      ),
                      const SizedBox(width: 16),
                      _LegendDot(
                        color: Colors.red.withValues(alpha: 0.45),
                        label: isTamil ? 'தவறியது' : 'Skipped',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _shareWidgetImage(
            _calendarRepaintKey,
            'quiet_time_calendar.png',
            'My Quiet Time Progress — The Word (வார்த்தை)',
          ),
          icon: const Icon(Icons.share_rounded, size: 18),
          label: Text(isTamil ? 'நாட்காட்டியைப் பகிர்' : 'Share Calendar'),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil
                      ? 'தியான முறையைத் தேர்ந்தெடுக்கவும் (${_formattedDate(_selectedDate)})'
                      : 'Select Meditation Method (${_formattedDate(_selectedDate)})',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<MeditationMethod>(
                    segments: const [
                      ButtonSegment<MeditationMethod>(
                        value: MeditationMethod.aspect,
                        label: Text('ASPECT'),
                      ),
                      ButtonSegment<MeditationMethod>(
                        value: MeditationMethod.soap,
                        label: Text('SOAP'),
                      ),
                    ],
                    selected: {_selectedMethod},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _selectedMethod = selection.first;
                        _isSaved = false;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => setState(() => _showJournalStep = true),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(isTamil ? 'அடுத்து' : 'Next'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJournalStep(
    ThemeData theme,
    ColorScheme colorScheme,
    bool isTamil,
  ) {
    final methodTitle =
        _selectedMethod == MeditationMethod.aspect ? 'ASPECT' : 'SOAP';

    final streak = _calculateStreak();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: colorScheme.tertiary,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Text(
                  isTamil
                      ? 'தொடர் நாட்கள்: $streak'
                      : 'Current Streak: $streak ${streak == 1 ? 'Day' : 'Days'}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        RepaintBoundary(
          key: _journalRepaintKey,
          child: Container(
            color: theme.scaffoldBackgroundColor,
            padding: const EdgeInsets.all(4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$methodTitle • ${_formattedDate(_selectedDate)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                ..._activeFields.map(
                  (field) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              field.value,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _controllers[field.key],
                              maxLines: 3,
                              onChanged: (_) {
                                if (_isSaved) setState(() => _isSaved = false);
                              },
                              decoration: InputDecoration(
                                hintText: isTamil
                                    ? '${field.key} — உங்கள் குறிப்பை எழுதவும்...'
                                    : 'Write your reflection for ${field.key}...',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _isSaved ? null : _saveEntry,
          icon: Icon(_isSaved ? Icons.check_rounded : Icons.save_outlined),
          label: Text(
            _isSaved
                ? (isTamil ? 'சேமிக்கப்பட்டது' : 'Saved')
                : (isTamil ? 'சேமி' : 'Save Quiet Time'),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _shareWidgetImage(
                  _journalRepaintKey,
                  'quiet_time_${_formattedDate(_selectedDate)}.png',
                  '$methodTitle Quiet Time (${_formattedDate(_selectedDate)}) — The Word',
                ),
                icon: const Icon(Icons.share_rounded, size: 18),
                label: Text(isTamil ? 'பகிர்' : 'Share'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _showJournalStep = false),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: Text(isTamil ? 'பின்செல்' : 'Back'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
