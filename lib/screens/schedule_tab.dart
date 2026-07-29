import 'package:flutter/material.dart';

import '../constants.dart';
import '../services/preset_repository.dart';
import '../services/schedule_repository.dart';
import '../types.dart';
import '../widgets/load_error.dart';

const _amber = Color(0xFFF59E0B);
const _border = Color(0xFFE5E7EB);

class ScheduleTab extends StatefulWidget {
  final ScheduleRepository schedules;
  final PresetRepository presets;

  const ScheduleTab({super.key, required this.schedules, required this.presets});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  bool _showForm = false;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  String? _selectedPreset;
  final _customMessageController = TextEditingController();
  List<Day> _days = [...kAllDays];

  @override
  void dispose() {
    _customMessageController.dispose();
    super.dispose();
  }

  String get _message =>
      _selectedPreset ?? _customMessageController.text.trim();

  void _resetForm() {
    setState(() {
      _time = const TimeOfDay(hour: 9, minute: 0);
      _selectedPreset = widget.presets.presetMessages.isNotEmpty
          ? widget.presets.presetMessages.first
          : null;
      _customMessageController.clear();
      _days = [...kAllDays];
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _handleAdd() async {
    if (_message.isEmpty || _days.isEmpty) return;
    final hhmm =
        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    try {
      await widget.schedules.addSchedule(
        time: hhmm,
        message: _message,
        days: _days,
        enabled: true,
      );
      if (!mounted) return;
      setState(() => _showForm = false);
      _resetForm();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('스케줄 저장에 실패했습니다.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.schedules, widget.presets]),
      builder: (context, _) {
        final repo = widget.schedules;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '자동 재생 스케줄',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (!_showForm) _resetForm();
                      setState(() => _showForm = !_showForm);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _amber,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_showForm ? '취소' : '+ 추가'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_showForm) ...[
                _buildForm(),
                const SizedBox(height: 16),
              ],
              if (repo.loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (repo.loadFailed)
                LoadError(
                  message: '스케줄을 불러오지 못했습니다.\n네트워크 연결을 확인해주세요.',
                  onRetry: repo.load,
                )
              else if (repo.schedules.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(
                    child: Text(
                      '등록된 스케줄이 없습니다.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                for (final s in repo.schedules)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _ScheduleCard(
                      schedule: s,
                      onToggle: (v) => repo.updateSchedule(s.id, enabled: v),
                      onDelete: () => repo.deleteSchedule(s.id),
                    ),
                  ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '자동 재생은 앱이 화면에 켜져 있는 동안에만 동작합니다. '
                  '영업 중에는 앱을 종료하지 말고 화면을 켜 두세요.',
                  style: TextStyle(color: Color(0xFF92400E)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildForm() {
    final presetMessages = widget.presets.presetMessages;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _FieldLabel('재생 시간'),
          const SizedBox(height: 4),
          OutlinedButton(
            onPressed: _pickTime,
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              side: const BorderSide(color: _border),
            ),
            child: Text(
              '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
            ),
          ),
          const SizedBox(height: 16),
          const _FieldLabel('재생 문장'),
          const SizedBox(height: 4),
          DropdownButtonFormField<String?>(
            initialValue: _selectedPreset,
            isExpanded: true,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            items: [
              for (final m in presetMessages)
                DropdownMenuItem(
                  value: m,
                  child: Text(m, overflow: TextOverflow.ellipsis),
                ),
              const DropdownMenuItem(value: null, child: Text('직접 입력...')),
            ],
            onChanged: (v) => setState(() => _selectedPreset = v),
          ),
          if (_selectedPreset == null) ...[
            const SizedBox(height: 8),
            // 조합 중 setState로 필드를 다시 만들면 한글 입력이 끊긴다.
            TextField(
              controller: _customMessageController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '재생할 문장 입력',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const _FieldLabel('반복 요일'),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final day in kAllDays)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: _DayChip(
                      label: kDayLabels[day]!,
                      selected: _days.contains(day),
                      onTap: () => setState(() {
                        _days = _days.contains(day)
                            ? (_days.where((d) => d != day).toList())
                            : [..._days, day];
                      }),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _customMessageController,
            builder: (context, _, _) => ElevatedButton(
              onPressed: (_message.isEmpty || _days.isEmpty)
                  ? null
                  : _handleAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: _amber,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text(
                '스케줄 저장',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF6B7280),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _amber : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final Schedule schedule;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _ScheduleCard({
    required this.schedule,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                schedule.time,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              Row(
                children: [
                  Switch(
                    value: schedule.enabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: _amber,
                    onChanged: onToggle,
                  ),
                  TextButton(
                    onPressed: onDelete,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF9CA3AF),
                    ),
                    child: const Text('삭제'),
                  ),
                ],
              ),
            ],
          ),
          Text(
            schedule.message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF4B5563)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final day in kAllDays)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: schedule.days.contains(day)
                          ? const Color(0xFFFEF3C7)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      kDayLabels[day]!,
                      style: TextStyle(
                        fontSize: 12,
                        color: schedule.days.contains(day)
                            ? const Color(0xFFB45309)
                            : const Color(0xFFD1D5DB),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
