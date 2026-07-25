import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../types.dart';
import 'supabase_service.dart';

/// Mirrors the web app's useTTS hook: fetches mp3 bytes from the Supabase
/// `tts` Edge Function and plays them back.
class TtsController extends ChangeNotifier {
  TTSSettings settings = const TTSSettings(
    voiceName: 'ko-KR-Neural2-A',
    rate: 1,
    volume: 1,
  );
  bool isSpeaking = false;

  final AudioPlayer _player = AudioPlayer();

  TtsController() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && isSpeaking) {
        isSpeaking = false;
        notifyListeners();
      }
    });
  }

  Future<void> speak(String text) async {
    await _player.stop();
    isSpeaking = true;
    notifyListeners();

    try {
      final bytes = await synthesizeSpeech(
        text: text,
        voiceName: settings.voiceName,
      );
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/tts_${DateTime.now().microsecondsSinceEpoch}.mp3',
      );
      await file.writeAsBytes(bytes, flush: true);

      await _player.setFilePath(file.path);
      await _player.setSpeed(settings.rate);
      await _player.setVolume(settings.volume);
      unawaited(_player.play());
    } catch (e) {
      isSpeaking = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> stop() async {
    await _player.stop();
    isSpeaking = false;
    notifyListeners();
  }

  void updateSettings(TTSSettings Function(TTSSettings current) update) {
    settings = update(settings);
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
