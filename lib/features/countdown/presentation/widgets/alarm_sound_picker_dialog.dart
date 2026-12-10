import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/presentation/widgets/base_popup_dialog.dart';

class DefaultAlarmSound {
  final String id;
  final String label;
  final IconData icon;

  const DefaultAlarmSound({
    required this.id,
    required this.label,
    required this.icon,
  });
}

const List<DefaultAlarmSound> kDefaultAlarmSounds = [
  DefaultAlarmSound(
    id: 'default:alarm',
    label: 'Default (Alarm)',
    icon: Icons.alarm_rounded,
  ),
  DefaultAlarmSound(
    id: 'default:ringtone',
    label: 'Default (Ringtone)',
    icon: Icons.ring_volume_rounded,
  ),
  DefaultAlarmSound(
    id: 'default:notification',
    label: 'Default (Notifikasi)',
    icon: Icons.notifications_active_rounded,
  ),
];

String getAlarmSoundLabel(String? alarmSound) {
  if (alarmSound == null || alarmSound.isEmpty) {
    return 'Default (Alarm)';
  }
  for (final item in kDefaultAlarmSounds) {
    if (item.id == alarmSound) {
      return item.label;
    }
  }
  return alarmSound.split('/').last;
}

Future<String?> showAlarmSoundPickerDialog(
  BuildContext context, {
  String? currentSound,
}) {
  final effectiveCurrent =
      (currentSound == null || currentSound.isEmpty) ? 'default:alarm' : currentSound;

  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final colorScheme = theme.colorScheme;
      return BasePopupDialog(
        title: const Row(
          children: [
            Icon(Icons.music_note_rounded, color: Colors.white, size: 22),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Pilih Suara Alarm',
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
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),
            ...kDefaultAlarmSounds.map((sound) {
              final isSelected = effectiveCurrent == sound.id;
              return ListTile(
                leading: Icon(
                  sound.icon,
                  color: isSelected ? colorScheme.primary : null,
                ),
                title: Text(sound.label),
                trailing: isSelected
                    ? Icon(Icons.check_rounded, color: colorScheme.primary)
                    : null,
                onTap: () => Navigator.of(dialogContext).pop(sound.id),
              );
            }),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.folder_open_rounded),
              title: const Text('Pilih File Audio...'),
              onTap: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.audio,
                );
                if (result != null &&
                    result.files.single.path != null &&
                    dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(result.files.single.path);
                }
              },
            ),
          ],
        ),
        footer: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
