import 'dart:async';

import 'package:flutter/foundation.dart';

import '../types.dart';
import 'supabase_service.dart';

/// Mirrors the web app's useScheduler hook: keeps the `schedules` table in sync
/// and fires announcements while the app is in the foreground.
///
/// Announcements only play while the app is running — if Android suspends the
/// app (screen off, task swiped away), the timer stops with it.
class ScheduleRepository extends ChangeNotifier {
  final Future<void> Function(String text) speak;

  List<Schedule> schedules = [];
  bool loading = true;
  bool loadFailed = false;

  Timer? _timer;
  final Set<String> _spokenThisMinute = {};
  String _lastMinute = '';

  ScheduleRepository({required this.speak});

  Future<void> load() async {
    loading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final data = await supabase
          .from('schedules')
          .select('id, time, message, days, enabled')
          .order('created_at', ascending: true);
      schedules = (data as List)
          .map((e) => Schedule.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('ScheduleRepository.load failed: $e');
      loadFailed = true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    final hhmm =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final today = kAllDays[now.weekday - 1];

    if (hhmm != _lastMinute) {
      _lastMinute = hhmm;
      _spokenThisMinute.clear();
    }

    for (final s in schedules) {
      if (!s.enabled) continue;
      if (s.time != hhmm) continue;
      if (!s.days.contains(today)) continue;
      if (_spokenThisMinute.contains(s.id)) continue;
      _spokenThisMinute.add(s.id);
      speak(s.message).catchError((Object e) {
        debugPrint('Scheduled announcement failed: $e');
      });
    }
  }

  Future<void> addSchedule({
    required String time,
    required String message,
    required List<Day> days,
    required bool enabled,
  }) async {
    final data = await supabase
        .from('schedules')
        .insert({
          'time': time,
          'message': message,
          'days': days.map((d) => d.code).toList(),
          'enabled': enabled,
        })
        .select('id, time, message, days, enabled')
        .single();
    schedules = [...schedules, Schedule.fromMap(data)];
    notifyListeners();
  }

  Future<void> updateSchedule(
    String id, {
    String? time,
    String? message,
    List<Day>? days,
    bool? enabled,
  }) async {
    final updates = <String, dynamic>{
      'time': ?time,
      'message': ?message,
      if (days != null) 'days': days.map((d) => d.code).toList(),
      'enabled': ?enabled,
      'update_at': DateTime.now().toIso8601String(),
    };
    await supabase.from('schedules').update(updates).eq('id', id);
    schedules = [
      for (final s in schedules)
        if (s.id == id)
          s.copyWith(
            time: time,
            message: message,
            days: days,
            enabled: enabled,
          )
        else
          s,
    ];
    notifyListeners();
  }

  Future<void> deleteSchedule(String id) async {
    await supabase.from('schedules').delete().eq('id', id);
    schedules = schedules.where((s) => s.id != id).toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
