import 'package:flutter/material.dart';

import '../services/tts_controller.dart';

const _border = Color(0xFFE5E7EB);

class RecentTab extends StatelessWidget {
  final List<String> recentLog;
  final TtsController tts;
  final void Function(String text) onAddRecent;

  const RecentTab({
    super.key,
    required this.recentLog,
    required this.tts,
    required this.onAddRecent,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tts,
      builder: (context, _) {
        if (recentLog.isEmpty) {
          return const Center(
            child: Text(
              '아직 재생 기록이 없습니다.',
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: recentLog.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final message = recentLog[i];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      message,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF374151)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: tts.isSpeaking
                        ? null
                        : () {
                            onAddRecent(message);
                            tts.speak(message).catchError((_) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('재생에 실패했습니다.')),
                              );
                            });
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF3F4F6),
                      foregroundColor: const Color(0xFF374151),
                      elevation: 0,
                    ),
                    child: const Text('재생'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
