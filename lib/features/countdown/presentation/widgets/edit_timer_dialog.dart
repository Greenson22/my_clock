import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/presentation/widgets/base_popup_dialog.dart';
import '../../service/countdown_model.dart';
import '../../service/countdown_utils.dart';
import 'alarm_sound_picker_dialog.dart';
import 'timer_color_picker_dialog.dart';

class EditTimerDialog extends StatefulWidget {
  final CountdownTimer? timer;
  final void Function({
    required String? iconChar,
    required String name,
    required int durationSeconds,
    required String? alarmSound,
    required int? nameColor,
  })
  onSave;

  const EditTimerDialog({super.key, this.timer, required this.onSave});

  @override
  State<EditTimerDialog> createState() => _EditTimerDialogState();
}

class _EditTimerDialogState extends State<EditTimerDialog> {
  late final TextEditingController _iconController;
  late final TextEditingController _nameController;
  late int _hours;
  late int _minutes;
  late int _seconds;
  String? _alarmSoundPath;
  int? _nameColor;

  late final FixedExtentScrollController _hoursController;
  late final FixedExtentScrollController _minutesController;
  late final FixedExtentScrollController _secondsController;

  static const String _customPresetsKey = 'custom_quick_timer_presets';
  static const List<int> _defaultPresetSeconds = [300, 600, 900, 1800];
  List<int> _customPresetSeconds = [];

  @override
  void initState() {
    super.initState();
    _iconController = TextEditingController(
      text: widget.timer?.iconChar ?? '⏱️',
    );
    _nameController = TextEditingController(
      text: widget.timer?.name ?? defaultTimerName,
    );
    _alarmSoundPath = widget.timer?.alarmSound;
    _nameColor = widget.timer?.nameColor;

    final totalSeconds =
        widget.timer?.initialDurationSeconds ??
        parseDuration(defaultTimeString);
    _hours = (totalSeconds ~/ 3600).clamp(0, 99);
    _minutes = (totalSeconds % 3600) ~/ 60;
    _seconds = totalSeconds % 60;

    _hoursController = FixedExtentScrollController(initialItem: _hours);
    _minutesController = FixedExtentScrollController(initialItem: _minutes);
    _secondsController = FixedExtentScrollController(initialItem: _seconds);

    _loadCustomPresets();
  }

  Future<void> _loadCustomPresets() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_customPresetsKey) ?? [];
    if (!mounted) return;
    setState(() {
      _customPresetSeconds = saved
          .map((e) => int.tryParse(e))
          .whereType<int>()
          .where((e) => e > 0)
          .toList();
    });
  }

  Future<void> _saveCustomPresets() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _customPresetsKey,
      _customPresetSeconds.map((e) => e.toString()).toList(),
    );
  }

  void _applyDurationSeconds(int totalSeconds) {
    final h = (totalSeconds ~/ 3600).clamp(0, 99);
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    setState(() {
      _hours = h;
      _minutes = m;
      _seconds = s;
    });
    _hoursController.jumpToItem(h);
    _minutesController.jumpToItem(m);
    _secondsController.jumpToItem(s);
  }

  Future<void> _addCustomPreset() async {
    final currentSeconds = (_hours * 3600) + (_minutes * 60) + _seconds;
    if (currentSeconds <= 0) return;
    if (_defaultPresetSeconds.contains(currentSeconds) ||
        _customPresetSeconds.contains(currentSeconds)) {
      return;
    }
    setState(() {
      _customPresetSeconds.add(currentSeconds);
    });
    await _saveCustomPresets();
  }

  Future<void> _removeCustomPreset(int seconds) async {
    setState(() {
      _customPresetSeconds.remove(seconds);
    });
    await _saveCustomPresets();
  }

  String _formatPresetLabel(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    final parts = <String>[];
    if (h > 0) parts.add('${h}j');
    if (m > 0) parts.add('${m}m');
    if (s > 0) parts.add('${s}d');
    return parts.join(' ');
  }

  @override
  void dispose() {
    _iconController.dispose();
    _nameController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    super.dispose();
  }

  Future<void> _pickAlarmSound() async {
    final picked = await showAlarmSoundPickerDialog(
      context,
      currentSound: _alarmSoundPath,
    );
    if (picked != null) {
      setState(() {
        _alarmSoundPath = picked;
      });
    }
  }

  Widget _buildWheelPicker({
    required String label,
    required int itemCount,
    required FixedExtentScrollController controller,
    required ValueChanged<int> onChanged,
    bool looping = false,
  }) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 120,
            child: CupertinoPicker(
              scrollController: controller,
              itemExtent: 36,
              looping: looping,
              onSelectedItemChanged: onChanged,
              children: List.generate(
                itemCount,
                (index) => Center(
                  child: Text(
                    index.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final themeColor = colorScheme.primary;
    final titleColor = colorScheme.onPrimary;

    return BasePopupDialog(
      title: Text(
        widget.timer == null ? 'Tambah Timer' : 'Ubah Timer',
        style: TextStyle(
          color: titleColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      themeColor: themeColor,
      titleColor: titleColor,
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 84,
                  child: TextField(
                    controller: _iconController,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24),
                    decoration: const InputDecoration(
                      labelText: 'Ikon',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama timer',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickAlarmSound,
                    icon: const Icon(Icons.music_note),
                    label: Text(
                      'Suara: ${getAlarmSoundLabel(_alarmSoundPath)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (_alarmSoundPath != null && _alarmSoundPath!.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Reset ke suara default',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _alarmSoundPath = null;
                      });
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimerColorPickerDialog(
                        context,
                        timerName: _nameController.text.trim(),
                        initialColorValue: _nameColor,
                      );
                      if (picked != null) {
                        setState(() {
                          _nameColor = picked;
                        });
                      }
                    },
                    icon: Icon(
                      Icons.palette_outlined,
                      color: _nameColor != null ? Color(_nameColor!) : null,
                    ),
                    label: Text(
                      _nameColor != null
                          ? 'Warna Nama: Kustom'
                          : 'Warna Nama: Default',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (_nameColor != null) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Reset warna nama',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _nameColor = null;
                      });
                    },
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildWheelPicker(
                  label: 'Jam',
                  itemCount: 100,
                  controller: _hoursController,
                  onChanged: (value) => _hours = value,
                ),
                const Text(
                  ':',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                _buildWheelPicker(
                  label: 'Menit',
                  itemCount: 60,
                  controller: _minutesController,
                  looping: true,
                  onChanged: (value) => _minutes = value,
                ),
                const Text(
                  ':',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                _buildWheelPicker(
                  label: 'Detik',
                  itemCount: 60,
                  controller: _secondsController,
                  looping: true,
                  onChanged: (value) => _seconds = value,
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pilih Cepat',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ..._defaultPresetSeconds.map(
                    (sec) => ActionChip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: colorScheme.surfaceContainerLow,
                      side: BorderSide(color: colorScheme.outlineVariant),
                      label: Text(_formatPresetLabel(sec)),
                      onPressed: () => _applyDurationSeconds(sec),
                    ),
                  ),
                  ..._customPresetSeconds.map(
                    (sec) => InputChip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: colorScheme.secondaryContainer
                          .withValues(alpha: 0.5),
                      side: BorderSide(
                        color: colorScheme.secondary.withValues(alpha: 0.3),
                      ),
                      label: Text(_formatPresetLabel(sec)),
                      onPressed: () => _applyDurationSeconds(sec),
                      onDeleted: () => _removeCustomPreset(sec),
                    ),
                  ),
                  ActionChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    backgroundColor: colorScheme.primaryContainer.withValues(
                      alpha: 0.45,
                    ),
                    side: BorderSide(
                      color: colorScheme.primary.withValues(alpha: 0.35),
                    ),
                    avatar: Icon(
                      Icons.add,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    label: Text(
                      'Custom',
                      style: TextStyle(color: colorScheme.primary),
                    ),
                    onPressed: _addCustomPreset,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () {
                final durationSeconds =
                    (_hours * 3600) + (_minutes * 60) + _seconds;
                final trimmedIcon = _iconController.text.trim();
                widget.onSave(
                  iconChar: trimmedIcon.isEmpty ? null : trimmedIcon,
                  name: _nameController.text,
                  durationSeconds: durationSeconds,
                  alarmSound: _alarmSoundPath,
                  nameColor: _nameColor,
                );
                Navigator.of(context).pop();
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
