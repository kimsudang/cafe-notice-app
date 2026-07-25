import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants.dart';
import '../services/preset_repository.dart';
import '../services/tts_controller.dart';

const _amber = Color(0xFFF59E0B);
const _border = Color(0xFFE5E7EB);
const _textDark = Color(0xFF1F2937);

class InstantTab extends StatefulWidget {
  final TtsController tts;
  final PresetRepository presets;
  final void Function(String text) onAddRecent;

  const InstantTab({
    super.key,
    required this.tts,
    required this.presets,
    required this.onAddRecent,
  });

  @override
  State<InstantTab> createState() => _InstantTabState();
}

class _InstantTabState extends State<InstantTab> {
  int _templateIndex = 0;
  final _templateVarController = TextEditingController();
  final _freeTextController = TextEditingController();

  @override
  void dispose() {
    _templateVarController.dispose();
    _freeTextController.dispose();
    super.dispose();
  }

  void _playCustom(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    widget.onAddRecent(trimmed);
    widget.tts.speak(trimmed).catchError((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('재생에 실패했습니다. 잠시 후 다시 시도해주세요.')),
      );
    });
  }

  void _playPreset(String message) => _playCustom(message);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.tts, widget.presets]),
      builder: (context, _) {
        final isSpeaking = widget.tts.isSpeaking;
        final presetMessages = widget.presets.presetMessages.take(4).toList();
        final template = kTemplates[_templateIndex];
        final previewText = _templateVarController.text.isEmpty
            ? template.template
            : template.build(_templateVarController.text);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('기본 문장'),
              const SizedBox(height: 8),
              if (widget.presets.loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (presetMessages.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      '등록된 문구가 없습니다.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (final msg in presetMessages)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _PresetButton(
                          message: msg,
                          disabled: isSpeaking,
                          onTap: () => _playPreset(msg),
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              const _SectionTitle('템플릿 문장'),
              const SizedBox(height: 8),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: _templateIndex,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      items: [
                        for (var i = 0; i < kTemplates.length; i++)
                          DropdownMenuItem(
                            value: i,
                            child: Text(kTemplates[i].label),
                          ),
                      ],
                      onChanged: (i) {
                        if (i == null) return;
                        setState(() {
                          _templateIndex = i;
                          _templateVarController.clear();
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _templateVarController,
                      keyboardType:
                          template.inputType == TemplateInputType.number
                          ? TextInputType.number
                          : TextInputType.text,
                      inputFormatters:
                          template.inputType == TemplateInputType.number
                          ? [FilteringTextInputFormatter.digitsOnly]
                          : [FilteringTextInputFormatter.deny(RegExp(r'\d'))],
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: template.inputType == TemplateInputType.number
                            ? '번호 입력'
                            : '음료명 입력',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    Text(previewText, style: const TextStyle(color: Colors.grey)),
                    const SizedBox(height: 12),
                    _PlayButton(
                      enabled:
                          !isSpeaking && _templateVarController.text.trim().isNotEmpty,
                      onPressed: () => _playCustom(previewText),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('직접 입력'),
              const SizedBox(height: 8),
              _Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _freeTextController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        hintText: '재생할 문장을 입력하세요.',
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _PlayButton(
                      enabled:
                          !isSpeaking && _freeTextController.text.trim().isNotEmpty,
                      onPressed: () => _playCustom(_freeTextController.text),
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

class _PresetButton extends StatelessWidget {
  final String message;
  final bool disabled;
  final VoidCallback onTap;

  const _PresetButton({
    required this.message,
    required this.disabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: disabled ? null : onTap,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          backgroundColor: Colors.white,
          side: const BorderSide(color: _border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(
          message,
          style: const TextStyle(color: _textDark, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onPressed;

  const _PlayButton({required this.enabled, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: enabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: _amber,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: const Text('재생', style: TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}
