import 'package:flutter/material.dart';
import 'package:flutter_alarm_clock/flutter_alarm_clock.dart';
import '../../../core/presentation/widgets/base_popup_dialog.dart';
import '../../../core/presentation/widgets/confirm_dialog.dart';
import '../service/alarm_model.dart';
import '../service/alarm_service.dart';
import '../widgets/add_alarm_sheet.dart';
import '../widgets/alarm_card.dart';
import '../widgets/edit_alarm_dialog.dart'; // Impor dialog edit

class AlarmPage extends StatefulWidget {
  const AlarmPage({super.key});

  @override
  State<AlarmPage> createState() => _AlarmPageState();
}

class _AlarmPageState extends State<AlarmPage> {
  final AlarmService _alarmService = AlarmService();

  @override
  void initState() {
    super.initState();
    _loadAlarms();
  }

  void _loadAlarms() async {
    await _alarmService.loadAlarms();
    setState(() {});
  }

  void _addAlarm(Alarm alarm) {
    setState(() {
      _alarmService.addAlarm(alarm);
    });
    // Setel alarm di sistem
    FlutterAlarmClock.createAlarm(
      hour: alarm.time.hour,
      minutes: alarm.time.minute,
      title: alarm.label,
    );
  }

  void _toggleAlarm(String id) {
    setState(() {
      _alarmService.toggleAlarm(id);
    });
  }

  Future<void> _confirmDeleteAlarm(Alarm alarm) async {
    final confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Alarm',
      message: 'Apakah Anda yakin ingin menghapus alarm "${alarm.label}"?',
      confirmText: 'Hapus',
    );
    if (confirmed) {
      setState(() {
        _alarmService.deleteAlarm(alarm.id);
      });
    }
  }

  // Fungsi untuk update nama alarm
  void _updateAlarmLabel(Alarm alarm, String newLabel) {
    alarm.label = newLabel;
    setState(() {
      _alarmService.updateAlarm(alarm);
    });
  }

  void _showAddAlarmSheet() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final colorScheme = Theme.of(dialogContext).colorScheme;
        return BasePopupDialog(
          title: const Row(
            children: [
              Icon(Icons.alarm_add_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Tambah Alarm Baru',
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
            child: AddAlarmSheet(onAddAlarm: _addAlarm),
          ),
          footer: const SizedBox.shrink(),
        );
      },
    );
  }

  // Fungsi untuk menampilkan dialog edit
  Future<void> _showEditAlarmDialog(Alarm alarm) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return EditAlarmDialog(
          alarm: alarm,
          onSave: (newLabel) {
            _updateAlarmLabel(alarm, newLabel);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Alarm",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAlarmSheet,
        icon: const Icon(Icons.add),
        label: const Text("Alarm Baru"),
      ),
      body: _alarmService.alarms.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.alarm_off_rounded,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Belum ada alarm",
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: _alarmService.alarms.length,
              itemBuilder: (context, index) {
                final alarm = _alarmService.alarms[index];
                return AlarmCard(
                  alarm: alarm,
                  onToggle: () => _toggleAlarm(alarm.id),
                  onDelete: () => _confirmDeleteAlarm(alarm),
                  // Panggil dialog edit saat card diklik
                  onEdit: () => _showEditAlarmDialog(alarm),
                );
              },
            ),
    );
  }
}
