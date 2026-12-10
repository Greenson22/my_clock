import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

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
      return AlertDialog(
        title: const Text('Pilih Suara Alarm'),
        contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...kDefaultAlarmSounds.map((sound) {
              final isSelected = effectiveCurrent == sound.id;
              return ListTile(
                leading: Icon(
                  sound.icon,
                  color: isSelected
                      ? Theme.of(dialogContext).colorScheme.primary
                      : null,
                ),
                title: Text(sound.label),
                trailing: isSelected
                    ? Icon(
                        Icons.check_rounded,
                        color: Theme.of(dialogContext).colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(dialogContext).pop(sound.id),
              );
            }),
            const Divider(),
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
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
        ],
      );
    },
  );
}
