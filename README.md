# Myanmar TTS Studio

Burmese text to speech, one editor for every provider. Flutter web first, with
Android and iOS from the same codebase.

**မြန်မာစာသားကို အသံဖိုင်အဖြစ် ပြောင်းလဲပေးတဲ့ Flutter app။**
AI Studio/Gemini၊ ElevenLabs၊ Google Cloud TTS နဲ့ OpenAI-compatible
endpoint အားလုံးကို editor တစ်ခုတည်းကနေ သုံးနိုင်ပါတယ်။

## Screens

| Route | Screen | What it does |
|---|---|---|
| `/` | Get started | Hero, provider/voice stats, three-step walkthrough, CTA |
| `/generator` | Generator | Provider + model picker, Myanmar speaker list, script editor with SRT/TXT upload, speed, generate, waveform, play, WAV/MP3 download, history |
| `/docs` | Docs | Searchable quick start, provider notes, CORS, limits, key handling |
| `/about` | About | App, project, admin, stack |
| `/download` | Download app | Android/iOS cards, web entry point, requirements |
| `/profile` | User info | 30 generated avatars (15 boy, 15 girl), name, Gmail, phone, gender |
| `/settings` | Settings | Light/dark/system theme, mm/en language, API keys, custom providers, autoplay, clear history, terms |

## Providers

| Provider | Protocol | Key | Output |
|---|---|---|---|
| AI Studio · Gemini TTS | `generativelanguage.googleapis.com` | required | 24 kHz PCM wrapped to WAV locally |
| Burme backend | `POST /api/tts` on the project Cloudflare Worker | not required | MP3 |
| ElevenLabs | `/v1/text-to-speech/{voice}` | required | MP3 |
| Google Cloud TTS | `/v1/text:synthesize` | required | MP3 |
| OpenAI-compatible | `/audio/speech` | required | MP3 |

Providers are data, not code paths: `lib/data/services/provider_registry.dart`
holds the built-in catalogue, and **Settings → Add provider** persists new ones
to local storage. A new engine needs an adapter method in `TtsService` only when
its HTTP shape is new.

## Backend

The project Worker lives at `https://tts.burme.workers.dev`.

```
GET  /health    -> {"status":"ok","service":"ai-studio-tts-worker","version":"2.2.0"}
POST /api/tts   -> {text, voice, speed} -> audio/mpeg
```

It currently answers `500 {"error":"ElevenLabs API key not configured"}` because
the Worker secret is missing. Set it once with Wrangler:

```bash
wrangler secret put ELEVENLABS_API_KEY --name ai-studio-tts-worker
```

No key or token is compiled into this client. If you deploy a Worker yourself,
point the provider's **Base URL** at it in Settings.

## Run

```bash
flutter pub get
flutter run -d chrome          # web
flutter run -d <device>        # android / ios
```

Build:

```bash
flutter build web --release
flutter build apk --release
```

## Test

```bash
flutter test
flutter analyze
```

Covers the WAV header writer, SRT stripping, the provider registry, and widget
layout at 1440 px and 390 px wide.

## Architecture

```
lib/
  app.dart                     AppScope/GenScope InheritedNotifiers + MaterialApp.router
  main.dart                    bootstrap: prefs -> AppState.load -> GeneratorController
  core/
    theme/app_theme.dart       design tokens, light/dark Material 3 themes
    router/app_router.dart     go_router ShellRoute
    utils/text.dart            SRT -> plain text, word/rune counts, formatting
    widgets/                   PageBody, SectionCard, StatusPill, AutoAvatar, Waveform, BrandMark
  data/
    audio/wav.dart             PCM16 -> RIFF/WAVE
    models/                    TtsProviderSpec, TtsVoice, TtsResult, HistoryItem, UserProfile
    services/
      provider_registry.dart   built-in providers + 30 Gemini voices
      tts_service.dart         HTTP adapters per ProviderKind
      key_store.dart           KeyStore.secure (platform) / KeyStore.memory (tests)
      prefs_store.dart         theme, language, profile, history, configs, custom providers
  features/                    one folder per route
  l10n/                        mm/en string maps (no codegen)
  state/
    app_state.dart             settings, profile, history, key presence
    generator_controller.dart  script, voice, speed, generation, playback, download
```

State is plain `ChangeNotifier` behind `InheritedNotifier`, so there is no
codegen and no third-party state package. Audio playback uses
`audioplayers` `BytesSource`, so WAV/MP3 bytes never touch disk before playback.

## Notes

- **Keys** are written to the platform secure store (Keychain, Keystore,
  encrypted web storage) and are only ever sent to the selected provider.
- **CORS**: browsers block direct calls to some provider APIs. Put a proxy in
  front (the project Worker does this for ElevenLabs) and set the provider Base
  URL to it.
- **Formats**: Gemini returns PCM, so the app offers WAV only. MP3 buttons stay
  disabled for providers that cannot produce MP3.
- **5,000 word cap** per render, enforced in the editor and in the controller.
- **Kotlin layer**: the Android app is a standard Flutter host today. Native
  share-sheet and media-session hooks are the next step.

## License

Apache-2.0. See [LICENSE](LICENSE).
