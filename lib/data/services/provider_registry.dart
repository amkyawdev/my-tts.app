import '../models/tts_models.dart';

const _geminiFemale = ['Zephyr', 'Kore', 'Leda', 'Aoede', 'Callirrhoe', 'Autonoe', 'Despina', 'Erinome', 'Laomedeia', 'Achernar', 'Pulcherrima', 'Vindemiatrix', 'Sadachbia'];
const _geminiMale = ['Puck', 'Charon', 'Fenrir', 'Orus', 'Enceladus', 'Iapetus', 'Umbriel', 'Algieba', 'Algenib', 'Rasalgethi', 'Alnilam', 'Schedar', 'Gacrux', 'Achird', 'Zubenelgenubi', 'Sadaltager', 'Sulafat'];

abstract final class ProviderRegistry {
  static final List<TtsProviderSpec> builtIn = [
    TtsProviderSpec(
      id: 'gemini',
      name: 'AI Studio · Gemini TTS',
      kind: ProviderKind.gemini,
      blurb: 'Google AI Studio key. Returns 24 kHz PCM, wrapped to WAV locally.',
      keyHint: 'AIza…',
      docsUrl: 'https://ai.google.dev/gemini-api/docs/speech-generation',
      models: const ['gemini-2.5-flash-preview-tts', 'gemini-2.5-pro-preview-tts'],
      defaultModel: 'gemini-2.5-flash-preview-tts',
      nativeFormat: AudioFormat.wav,
      supportsSpeed: false,
      voices: [
        for (final name in _geminiFemale)
          TtsVoice(id: name, label: name, gender: 'female'),
        for (final name in _geminiMale)
          TtsVoice(id: name, label: name, gender: 'male'),
      ],
    ),
    TtsProviderSpec(
      id: 'burme',
      name: 'Burme backend',
      kind: ProviderKind.burme,
      blurb: 'No key needed. Uses the project Cloudflare Worker at tts.burme.workers.dev.',
      keyHint: '',
      docsUrl: 'https://tts.burme.workers.dev/health',
      baseUrl: 'https://tts.burme.workers.dev',
      models: const [],
      defaultModel: '',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      requiresKey: false,
      voices: const [
        TtsVoice(id: '21m00Tcm4TlvDq8ikWAM', label: 'Rachel', gender: 'female'),
        TtsVoice(id: 'pNInz6obpgDQGcFmaJgB', label: 'Adam', gender: 'male'),
        TtsVoice(id: 'ErXwobaYiN019PkySvjV', label: 'Antoni', gender: 'male'),
      ],
    ),
    TtsProviderSpec(
      id: 'elevenlabs',
      name: 'ElevenLabs',
      kind: ProviderKind.elevenLabs,
      blurb: 'Multilingual v2 covers Burmese. Voices are loaded from your account.',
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
      id: 'google-cloud',
      name: 'Google Cloud TTS',
      kind: ProviderKind.googleCloud,
      blurb: 'my-MM Standard and WaveNet voices. Most predictable Burmese output.',
      keyHint: 'AIza…',
      docsUrl: 'https://cloud.google.com/text-to-speech/docs/list-voices-and-types',
      models: const [],
      defaultModel: '',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      voices: const [
        TtsVoice(id: 'my-MM-Standard-A', label: 'Standard A', gender: 'female'),
        TtsVoice(id: 'my-MM-Standard-B', label: 'Standard B', gender: 'male'),
        TtsVoice(id: 'my-MM-Wavenet-A', label: 'WaveNet A', gender: 'female'),
      ],
    ),
    TtsProviderSpec(
      id: 'openai-compatible',
      name: 'OpenAI-compatible',
      kind: ProviderKind.openAiCompatible,
      blurb: 'Any /audio/speech endpoint: OpenAI, Groq, self-hosted gateways.',
      keyHint: 'sk-…',
      docsUrl: 'https://platform.openai.com/docs/api-reference/audio/createSpeech',
      baseUrl: 'https://api.openai.com/v1',
      models: const ['tts-1', 'tts-1-hd', 'gpt-4o-mini-tts'],
      defaultModel: 'tts-1',
      nativeFormat: AudioFormat.mp3,
      supportsSpeed: true,
      voices: const [
        TtsVoice(id: 'alloy', label: 'Alloy', gender: 'neutral'),
        TtsVoice(id: 'echo', label: 'Echo', gender: 'male'),
        TtsVoice(id: 'fable', label: 'Fable', gender: 'neutral'),
        TtsVoice(id: 'onyx', label: 'Onyx', gender: 'male'),
        TtsVoice(id: 'nova', label: 'Nova', gender: 'female'),
        TtsVoice(id: 'shimmer', label: 'Shimmer', gender: 'female'),
      ],
    ),
  ];

  static TtsProviderSpec? byId(String id, List<TtsProviderSpec> extra) {
    for (final p in [...builtIn, ...extra]) {
      if (p.id == id) return p;
    }
    return null;
  }
}
