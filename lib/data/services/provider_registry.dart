import '../models/tts_models.dart';

// Genders follow the Gemini-TTS voice table in the Google Cloud docs
// (15 female / 15 male). Burmese is listed as a Preview language.
const _geminiFemale = ['Achernar', 'Aoede', 'Autonoe', 'Callirrhoe', 'Despina', 'Erinome', 'Gacrux', 'Kore', 'Laomedeia', 'Leda', 'Pulcherrima', 'Sadachbia', 'Sulafat', 'Vindemiatrix', 'Zephyr'];
const _geminiMale = ['Achird', 'Algenib', 'Algieba', 'Alnilam', 'Charon', 'Enceladus', 'Fenrir', 'Iapetus', 'Orus', 'Puck', 'Rasalgethi', 'Sadaltager', 'Schedar', 'Umbriel', 'Zubenelgenubi'];

abstract final class ProviderRegistry {
  /// Order matters: auto mode picks the first provider that has a key.
  static const autoOrder = ['ai-studio', 'gemini', 'elevenlabs', 'azure'];

  static final List<TtsProviderSpec> builtIn = [
    TtsProviderSpec(
      id: 'ai-studio',
      name: 'AI Studio TTS',
      kind: ProviderKind.gemini,
      blurb: 'Google AI Studio key. Burmese is a preview language; PCM is wrapped to WAV locally.',
      burmeseNote: 'Burmese · preview (my-MM)',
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
      blurb: 'Gemini API key, Pro TTS model. Burmese is a preview language.',
      burmeseNote: 'Burmese · preview (my-MM)',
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
      blurb: 'Use Eleven v3 for Burmese; multilingual v2 covers 29 languages without it.',
      burmeseNote: 'Burmese · needs Eleven v3',
      keyHint: 'sk_…',
      docsUrl: 'https://elevenlabs.io/docs/api-reference/text-to-speech',
      models: const ['eleven_v3', 'eleven_multilingual_v2', 'eleven_turbo_v2_5'],
      defaultModel: 'eleven_v3',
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
      id: 'azure',
      name: 'Azure Speech (Nilar & Thiha)',
      kind: ProviderKind.azure,
      blurb: 'The native my-MM voices: Nilar (female) and Thiha (male). Needs an Azure Speech key; set the region URL in Settings.',
      burmeseNote: 'Burmese · native (Nilar / Thiha)',
      keyHint: 'Azure Speech key',
      docsUrl: 'https://learn.microsoft.com/azure/ai-services/speech-service/',
      baseUrl: 'https://southeastasia.tts.speech.microsoft.com',
      models: const [],
      defaultModel: '',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      voices: const [
        TtsVoice(id: 'my-MM-NilarNeural', label: 'Nilar', gender: 'female', locale: 'my-MM'),
        TtsVoice(id: 'my-MM-ThihaNeural', label: 'Thiha', gender: 'male', locale: 'my-MM'),
      ],
    ),
    TtsProviderSpec(
      id: 'edge',
      name: 'Offline Burmese',
      kind: ProviderKind.edge,
      blurb: 'Keyless Burmese voice from the backend. One neutral speaker; use a provider key for male or female voices.',
      burmeseNote: 'Burmese · keyless (single voice)',
      models: const [],
      defaultModel: '',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      requiresKey: false,
      hidden: true,
      voices: const [
        TtsVoice(id: 'my-MM', label: 'Burmese · offline', gender: 'neutral', locale: 'my-MM'),
      ],
    ),
    TtsProviderSpec(
      id: 'facebook',
      name: 'Facebook MMS (offline)',
      kind: ProviderKind.facebook,
      blurb: 'Meta MMS TTS, native Burmese (mya). Needs HF_TOKEN on the Worker.',
      burmeseNote: 'Burmese · native (mya)',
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
