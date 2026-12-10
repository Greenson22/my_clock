import 'package:flutter/material.dart';
import '../../../../core/presentation/widgets/confirm_dialog.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:reorderable_grid_view/reorderable_grid_view.dart';

import '../service/countdown_model.dart';
import '../service/countdown_utils.dart';
import 'widgets/timer_card.dart';
import 'widgets/edit_timer_dialog.dart';

class CountdownPage extends StatefulWidget {
  const CountdownPage({super.key});
  @override
  State<CountdownPage> createState() => _CountdownPageState();
}

class _CountdownPageState extends State<CountdownPage> {
  List<CountdownTimer> _activeTimers = [];
  final FlutterBackgroundService _service = FlutterBackgroundService();
  bool _isReorderEnabled = false;

  @override
  void initState() {
    super.initState();
    // Panggil fungsi inisialisasi yang baru
    initializeAndLoadTimers();
  }

  // [BARU] Buat fungsi async untuk inisialisasi
  Future<void> initializeAndLoadTimers() async {
    // Pastikan service sudah berjalan sebelum melanjutkan
    await _service.startService();
    _service.invoke('setAsForeground');

    // Setup listener untuk menerima update data timer
    _service.on('updateTimers').listen((data) {
      if (data == null || data['timers'] == null) return;
      final List timerDataList = data['timers'] as List;
      if (mounted) {
        setState(() {
          _activeTimers = timerDataList
              .map(
                (timerJson) =>
                    CountdownTimer.fromJson(timerJson as Map<String, dynamic>),
              )
              .toList();
        });
      }
    });

    // Minta data timer awal setelah semuanya siap
    _service.invoke('requestInitialTimers');
  }

  void _stopAlarm() => _service.invoke('stopAlarm');
  void _clearAllTimers() => _service.invoke('clearAll');

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      final CountdownTimer item = _activeTimers.removeAt(oldIndex);
      _activeTimers.insert(newIndex, item);
    });
    _service.invoke('reorderTimers', {
      'timers': _activeTimers.map((t) => t.toJson()).toList(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Multi Timer",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          if (_activeTimers.length > 1)
            IconButton(
              icon: Icon(_isReorderEnabled ? Icons.check : Icons.drag_handle),
              tooltip: _isReorderEnabled
                  ? "Selesai Mengurutkan"
                  : "Ubah Urutan",
              onPressed: () {
                setState(() {
                  _isReorderEnabled = !_isReorderEnabled;
                });
              },
            ),
          if (_activeTimers.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: "Hapus Semua Timer",
              onPressed: _showClearAllConfirmationDialog,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTimerSheet,
        label: const Text('Timer Baru'),
        icon: const Icon(Icons.add),
      ),
      body: _activeTimers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.hourglass_empty_rounded,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Belum ada timer",
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Tekan tombol 'Timer Baru' untuk memulai.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ReorderableGridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                // [MODIFIKASI] Diubah dari 0.9 ke 0.85 untuk memberi sedikit
                // ruang tinggi ekstra dan memperbaiki overflow.
                childAspectRatio: 0.85,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _activeTimers.length,
              dragEnabled: _isReorderEnabled,
              onReorder: _onReorder,
              itemBuilder: (context, index) {
                final timer = _activeTimers[index];
                return TimerCard(
                  key: ValueKey(timer.id),
                  timer: timer,
                  isReorderEnabled: _isReorderEnabled,
                  onStopAlarm: _stopAlarm,
                  onResume: () =>
                      _service.invoke('resumeTimer', {'id': timer.id}),
                  onPause: () =>
                      _service.invoke('pauseTimer', {'id': timer.id}),
                  onReset: () =>
                      _service.invoke('resetTimer', {'id': timer.id}),
                  onDelete: () => _showDeleteConfirmationDialog(timer),
                  onEdit: () => _showEditTimerDialog(timer),
                );
              },
            ),
    );
  }

  void _showAddTimerSheet() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return EditTimerDialog(
          onSave: ({
            required iconChar,
            required name,
            required durationSeconds,
            required alarmSound,
            required nameColor,
          }) {
            if (durationSeconds > 0) {
              _service.invoke('addTimer', {
                'duration': durationSeconds,
                'name': name.isEmpty ? defaultTimerName : name,
                'alarmSound': alarmSound,
                'iconChar': iconChar,
                'nameColor': nameColor,
              });
            }
          },
        );
      },
    );
  }

  Future<void> _showDeleteConfirmationDialog(CountdownTimer timer) async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Timer',
      message: 'Apakah Anda yakin ingin menghapus timer "${timer.name}"?',
      confirmText: 'Hapus',
    );
    if (confirmed) {
      _service.invoke('removeTimer', {'id': timer.id});
    }
  }

  Future<void> _showClearAllConfirmationDialog() async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Semua Timer',
      message: 'Apakah Anda yakin ingin menghapus semua timer?',
      confirmText: 'Hapus Semua',
    );
    if (confirmed && mounted) {
      final deletedTimers = List<CountdownTimer>.from(_activeTimers);
      _clearAllTimers();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: const Text('Semua timer telah dihapus'),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Urungkan',
              onPressed: () {
                for (final t in deletedTimers) {
                  _service.invoke('addTimer', {
                    'duration': t.initialDurationSeconds,
                    'name': t.name,
                    'alarmSound': t.alarmSound,
                    'iconChar': t.iconChar,
                    'nameColor': t.nameColor,
                  });
                }
              },
            ),
          ),
        );
    }
  }

  Future<void> _showEditTimerDialog(CountdownTimer timer) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return EditTimerDialog(
          timer: timer,
          onSave: ({
            required iconChar,
            required name,
            required durationSeconds,
            required alarmSound,
            required nameColor,
          }) {
            if (iconChar != null && iconChar != timer.iconChar) {
              _service.invoke('updateTimerIcon', {
                'id': timer.id,
                'iconChar': iconChar,
              });
            }
            if (name.isNotEmpty && name != timer.name) {
              _service.invoke('updateTimerName', {
                'id': timer.id,
                'name': name,
              });
            }
            if (durationSeconds > 0 &&
                durationSeconds != timer.initialDurationSeconds) {
              _service.invoke('updateTimerDuration', {
                'id': timer.id,
                'duration': durationSeconds,
              });
            }
            if (alarmSound != timer.alarmSound) {
              _service.invoke('updateTimerAlarmSound', {
                'id': timer.id,
                'alarmSound': alarmSound,
              });
            }
            if (nameColor != timer.nameColor) {
              _service.invoke('updateTimerNameColor', {
                'id': timer.id,
                'nameColor': nameColor,
              });
            }
          },
        );
      },
    );
  }
}
