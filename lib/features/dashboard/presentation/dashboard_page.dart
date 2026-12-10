import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../alarm/presentation/alarm_page.dart';
import '../../countdown/presentation/countdown_page.dart';
import '../../settings/presentation/settings_page.dart'; // Impor halaman pengaturan

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkRequiredPermissions();
    });
  }

  Future<void> _checkRequiredPermissions() async {
    final notifGranted = await Permission.notification.isGranted;
    final batteryGranted = await Permission.ignoreBatteryOptimizations.isGranted;
    final exactAlarmGranted = await Permission.scheduleExactAlarm.isGranted;

    if (notifGranted && batteryGranted && exactAlarmGranted) return;
    if (!mounted) return;

    final List<String> missing = [
      if (!notifGranted) '• Notifikasi (untuk menampilkan alarm & timer)',
      if (!batteryGranted)
        '• Abaikan Optimasi Baterai (agar timer tidak berhenti di latar belakang)',
      if (!exactAlarmGranted)
        '• Alarm & Pengingat Tepat Waktu (agar alarm berbunyi tepat waktu)',
    ];

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izin Diperlukan'),
        content: Text(
          'Agar My Clock berjalan optimal di latar belakang, mohon aktifkan izin berikut:\n\n${missing.join('\n')}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              if (!notifGranted) {
                await Permission.notification.request();
              }
              if (!batteryGranted) {
                await Permission.ignoreBatteryOptimizations.request();
              }
              if (!exactAlarmGranted) {
                await Permission.scheduleExactAlarm.request();
              }
              if (await Permission.notification.isPermanentlyDenied ||
                  await Permission.ignoreBatteryOptimizations.isPermanentlyDenied) {
                await openAppSettings();
              }
            },
            child: const Text('Aktifkan Sekarang'),
          ),
        ],
      ),
    );
  }

  // Tambahkan SettingsPage ke dalam daftar halaman
  final List<Widget> _pages = [
    const CountdownPage(),
    const AlarmPage(),
    const SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.timer_outlined),
            activeIcon: Icon(Icons.timer),
            label: 'Countdown',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.alarm_outlined),
            activeIcon: Icon(Icons.alarm),
            label: 'Alarm',
          ),
          // Tambahkan item navigasi untuk Pengaturan
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
