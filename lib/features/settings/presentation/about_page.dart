import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with SingleTickerProviderStateMixin {
  String _version = '...';
  late TabController _tabController;

  Timer? _verseTimer;
  int _currentVerseIndex = 0;

  final List<Map<String, String>> _verses = [
    {
      'text':
          '"Serahkanlah perbuatanmu kepada TUHAN,\nmaka terlaksanalah segala rencanamu."',
      'ref': '— Amsal 16:3 —',
    },
    {
      'text':
          '"Bukan kepada kami, ya TUHAN, bukan kepada kami,\ntetapi kepada nama-Mulah beri kemuliaan,\noleh karena kasih-Mu, oleh karena setia-Mu!"',
      'ref': '— Mazmur 115:1 —',
    },
    {
      'text':
          '"Apapun juga yang kamu perbuat,\nperbuatlah dengan segenap hatimu\nseperti untuk Tuhan dan bukan untuk manusia."',
      'ref': '— Kolose 3:23 —',
    },
    {
      'text':
          '"Percayalah kepada TUHAN dengan segenap hatimu,\ndan janganlah bersandar kepada pengertianmu sendiri.\nAkuilah Dia dalam segala lakumu,\nmaka Ia akan meluruskan jalanmu."',
      'ref': '— Amsal 3:5-6 —',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initPackageInfo();
    _initRandomVerse();
    _startVerseRotation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _verseTimer?.cancel();
    super.dispose();
  }

  void _initRandomVerse() {
    final random = Random();
    _currentVerseIndex = random.nextInt(_verses.length);
  }

  void _startVerseRotation() {
    _verseTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        setState(() {
          _currentVerseIndex = (_currentVerseIndex + 1) % _verses.length;
        });
      }
    });
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _version = 'Versi ${info.version}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colorScheme.primary,
          tabs: const [
            Tab(text: 'Fitur Aplikasi'),
            Tab(text: 'Pengembang'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeaturesTab(context),
          _buildDeveloperTab(context),
        ],
      ),
    );
  }

  Widget _buildFeaturesTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final features = [
      {
        'icon': Icons.timer_outlined,
        'title': 'Multi Countdown Timer',
        'subtitle':
            'Jalankan beberapa timer secara bersamaan dengan ikon kustom, progress ring dinamis, serta pengaturan urutan kartu.',
      },
      {
        'icon': Icons.music_note_rounded,
        'title': 'Suara Alarm Fleksibel',
        'subtitle':
            'Pilih suara bawaan (Alarm, Ringtone, Notifikasi) atau file audio dari perangkat yang diputar khusus pada layer audio Alarm.',
      },
      {
        'icon': Icons.notifications_active_outlined,
        'title': 'Kontrol Langsung dari Notifikasi',
        'subtitle':
            'Matikan alarm yang berbunyi langsung melalui tombol aksi pada notifikasi tanpa harus membuka aplikasi.',
      },
      {
        'icon': Icons.autorenew_rounded,
        'title': 'Layanan Latar Belakang Persisten',
        'subtitle':
            'Countdown tetap berjalan akurat dan berbunyi meskipun aplikasi ditutup atau layar perangkat dimatikan.',
      },
      {
        'icon': Icons.alarm_rounded,
        'title': 'Alarm Standar & Pengingat',
        'subtitle':
            'Buat alarm cepat atau manual dengan label yang dapat diubah serta konfirmasi keamanan sebelum menghapus.',
      },
      {
        'icon': Icons.palette_outlined,
        'title': 'Tema Terang & Gelap',
        'subtitle':
            'Tampilan modern berbasis Material 3 yang mendukung mode terang, gelap, atau mengikuti sistem perangkat.',
      },
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('assets/icon/icon.png', fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'MyClock',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manajemen Timer dan Alarm Andal Anda',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _version,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Fitur Utama',
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        ...features.map(
          (f) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  f['icon'] as IconData,
                  color: colorScheme.primary,
                ),
              ),
              title: Text(
                f['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  f['subtitle'] as String,
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeveloperTab(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final currentVerse = _verses[_currentVerseIndex];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 52,
                backgroundColor: colorScheme.primaryContainer,
                backgroundImage: const AssetImage('assets/pictures/profile.jpg'),
              ),
              const SizedBox(height: 16),
              Text(
                'Developer MyClock',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Card(
          elevation: 0,
          color: colorScheme.primaryContainer.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.25),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  Icons.format_quote_rounded,
                  size: 32,
                  color: colorScheme.primary,
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Column(
                    key: ValueKey(_currentVerseIndex),
                    children: [
                      Text(
                        currentVerse['text']!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        currentVerse['ref']!,
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              icon: Icon(Icons.link, color: colorScheme.primary),
              label: Text(
                'LinkedIn',
                style: TextStyle(color: colorScheme.primary),
              ),
              onPressed: () => launchUrl(
                Uri.parse(
                  'https://linkedin.com/in/frendy-rikal-gerung-bb450b38a/',
                ),
                mode: LaunchMode.externalApplication,
              ),
            ),
            const SizedBox(width: 16),
            TextButton.icon(
              icon: Icon(Icons.email_outlined, color: colorScheme.primary),
              label: Text(
                'Email',
                style: TextStyle(color: colorScheme.primary),
              ),
              onPressed: () => launchUrl(
                Uri.parse('mailto:frendyrikalgerung@gmail.com'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
