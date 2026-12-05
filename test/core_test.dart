import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_tts_web/core/utils/text.dart';
import 'package:my_tts_web/data/audio/wav.dart';
import 'package:my_tts_web/data/models/tts_models.dart';
import 'package:my_tts_web/data/services/provider_registry.dart';

void main() {
  group('wav', () {
    test('wraps PCM with a valid RIFF header', () {
      final pcm = Uint8List.fromList(List.filled(96, 0));
      final wav = pcm16ToWav(pcm, sampleRate: 24000);

      expect(wav.length, 44 + pcm.length);
      expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
      expect(String.fromCharCodes(wav.sublist(36, 40)), 'data');

      final view = ByteData.sublistView(wav);
      expect(view.getUint32(4, Endian.little), 36 + pcm.length);
      expect(view.getUint32(24, Endian.little), 24000);
      expect(view.getUint16(22, Endian.little), 1);
      expect(view.getUint32(40, Endian.little), pcm.length);
    });

    test('reads the sample rate from a PCM mime type', () {
      expect(sampleRateFromMime('audio/L16;codec=pcm;rate=24000'), 24000);
      expect(sampleRateFromMime('audio/L16;codec=pcm;rate=16000'), 16000);
      expect(sampleRateFromMime(null), 24000);
    });
  });

  group('text', () {
    test('strips SRT indexes and timestamps', () {
      const srt =
          '1\n00:00:01,000 --> 00:00:03,000\nမင်္ဂလာပါ\n\n'
          '2\n00:00:03,500 --> 00:00:05,000\nဘယ်လိုနေလဲ\n';
      expect(subtitlesToPlain(srt), 'မင်္ဂလာပါ ဘယ်လိုနေလဲ');
    });

    test('counts words and runes', () {
      expect(countWords(''), 0);
      expect(countWords('  one   two  '), 2);
      expect(countRunes('မြန်မာ'), 6);
    });
  });

  group('registry', () {
    test('ships five built-in providers', () {
      expect(ProviderRegistry.builtIn.length, 5);
    });

    test('gemini exposes the 30 prebuilt voices', () {
      final gemini = ProviderRegistry.builtIn.first;
      expect(gemini.voices.length, 30);
      expect(gemini.voices.map((v) => v.id).toSet().length, 30);
      expect(gemini.nativeFormat.ext, 'wav');
    });

    test('lookup resolves built-in ids', () {
      expect(ProviderRegistry.byId('missing', const []), isNull);
      expect(ProviderRegistry.byId('ai-studio', const [])?.name, contains('AI Studio'));
      expect(ProviderRegistry.byId('edge', const [])?.kind.isOffline, isTrue);
    });

    test('picker hides the offline engines', () {
      final pickable = ProviderRegistry.pickable(const []);
      expect(pickable.map((p) => p.id).toList(), ['ai-studio', 'gemini', 'elevenlabs']);
      expect(pickable.any((p) => p.kind.isOffline), isFalse);
    });

    test('every listed speaker can speak Burmese', () {
      for (final provider in ProviderRegistry.builtIn) {
        for (final voice in provider.voices) {
          expect(voice.myanmar, isTrue, reason: '${provider.id}/${voice.id}');
          expect(voice.locale.startsWith('my'), isTrue, reason: '${provider.id}/${voice.id}');
        }
      }
    });

    test('edge lists Burmese voices only', () {
      final edge = ProviderRegistry.byId('edge', const [])!;
      expect(edge.voices.map((v) => v.id).toList(), ['my-MM-NilarNeural', 'my-MM-ThihaNeural']);
      expect(edge.requiresKey, isFalse);
    });
  });
}
