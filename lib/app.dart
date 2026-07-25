import 'package:flutter/material.dart';

import 'screens/instant_tab.dart';
import 'screens/recent_tab.dart';
import 'screens/schedule_tab.dart';
import 'screens/settings_tab.dart';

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

class _TabSpec {
  final String label;
  final IconData icon;
  final Widget page;

  const _TabSpec(this.label, this.icon, this.page);
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    _TabSpec('즉시 재생', Icons.play_arrow_rounded, InstantTab()),
    _TabSpec('최근 재생', Icons.history_rounded, RecentTab()),
    _TabSpec('자동 재생', Icons.schedule_rounded, ScheduleTab()),
    _TabSpec('설정', Icons.settings_rounded, SettingsTab()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('안내방송')),
      body: _tabs[_index].page,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final t in _tabs)
            NavigationDestination(icon: Icon(t.icon), label: t.label),
        ],
      ),
    );
  }
}
