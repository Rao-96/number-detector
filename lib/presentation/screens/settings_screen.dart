import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:number_detectors/domain/models/custom_number_format.dart';
import 'package:number_detectors/domain/ocr/format_pattern_inferrer.dart';
import 'package:number_detectors/presentation/providers/settings_providers.dart';
import 'package:uuid/uuid.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late AppSettings _ocrDraft;
  final _exampleFormatController = TextEditingController();
  String? _exampleFormatError;

  @override
  void initState() {
    super.initState();
    _ocrDraft = ref.read(appSettingsProvider);
  }

  @override
  void dispose() {
    _exampleFormatController.dispose();
    super.dispose();
  }

  bool get _hasOcrChanges {
    final committed = ref.read(appSettingsProvider);
    return !_ocrDraft.hasSameOcrSettingsAs(committed);
  }

  void _updateOcrDraft(AppSettings Function(AppSettings current) updater) {
    setState(() => _ocrDraft = updater(_ocrDraft));
  }

  void _resetOcrDraft() {
    setState(() => _ocrDraft = ref.read(appSettingsProvider));
  }

  Future<void> _applyOcrSettings() async {
    final committed = ref.read(appSettingsProvider);
    final merged = committed.mergeOcrSettingsFrom(_ocrDraft);
    await ref.read(appSettingsProvider.notifier).update(merged);
    ref.read(cameraSettingsRevisionProvider.notifier).state++;

    if (!mounted) {
      return;
    }

    setState(() => _ocrDraft = merged);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OCR and camera settings applied.')),
    );
  }

  Future<void> _saveFormatSetting(
    AppSettings Function(AppSettings current) updater,
  ) async {
    final updated = updater(ref.read(appSettingsProvider));
    await ref.read(appSettingsProvider.notifier).update(updated);
  }

  Future<void> _addCustomFormat() async {
    final example = _exampleFormatController.text.trim();
    final inference = FormatPatternInferrer.infer(example);
    if (!inference.isSuccess) {
      setState(() => _exampleFormatError = inference.errorMessage);
      return;
    }

    final settings = ref.read(appSettingsProvider);
    final newFormat = CustomNumberFormat(
      id: const Uuid().v4(),
      example: example,
      pattern: inference.pattern!,
      enabled: true,
    );

    await _saveFormatSetting(
      (s) => s.copyWith(
        customFormats: [...s.customFormats, newFormat],
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _exampleFormatError = null;
      _exampleFormatController.clear();
    });
  }

  Future<void> _toggleCustomFormat(String id, bool enabled) async {
    await _saveFormatSetting(
      (s) => s.copyWith(
        customFormats: s.customFormats
            .map((format) => format.id == id
                ? format.copyWith(enabled: enabled)
                : format)
            .toList(),
      ),
    );
  }

  Future<void> _deleteCustomFormat(String id) async {
    await _saveFormatSetting(
      (s) => s.copyWith(
        customFormats:
            s.customFormats.where((format) => format.id != id).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionHeader(title: 'Number format'),
                SwitchListTile(
                  title: const Text('Recognize dates'),
                  subtitle: const Text('DD.MM.YYYY, MM/DD/YYYY patterns'),
                  value: settings.recognizeDates,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(recognizeDates: value),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Recognize time'),
                  subtitle: const Text('HH:mm and HH:mm:ss patterns'),
                  value: settings.recognizeTime,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(recognizeTime: value),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Recognize currency'),
                  value: settings.recognizeCurrency,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(recognizeCurrency: value),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Recognize decimals'),
                  value: settings.recognizeDecimals,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(recognizeDecimals: value),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Recognize spaced numbers'),
                  subtitle: const Text(
                    'e.g. 070 261 3842 (digits with spaces only)',
                  ),
                  value: settings.recognizeSpacedNumbers,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(recognizeSpacedNumbers: value),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Display grouping'),
                  subtitle: const Text('Show thousands separators in results'),
                  value: settings.displayGrouping,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(displayGrouping: value),
                  ),
                ),
                SwitchListTile(
                  title: const Text('Prefer date interpretation'),
                  value: settings.preferDateInterpretation,
                  onChanged: (value) => _saveFormatSetting(
                    (s) => s.copyWith(preferDateInterpretation: value),
                  ),
                ),
                const SizedBox(height: 8),
                _SectionHeader(title: 'Custom formats from examples'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _exampleFormatController,
                    decoration: InputDecoration(
                      labelText: 'Example format',
                      hintText: '12:23',
                      errorText: _exampleFormatError,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() => _exampleFormatError = null),
                    onSubmitted: (_) => _addCustomFormat(),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _addCustomFormat,
                    icon: const Icon(Icons.add),
                    label: const Text('Add format'),
                  ),
                ),
                for (final format in settings.customFormats)
                  SwitchListTile(
                    secondary: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteCustomFormat(format.id),
                    ),
                    title: Text(format.example),
                    subtitle: Text('Pattern: ${format.pattern}'),
                    value: format.enabled,
                    onChanged: (value) =>
                        _toggleCustomFormat(format.id, value),
                  ),
                const SizedBox(height: 12),
                _SectionHeader(title: 'ML Kit resolution'),
                if (_hasOcrChanges)
                  const ListTile(
                    dense: true,
                    leading: Icon(Icons.info_outline),
                    title: Text('Unsaved OCR / camera changes'),
                  ),
                ListTile(
                  title: const Text('Camera resolution'),
                  subtitle: Text(_resolutionLabel(_ocrDraft.cameraResolution)),
                ),
                Slider(
                  value: _ocrDraft.cameraResolution.index.toDouble(),
                  min: 0,
                  max: (ResolutionPreset.values.length - 1).toDouble(),
                  divisions: ResolutionPreset.values.length - 1,
                  label: _resolutionLabel(_ocrDraft.cameraResolution),
                  onChanged: (value) => _updateOcrDraft(
                    (s) => s.copyWith(
                      cameraResolution:
                          ResolutionPreset.values[value.round()],
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('OCR input scale'),
                  subtitle: Text('${(_ocrDraft.ocrInputScale * 100).round()}%'),
                ),
                Slider(
                  value: _ocrDraft.ocrInputScale,
                  min: 0.5,
                  max: 1.0,
                  divisions: 2,
                  label: '${(_ocrDraft.ocrInputScale * 100).round()}%',
                  onChanged: (value) =>
                      _updateOcrDraft((s) => s.copyWith(ocrInputScale: value)),
                ),
                const SizedBox(height: 12),
                _SectionHeader(title: 'Accuracy & consensus'),
                _SliderTile(
                  title: 'Live sessions',
                  value: _ocrDraft.liveSessionCount.toDouble(),
                  min: 3,
                  max: 8,
                  divisions: 5,
                  label: '${_ocrDraft.liveSessionCount}',
                  onChanged: (value) => _updateOcrDraft(
                    (s) => s.copyWith(liveSessionCount: value.round()),
                  ),
                ),
                _SliderTile(
                  title: 'Live interval (ms)',
                  value: _ocrDraft.liveSessionIntervalMs.toDouble(),
                  min: 100,
                  max: 800,
                  divisions: 7,
                  label: '${_ocrDraft.liveSessionIntervalMs}ms',
                  onChanged: (value) => _updateOcrDraft(
                    (s) => s.copyWith(liveSessionIntervalMs: value.round()),
                  ),
                ),
                _SliderTile(
                  title: 'Still image sessions',
                  value: _ocrDraft.stillSessionCount.toDouble(),
                  min: 2,
                  max: 6,
                  divisions: 4,
                  label: '${_ocrDraft.stillSessionCount}',
                  onChanged: (value) => _updateOcrDraft(
                    (s) => s.copyWith(stillSessionCount: value.round()),
                  ),
                ),
                _SliderTile(
                  title: 'Min confidence',
                  value: _ocrDraft.minConfidence * 100,
                  min: 20,
                  max: 80,
                  divisions: 6,
                  label: '${(_ocrDraft.minConfidence * 100).round()}%',
                  onChanged: (value) => _updateOcrDraft(
                    (s) => s.copyWith(minConfidence: value / 100),
                  ),
                ),
                _SliderTile(
                  title: 'Cluster sensitivity',
                  value: _ocrDraft.clusterDistanceRatio * 100,
                  min: 5,
                  max: 30,
                  divisions: 5,
                  label: _ocrDraft.clusterDistanceRatio.toStringAsFixed(2),
                  onChanged: (value) => _updateOcrDraft(
                    (s) => s.copyWith(clusterDistanceRatio: value / 100),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionHeader(title: 'History'),
                SwitchListTile(
                  title: const Text('Auto-save captures'),
                  value: settings.autoSaveCaptures,
                  onChanged: (value) =>
                      notifier.patch((s) => s.copyWith(autoSaveCaptures: value)),
                ),
                ListTile(
                  title: const Text('Max history items'),
                  subtitle: Text('${settings.maxHistoryItems}'),
                ),
                Slider(
                  value: settings.maxHistoryItems.toDouble(),
                  min: 50,
                  max: 200,
                  divisions: 3,
                  label: '${settings.maxHistoryItems}',
                  onChanged: (value) => notifier.patch(
                    (s) => s.copyWith(maxHistoryItems: value.round()),
                  ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          Material(
            elevation: 8,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _hasOcrChanges ? _resetOcrDraft : null,
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _hasOcrChanges ? _applyOcrSettings : null,
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolutionLabel(ResolutionPreset preset) {
    return switch (preset) {
      ResolutionPreset.low => 'Low',
      ResolutionPreset.medium => 'Medium',
      ResolutionPreset.high => 'High',
      ResolutionPreset.veryHigh => 'Very High',
      ResolutionPreset.ultraHigh => 'Ultra High',
      ResolutionPreset.max => 'Max',
    };
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.label,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String label;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: Text(label),
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: label,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
