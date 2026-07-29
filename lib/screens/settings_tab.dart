import 'package:flutter/material.dart';

import '../constants.dart';
import '../services/preset_repository.dart';
import '../services/tts_controller.dart';
import '../widgets/load_error.dart';

const _amber = Color(0xFFF59E0B);
const _border = Color(0xFFE5E7EB);

class SettingsTab extends StatefulWidget {
  final TtsController tts;
  final PresetRepository presets;

  const SettingsTab({super.key, required this.tts, required this.presets});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final _newPhraseController = TextEditingController();

  @override
  void dispose() {
    _newPhraseController.dispose();
    super.dispose();
  }

  Future<void> _handleAdd() async {
    final trimmed = _newPhraseController.text.trim();
    if (trimmed.isEmpty) return;
    try {
      await widget.presets.addPreset(trimmed);
      _newPhraseController.clear();
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('문구 추가에 실패했습니다.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.tts, widget.presets]),
      builder: (context, _) {
        final items = widget.presets.presetItems;
        final settings = widget.tts.settings;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SectionTitle('기본 문구 관리'),
              const SizedBox(height: 8),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (items.length < kMaxPresetMessages)
                      Row(
                        children: [
                          // 조합 중 setState로 필드를 다시 만들면 한글 입력이 끊긴다.
                          Expanded(
                            child: TextField(
                              controller: _newPhraseController,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                hintText: '새 문구를 입력하세요',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                              onSubmitted: (_) => _handleAdd(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ValueListenableBuilder(
                            valueListenable: _newPhraseController,
                            builder: (context, value, _) => ElevatedButton(
                              onPressed: value.text.trim().isEmpty
                                  ? null
                                  : _handleAdd,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _amber,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                              ),
                              child: const Text('추가'),
                            ),
                          ),
                        ],
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '최대 문장의 개수는 $kMaxPresetMessages개입니다. '
                          '추가 등록을 원하면 기존 항목을 삭제하고 등록하세요.',
                          style: TextStyle(color: Color(0xFFB45309)),
                        ),
                      ),
                    const SizedBox(height: 12),
                    if (widget.presets.loading)
                      const Center(child: CircularProgressIndicator())
                    else if (widget.presets.loadFailed)
                      LoadError(
                        message: '문구를 불러오지 못했습니다.\n네트워크 연결을 확인해주세요.',
                        onRetry: widget.presets.load,
                      )
                    else if (items.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '등록된 문구가 없습니다.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        buildDefaultDragHandles: false,
                        itemCount: items.length,
                        onReorderItem: (oldIndex, newIndex) {
                          final ids = items.map((i) => i.id).toList();
                          final moved = ids.removeAt(oldIndex);
                          ids.insert(newIndex, moved);
                          widget.presets.reorderPresets(ids);
                        },
                        itemBuilder: (context, i) {
                          final item = items[i];
                          return Container(
                            key: ValueKey(item.id),
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                ReorderableDragStartListener(
                                  index: i,
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Icon(
                                      Icons.drag_indicator,
                                      color: Color(0xFF9CA3AF),
                                      size: 20,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    item.message,
                                    style: const TextStyle(
                                      color: Color(0xFF1F2937),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      widget.presets.deletePreset(i),
                                  icon: const Icon(Icons.close, size: 20),
                                  color: const Color(0xFF9CA3AF),
                                  tooltip: '삭제',
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('음성 설정'),
              const SizedBox(height: 8),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _FieldLabel('목소리'),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: settings.voiceName,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: [
                        for (final v in kGoogleTtsVoices)
                          DropdownMenuItem(value: v.name, child: Text(v.label)),
                      ],
                      onChanged: (v) {
                        if (v == null) return;
                        widget.tts.updateSettings((s) => s.copyWith(voiceName: v));
                      },
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel('속도 (${settings.rate.toStringAsFixed(1)}x)'),
                    Slider(
                      value: settings.rate,
                      min: 0.5,
                      max: 2,
                      divisions: 15,
                      activeColor: _amber,
                      onChanged: (v) =>
                          widget.tts.updateSettings((s) => s.copyWith(rate: v)),
                    ),
                    _FieldLabel('볼륨 (${(settings.volume * 100).round()}%)'),
                    Slider(
                      value: settings.volume,
                      divisions: 20,
                      activeColor: _amber,
                      onChanged: (v) => widget.tts.updateSettings(
                        (s) => s.copyWith(volume: v),
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: widget.tts.isSpeaking
                          ? null
                          : () => widget.tts
                                .speak('안녕하세요, 테스트 음성입니다.')
                                .catchError((_) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('재생에 실패했습니다.'),
                                    ),
                                  );
                                }),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: _border),
                      ),
                      child: const Text('테스트 재생'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('안내'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '방송이 나가는 동안 다른 앱에서 재생 중인 음악은 자동으로 소리가 줄어들고, '
                      '방송이 끝나면 원래 볼륨으로 돌아옵니다.',
                      style: TextStyle(color: Color(0xFF92400E)),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '자동 재생 스케줄은 앱이 화면에 켜져 있는 동안에만 동작합니다.',
                      style: TextStyle(color: Color(0xFF92400E)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF374151),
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

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }
}
