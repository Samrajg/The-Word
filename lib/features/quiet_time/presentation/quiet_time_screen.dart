import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/state/app_state.dart';

enum MeditationMethod { aspect, soap }

/// Quiet Time Screen with Calendar date picker, 2-option Meditation Method
/// selector (ASPECT / SOAP), per-letter text boxes, and private local storage.
class QuietTimeScreen extends StatefulWidget {
  const QuietTimeScreen({super.key});

  @override
  State<QuietTimeScreen> createState() => _QuietTimeScreenState();
}

class _QuietTimeScreenState extends State<QuietTimeScreen> {
  DateTime _selectedDate = DateTime.now();
  MeditationMethod _selectedMethod = MeditationMethod.aspect;
  bool _showJournalStep = false;

  final Map<String, TextEditingController> _controllers = {};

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

  @override
  void initState() {
    super.initState();
    _initControllers();
    _loadEntryForDate(_selectedDate);
  }

  void _initControllers() {
    for (final key in {'A', 'S', 'P', 'E', 'C', 'T', 'O'}) {
      _controllers[key] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadEntryForDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dateKey(date));
    for (final c in _controllers.values) {
      c.clear();
    }
    if (raw != null) {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final methodStr = data['method'] as String?;
      if (methodStr == 'soap') {
        _selectedMethod = MeditationMethod.soap;
      } else {
        _selectedMethod = MeditationMethod.aspect;
      }
      final entries = data['entries'] as Map<String, dynamic>? ?? {};
      for (final e in entries.entries) {
        _controllers[e.key]?.text = e.value as String? ?? '';
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveEntry() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <String, String>{};
    for (final field in _activeFields) {
      entries[field.key] = _controllers[field.key]?.text ?? '';
    }
    final payload = jsonEncode({
      'method': _selectedMethod == MeditationMethod.aspect ? 'aspect' : 'soap',
      'entries': entries,
    });
    await prefs.setString(_dateKey(_selectedDate), payload);
    if (!mounted) return;
    final isTamil = AppStateScope.of(context).isTamil;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isTamil ? 'உள்ளூரில் சேமிக்கப்பட்டது' : 'Saved privately on device',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formattedDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: CalendarDatePicker(
            initialDate: _selectedDate,
            firstDate: DateTime(2020),
            lastDate: DateTime(2035),
            onDateChanged: (date) {
              setState(() {
                _selectedDate = date;
              });
              _loadEntryForDate(date);
            },
          ),
        ),
        const SizedBox(height: 20),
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

    return Column(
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
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _saveEntry,
          icon: const Icon(Icons.save_outlined),
          label: Text(isTamil ? 'சேமி' : 'Save Quiet Time'),
        ),
      ],
    );
  }
}
