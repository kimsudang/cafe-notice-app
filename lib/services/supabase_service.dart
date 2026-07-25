import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

SupabaseClient get supabase => Supabase.instance.client;

Future<void> initSupabase() async {
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
}

/// Calls the existing `tts` Supabase Edge Function (Google Cloud TTS proxy)
/// and returns the synthesized audio as MP3 bytes.
Future<Uint8List> synthesizeSpeech({
  required String text,
  required String voiceName,
}) async {
  final anonKey = dotenv.env['SUPABASE_ANON_KEY']!;
  final url = Uri.parse('${dotenv.env['SUPABASE_URL']}/functions/v1/tts');

  final res = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'apikey': anonKey,
      'Authorization': 'Bearer $anonKey',
    },
    body: jsonEncode({'text': text, 'voiceName': voiceName}),
  );

  if (res.statusCode != 200) {
    throw Exception('TTS 요청 실패 (${res.statusCode})');
  }

  return res.bodyBytes;
}
