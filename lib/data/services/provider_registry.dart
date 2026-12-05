import '../models/tts_models.dart';

const _geminiFemale = ['Kore', 'Zephyr', 'Leda', 'Aoede', 'Callirrhoe', 'Autonoe', 'Despina', 'Erinome', 'Laomedeia', 'Achernar', 'Pulcherrima', 'Vindemiatrix', 'Sadachbia'];
const _geminiMale = ['Puck', 'Charon', 'Fenrir', 'Orus', 'Enceladus', 'Iapetus', 'Umbriel', 'Algieba', 'Algenib', 'Rasalgethi', 'Alnilam', 'Schedar', 'Gacrux', 'Achird', 'Zubenelgenubi', 'Sadaltager', 'Sulafat'];

abstract final class ProviderRegistry {
  /// Order matters: auto mode picks the first provider that has a key.
  static const autoOrder = ['ai-studio', 'gemini', 'elevenlabs'];

  static final List<TtsProviderSpec> builtIn = [
    TtsProviderSpec(
      id: 'ai-studio',
      name: 'AI Studio TTS',
      kind: ProviderKind.gemini,
      blurb: 'Google AI Studio key. Fast Gemini TTS; PCM is wrapped to WAV locally.',
      keyHint: 'AIza…',
      docsUrl: 'https://ai.google.dev/gemini-api/docs/speech-generation',
      models: const ['gemini-2.5-flash-preview-tts', 'gemini-2.5-pro-preview-tts'],
      defaultModel: 'gemini-2.5-flash-preview-tts',
      nativeFormat: AudioFormat.wav,
      supportsSpeed: false,
      voices: [
        for (final name in _geminiFemale) TtsVoice(id: name, label: name, gender: 'female'),
        for (final name in _geminiMale) TtsVoice(id: name, label: name, gender: 'male'),
      ],
    ),
    TtsProviderSpec(
      id: 'gemini',
      name: 'Gemini TTS',
      kind: ProviderKind.gemini,
      blurb: 'Gemini API key, Pro TTS model for higher fidelity Burmese.',
      keyHint: 'AIza…',
      docsUrl: 'https://ai.google.dev/gemini-api/docs/speech-generation',
      models: const ['gemini-2.5-pro-preview-tts', 'gemini-2.5-flash-preview-tts'],
      defaultModel: 'gemini-2.5-pro-preview-tts',
      nativeFormat: AudioFormat.wav,
      supportsSpeed: false,
      voices: [
        for (final name in _geminiFemale) TtsVoice(id: name, label: name, gender: 'female'),
        for (final name in _geminiMale) TtsVoice(id: name, label: name, gender: 'male'),
      ],
    ),
    TtsProviderSpec(
      id: 'elevenlabs',
      name: 'ElevenLabs',
      kind: ProviderKind.elevenLabs,
      blurb: 'Multilingual v2 covers Burmese. Voices load from your account.',
      keyHint: 'sk_…',
      docsUrl: 'https://elevenlabs.io/docs/api-reference/text-to-speech',
      models: const ['eleven_multilingual_v2', 'eleven_turbo_v2_5', 'eleven_v3'],
      defaultModel: 'eleven_multilingual_v2',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      voicesAreRemote: true,
      voices: const [
        TtsVoice(id: '21m00Tcm4TlvDq8ikWAM', label: 'Rachel', gender: 'female'),
        TtsVoice(id: 'pNInz6obpgDQGcFmaJgB', label: 'Adam', gender: 'male'),
        TtsVoice(id: 'ErXwobaYiN019PkySvjV', label: 'Antoni', gender: 'male'),
      ],
    ),
    TtsProviderSpec(
      id: 'edge',
      name: 'Edge TTS (offline)',
      kind: ProviderKind.edge,
      blurb: 'Microsoft neural voices. Burmese my-MM when the backend can reach it, English otherwise.',
      models: const [],
      defaultModel: '',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      requiresKey: false,
      hidden: true,
      voices: const [
        TtsVoice(id: 'my-MM-NilarNeural', label: 'Nilar · မြန်မာ', gender: 'female', locale: 'my-MM'),
        TtsVoice(id: 'my-MM-ThihaNeural', label: 'Thiha · မြန်မာ', gender: 'male', locale: 'my-MM'),
      ],
    ),
    TtsProviderSpec(
      id: 'facebook',
      name: 'Facebook MMS (offline)',
      kind: ProviderKind.facebook,
      blurb: 'Meta MMS TTS. Uses mya for Burmese and falls back to eng.',
      models: const [],
      defaultModel: '',
      nativeFormat: AudioFormat.wav,
      supportsSpeed: false,
      requiresKey: false,
      hidden: true,
      voices: const [
        TtsVoice(id: 'facebook/mms-tts-mya', label: 'MMS · မြန်မာ', gender: 'neutral', locale: 'my-MM'),
      ],
    ),
  ];

  /// Providers offered in the generator picker.
  static List<TtsProviderSpec> pickable(List<TtsProviderSpec> extra) => [
    for (final p in [...builtIn, ...extra])
      if (!p.hidden) p,
  ];

  static TtsProviderSpec? byId(String id, List<TtsProviderSpec> extra) {
    for (final p in [...builtIn, ...extra]) {
      if (p.id == id) return p;
    }
    return null;
  }

  static TtsProviderSpec byIdOrFirst(String id, List<TtsProviderSpec> extra) =>
      byId(id, extra) ?? builtIn.first;
}
