import 'package:flutter/material.dart';
import '../../../core/presentation/widgets/base_popup_dialog.dart';
import '../service/alarm_model.dart';

class EditAlarmDialog extends StatefulWidget {
  final Alarm alarm;
  final Function(String newLabel) onSave;

  const EditAlarmDialog({super.key, required this.alarm, required this.onSave});

  @override
  State<EditAlarmDialog> createState() => _EditAlarmDialogState();
}

class _EditAlarmDialogState extends State<EditAlarmDialog> {
  late final TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _labelController = TextEditingController(text: widget.alarm.label);
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_labelController.text.isNotEmpty) {
      widget.onSave(_labelController.text);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return BasePopupDialog(
      title: const Row(
        children: [
          Icon(Icons.edit_rounded, color: Colors.white, size: 20),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ubah Nama Alarm',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      themeColor: colorScheme.primary,
      titleColor: Colors.white,
      content: Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          controller: _labelController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama alarm',
            border: OutlineInputBorder(),
          ),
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
            FilledButton(onPressed: _handleSave, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}
