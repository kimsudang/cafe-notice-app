import 'package:flutter/material.dart';

import 'screens/instant_tab.dart';
import 'screens/recent_tab.dart';
import 'screens/schedule_tab.dart';
import 'screens/settings_tab.dart';
import 'services/preset_repository.dart';
import 'services/schedule_repository.dart';
import 'services/tts_controller.dart';

const _amber = Color(0xFFF59E0B);

class CafeNoticeApp extends StatelessWidget {
  const CafeNoticeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '안내방송',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _amber,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
        appBarTheme: const AppBarTheme(
          backgroundColor: _amber,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  final TtsController _tts = TtsController();
  final PresetRepository _presets = PresetRepository();
  late final ScheduleRepository _schedules = ScheduleRepository(
    speak: _tts.speak,
  );
  List<String> _recentLog = [];

  @override
  void initState() {
    super.initState();
    _tts.configureAudioSession();
    _presets.load();
    _schedules.load();
    _schedules.startTimer();
  }

  @override
  void dispose() {
    _tts.dispose();
    _presets.dispose();
    _schedules.dispose();
    super.dispose();
  }

  void _addToRecent(String text) {
    setState(() {
      _recentLog = [text, ..._recentLog.where((m) => m != text)]
          .take(5)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      (label: '즉시 재생', icon: Icons.play_arrow_rounded),
      (label: '최근 재생', icon: Icons.history_rounded),
      (label: '자동 재생', icon: Icons.schedule_rounded),
      (label: '설정', icon: Icons.settings_rounded),
    ];
    final pages = [
      InstantTab(tts: _tts, presets: _presets, onAddRecent: _addToRecent),
      RecentTab(recentLog: _recentLog, tts: _tts, onAddRecent: _addToRecent),
      ScheduleTab(schedules: _schedules, presets: _presets),
      SettingsTab(tts: _tts, presets: _presets),
    ];

    return ListenableBuilder(
      listenable: _tts,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('안내방송'),
            actions: [
              if (_tts.isSpeaking)
                TextButton(
                  onPressed: _tts.stop,
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('정지'),
                ),
            ],
          ),
          body: Stack(
            children: [
              pages[_index],
              if (_tts.isSpeaking)
                Positioned(
                  bottom: 16,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _amber,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 8),
                        ],
                      ),
                      child: const Text(
                        '🔊 재생 중...',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              for (final t in tabs)
                NavigationDestination(icon: Icon(t.icon), label: t.label),
            ],
          ),
        );
      },
    );
  }
}
