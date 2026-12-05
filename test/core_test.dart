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
    test('ships six built-in providers', () {
      expect(ProviderRegistry.builtIn.length, 6);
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
      expect(pickable.map((p) => p.id).toList(), ['ai-studio', 'gemini', 'elevenlabs', 'azure']);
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

    test('gemini voices are split 15 female / 15 male', () {
      for (final id in ['ai-studio', 'gemini']) {
        final spec = ProviderRegistry.byId(id, const [])!;
        final female = spec.voices.where((v) => v.gender == 'female').length;
        final male = spec.voices.where((v) => v.gender == 'male').length;
        expect(female, 15, reason: id);
        expect(male, 15, reason: id);
        expect(spec.voices.any((v) => v.gender == 'neutral'), isFalse, reason: id);
      }
    });

    test('gemini gender table matches the docs', () {
      final spec = ProviderRegistry.byId('gemini', const [])!;
      String gender(String name) => spec.voices.firstWhere((v) => v.id == name).gender;
      expect(gender('Gacrux'), 'female');
      expect(gender('Sadachbia'), 'female');
      expect(gender('Sulafat'), 'female');
      expect(gender('Kore'), 'female');
      expect(gender('Puck'), 'male');
      expect(gender('Charon'), 'male');
    });

    test('gemini points at a live TTS model', () {
      for (final id in ['ai-studio', 'gemini']) {
        final spec = ProviderRegistry.byId(id, const [])!;
        expect(spec.defaultModel, 'gemini-3.8-flash-tts', reason: id);
        expect(spec.models, contains('gemini-3.8-flash-tts'));
      }
    });

    test('elevenlabs defaults to a Burmese-capable model', () {
      final spec = ProviderRegistry.byId('elevenlabs', const [])!;
      expect(spec.defaultModel, 'eleven_v3');
      expect(spec.models.first, 'eleven_v3');
    });

    test('every provider states its Burmese coverage', () {
      for (final provider in ProviderRegistry.builtIn) {
        expect(provider.burmeseNote, isNotEmpty, reason: provider.id);
      }
    });

    test('azure exposes the native Nilar and Thiha voices', () {
      final azure = ProviderRegistry.byId('azure', const [])!;
      expect(azure.voices.map((v) => v.id).toList(), ['my-MM-NilarNeural', 'my-MM-ThihaNeural']);
      expect(azure.voices.first.gender, 'female');
      expect(azure.voices.last.gender, 'male');
      expect(azure.requiresKey, isTrue);
      expect(azure.baseUrl, contains('tts.speech.microsoft.com'));
    });

    test('edge lists Burmese voices only', () {
      final edge = ProviderRegistry.byId('edge', const [])!;
      expect(edge.voices.map((v) => v.id).toList(), ['my-MM']);
      expect(edge.requiresKey, isFalse);
    });
  });
}
