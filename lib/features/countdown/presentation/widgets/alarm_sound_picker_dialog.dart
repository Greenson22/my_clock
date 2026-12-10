import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/presentation/widgets/base_popup_dialog.dart';

const String _kSavedCustomSoundsKey = 'saved_custom_alarm_sounds';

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

({String path, int startSeconds}) parseCustomAlarmSound(String sound) {
  final idx = sound.indexOf('#t=');
  if (idx == -1) {
    return (path: sound, startSeconds: 0);
  }
  final path = sound.substring(0, idx);
  final sec = int.tryParse(sound.substring(idx + 3)) ?? 0;
  return (path: path, startSeconds: sec);
}

String _formatMmSs(int totalSeconds) {
  final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final s = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

String getAlarmSoundLabel(String? alarmSound) {
  if (alarmSound == null || alarmSound.isEmpty) {
    return 'Default (Alarm)';
  }
  for (final item in kDefaultAlarmSounds) {
    if (item.id == alarmSound) {
      return item.label;
    }
  }
  final parsed = parseCustomAlarmSound(alarmSound);
  final fileName = parsed.path.split('/').last;
  if (parsed.startSeconds > 0) {
    return '$fileName (${_formatMmSs(parsed.startSeconds)})';
  }
  return fileName;
}

Future<String?> showAlarmSoundPickerDialog(
  BuildContext context, {
  String? currentSound,
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) =>
        _AlarmSoundPickerDialog(currentSound: currentSound),
  );
}

class _AlarmSoundPickerDialog extends StatefulWidget {
  final String? currentSound;

  const _AlarmSoundPickerDialog({this.currentSound});

  @override
  State<_AlarmSoundPickerDialog> createState() =>
      _AlarmSoundPickerDialogState();
}

class _AlarmSoundPickerDialogState extends State<_AlarmSoundPickerDialog> {
  List<String> _savedSounds = [];

  @override
  void initState() {
    super.initState();
    _loadSavedSounds();
  }

  Future<void> _loadSavedSounds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_kSavedCustomSoundsKey) ?? [];
    if (mounted) {
      setState(() {
        _savedSounds = list;
      });
    }
  }

  Future<void> _addSavedSound(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = List<String>.from(_savedSounds);
    if (!updated.contains(path)) {
      updated.insert(0, path);
      await prefs.setStringList(_kSavedCustomSoundsKey, updated);
    }
  }

  Future<void> _removeSavedSound(String path) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = List<String>.from(_savedSounds)..remove(path);
    await prefs.setStringList(_kSavedCustomSoundsKey, updated);
    if (mounted) {
      setState(() {
        _savedSounds = updated;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final effectiveCurrent =
        (widget.currentSound == null || widget.currentSound!.isEmpty)
            ? 'default:alarm'
            : widget.currentSound!;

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
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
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
                onTap: () => Navigator.of(context).pop(sound.id),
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
                if (result != null && result.files.single.path != null) {
                  final rawPath = result.files.single.path!;
                  if (!context.mounted) return;
                  final finalSound = await showDialog<String>(
                    context: context,
                    builder: (_) => _AudioTimestampDialog(filePath: rawPath),
                  );
                  if (finalSound != null) {
                    await _addSavedSound(finalSound);
                    if (context.mounted) {
                      Navigator.of(context).pop(finalSound);
                    }
                  }
                }
              },
            ),
            if (_savedSounds.isNotEmpty) ...[
              const Divider(height: 1),
              ExpansionTile(
                leading: const Icon(Icons.library_music_rounded),
                title: Text('Suara Tersimpan (${_savedSounds.length})'),
                children: _savedSounds.map((path) {
                  final isSelected = effectiveCurrent == path;
                  final fileName = getAlarmSoundLabel(path);
                  return ListTile(
                    contentPadding: const EdgeInsets.only(left: 28, right: 12),
                    leading: Icon(
                      Icons.audio_file_rounded,
                      color: isSelected ? colorScheme.primary : null,
                    ),
                    title: _MarqueeText(text: fileName),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isSelected)
                          Icon(Icons.check_rounded, color: colorScheme.primary),
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          tooltip: 'Hapus dari daftar',
                          onPressed: () => _removeSavedSound(path),
                        ),
                      ],
                    ),
                    onTap: () => Navigator.of(context).pop(path),
                  );
                }).toList(),
              ),
            ],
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
          ],
        ),
      ),
    );
  }
}

class _AudioTimestampDialog extends StatefulWidget {
  final String filePath;

  const _AudioTimestampDialog({required this.filePath});

  @override
  State<_AudioTimestampDialog> createState() => _AudioTimestampDialogState();
}

class _AudioTimestampDialogState extends State<_AudioTimestampDialog> {
  final AudioPlayer _player = AudioPlayer();
  Duration _duration = Duration.zero;
  int _startSeconds = 0;
  bool _isPlaying = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      final dur = await _player.setFilePath(widget.filePath);
      _player.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
          });
        }
      });
      if (mounted) {
        setState(() {
          _duration = dur ?? Duration.zero;
          _isReady = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isReady = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.seek(Duration(seconds: _startSeconds));
      await _player.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxSec = _duration.inSeconds > 0 ? _duration.inSeconds : 1;
    final fileName = widget.filePath.split('/').last;

    return BasePopupDialog(
      title: const Row(
        children: [
          Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 22),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pilih Bagian Lagu',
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 12),
            if (!_isReady)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )
            else ...[
              Row(
                children: [
                  IconButton.filled(
                    onPressed: _togglePlay,
                    icon: Icon(
                      _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Slider(
                      value: _startSeconds.clamp(0, maxSec).toDouble(),
                      min: 0,
                      max: maxSec.toDouble(),
                      onChanged: (val) async {
                        final sec = val.round();
                        setState(() {
                          _startSeconds = sec;
                        });
                        await _player.seek(Duration(seconds: sec));
                      },
                    ),
                  ),
                ],
              ),
              Text(
                'Mulai dari: ${_formatMmSs(_startSeconds)} / ${_formatMmSs(_duration.inSeconds)}',
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurfaceVariant,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () {
                _player.stop();
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () {
                _player.stop();
                final result = _startSeconds > 0
                    ? '${widget.filePath}#t=$_startSeconds'
                    : widget.filePath;
                Navigator.of(context).pop(result);
              },
              child: const Text('Pilih'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarqueeText extends StatefulWidget {
  final String text;

  const _MarqueeText({required this.text});

  @override
  State<_MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<_MarqueeText>
    with SingleTickerProviderStateMixin {
  late final ScrollController _scrollController;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..addListener(() {
        if (_scrollController.hasClients) {
          final maxScroll = _scrollController.position.maxScrollExtent;
          if (maxScroll > 0) {
            _scrollController.jumpTo(_animController.value * maxScroll);
          }
        }
      });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _scrollController.hasClients &&
          _scrollController.position.maxScrollExtent > 0) {
        _animController.repeat();
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        children: [
          Text(widget.text, maxLines: 1),
          const SizedBox(width: 48),
          Text(widget.text, maxLines: 1),
        ],
      ),
    );
  }
}
