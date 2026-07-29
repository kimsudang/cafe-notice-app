import 'package:flutter/foundation.dart';

import '../constants.dart';
import '../types.dart';
import 'supabase_service.dart';

class _PresetRow {
  final String id;
  final String message;
  final int sortOrder;

  const _PresetRow({
    required this.id,
    required this.message,
    required this.sortOrder,
  });

  factory _PresetRow.fromMap(Map<String, dynamic> map) => _PresetRow(
    id: map['id'] as String,
    message: map['message'] as String,
    sortOrder: map['sort_order'] as int,
  );
}

/// Mirrors the web app's usePresetMessages hook, backed by the shared
/// `preset_messages` Supabase table (seeded from [kPresetMessages] on first run).
class PresetRepository extends ChangeNotifier {
  List<_PresetRow> _rows = [];
  bool loading = true;
  bool loadFailed = false;

  List<String> get presetMessages => _rows.map((r) => r.message).toList();

  List<PresetItem> get presetItems =>
      _rows.map((r) => PresetItem(id: r.id, message: r.message)).toList();

  Future<void> load() async {
    loading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final data = await supabase
          .from('preset_messages')
          .select('id, message, sort_order')
          .order('sort_order', ascending: true);
      var rows = (data as List)
          .map((e) => _PresetRow.fromMap(e as Map<String, dynamic>))
          .toList();

      if (rows.isEmpty) {
        final toInsert = [
          for (var i = 0; i < kPresetMessages.length; i++)
            {'message': kPresetMessages[i], 'sort_order': i + 1},
        ];
        final inserted = await supabase
            .from('preset_messages')
            .insert(toInsert)
            .select('id, message, sort_order')
            .order('sort_order', ascending: true);
        rows = (inserted as List)
            .map((e) => _PresetRow.fromMap(e as Map<String, dynamic>))
            .toList();
      }

      _rows = rows;
    } catch (e) {
      debugPrint('PresetRepository.load failed: $e');
      loadFailed = true;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> addPreset(String text) async {
    final nextOrder = _rows.isEmpty
        ? 1
        : _rows.map((r) => r.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    final data = await supabase
        .from('preset_messages')
        .insert({'message': text, 'sort_order': nextOrder})
        .select('id, message, sort_order')
        .single();
    _rows = [..._rows, _PresetRow.fromMap(data)];
    notifyListeners();
  }

  Future<void> deletePreset(int index) async {
    final row = _rows[index];
    await supabase.from('preset_messages').delete().eq('id', row.id);
    _rows = [..._rows]..removeAt(index);
    notifyListeners();
  }

  Future<void> reorderPresets(List<String> orderedIds) async {
    final reordered = [
      for (var i = 0; i < orderedIds.length; i++)
        _PresetRow(
          id: orderedIds[i],
          message: _rows.firstWhere((r) => r.id == orderedIds[i]).message,
          sortOrder: i + 1,
        ),
    ];
    _rows = reordered;
    notifyListeners();
    await supabase
        .from('preset_messages')
        .upsert([
          for (final r in reordered) {'id': r.id, 'sort_order': r.sortOrder},
        ]);
  }
}
