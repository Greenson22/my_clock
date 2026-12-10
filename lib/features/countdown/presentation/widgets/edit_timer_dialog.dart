import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/presentation/widgets/base_popup_dialog.dart';
import '../../service/countdown_model.dart';

class EditTimerDialog extends StatefulWidget {
  final CountdownTimer timer;
  final void Function({
    required String? iconChar,
    required String name,
    required int durationSeconds,
    required String? alarmSound,
  })
  onSave;

  const EditTimerDialog({super.key, required this.timer, required this.onSave});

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

  late final FixedExtentScrollController _hoursController;
  late final FixedExtentScrollController _minutesController;
  late final FixedExtentScrollController _secondsController;

  @override
  void initState() {
    super.initState();
    _iconController = TextEditingController(
      text: widget.timer.iconChar ?? '⏱️',
    );
    _nameController = TextEditingController(text: widget.timer.name);
    _alarmSoundPath = widget.timer.alarmSound;

    final totalSeconds = widget.timer.initialDurationSeconds;
    _hours = (totalSeconds ~/ 3600).clamp(0, 99);
    _minutes = (totalSeconds % 3600) ~/ 60;
    _seconds = totalSeconds % 60;

    _hoursController = FixedExtentScrollController(initialItem: _hours);
    _minutesController = FixedExtentScrollController(initialItem: _minutes);
    _secondsController = FixedExtentScrollController(initialItem: _seconds);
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
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _alarmSoundPath = result.files.single.path;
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
        'Ubah Timer',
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
                    autofocus: true,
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
                      _alarmSoundPath != null && _alarmSoundPath!.isNotEmpty
                          ? _alarmSoundPath!.split('/').last
                          : 'Suara Alarm: Default',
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
