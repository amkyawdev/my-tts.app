<div align="center">

<img src="icon.png" width="96" alt="Myanmar TTS Studio icon">

# Myanmar TTS Studio

**မြန်မာစာသားကို အသံဖိုင်အဖြစ် — one editor, every Burmese voice.**

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Release](https://img.shields.io/github/v/release/amkyawdev/my-tts.app?color=4F46E5)](https://github.com/amkyawdev/my-tts.app/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/amkyawdev/my-tts.app/pages.yml?label=deploy)](https://github.com/amkyawdev/my-tts.app/actions)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

[**Web app**](https://amkyawdev.github.io/my-tts.app/app/) ·
[**Landing page**](https://amkyawdev.github.io/my-tts.app/) ·
[**Android APK**](https://github.com/amkyawdev/my-tts.app/releases/latest/download/myanmar-tts.apk) ·
[**Docs**](https://amkyawdev.github.io/my-tts.app/app/#/docs)

</div>

---

## Screenshots

| Home | Generator | Profile |
|:---:|:---:|:---:|
| <img src="screenshots/home.png" width="360"> | <img src="screenshots/generator.png" width="360"> | <img src="screenshots/profile.png" width="360"> |
| Provider and voice overview | Provider, speaker, script, speed, waveform, history | 30 generated avatars, name, Gmail, phone, gender |

## What it does

A Burmese text-to-speech studio that runs in the browser and on Android/iOS.

- **Auto provider and speaker.** Auto picks the first provider that has a key;
  with no key it falls back to a keyless Burmese voice so the app works out of
  the box. The speaker is chosen automatically and can be overridden.
- **Myanmar-only speaker list.** Voices that cannot speak Burmese are never
  offered. No English-only options in the picker.
- **Script tooling.** Paste text or load `.srt` / `.vtt` / `.txt`; cue numbers
  and timestamps are stripped, words and tokens counted live, 5,000 words max.
- **Speed 0.5×–2×**, applied by the provider when supported, otherwise at
  playback.
- **WAV / MP3 export** with a native-format button per provider.
- **History** of the last 40 renders, restorable in one tap.
- **mm / en interface**, light and dark themes, 30 procedural avatars.
- **Keys stay local** — platform secure store, sent only to your own proxy.

## Providers

| Provider | Key | Burmese | Output |
|---|:---:|---|---|
| **AI Studio TTS** (Gemini 3.8 Flash) | required | preview (`my-MM`) | PCM → WAV |
| **Gemini TTS** (Gemini 3.8 Flash-Lite) | required | preview (`my-MM`) | PCM → WAV |
| **ElevenLabs** | required | `eleven_v3` | MP3 |
| **Azure Speech** | required | native `my-MM` | MP3 |
| **Offline Burmese** | — | keyless Google voice | MP3 |
| **Facebook MMS** | — | native `mya` (needs `HF_TOKEN`) | FLAC |

### Speaker coverage

| Provider | Female | Male |
|---|:---:|:---:|
| AI Studio / Gemini | 15 voices | 15 voices |
| ElevenLabs | Rachel | Adam, Antoni |
| **Azure Speech** | **Nilar** | **Thiha** |
| Offline Burmese | 1 neutral voice | — |
| Facebook MMS | 1 neutral voice | — |

> **Thiha needs Azure.** Microsoft's Edge read-aloud endpoint now answers `403`
> (checked from a plain Node client, not only from Cloudflare), so no keyless
> engine can produce Thiha. Add an Azure Speech key in Settings — the region URL
> defaults to `https://southeastasia.tts.speech.microsoft.com` and is editable
> in the same dialog. Male Burmese also works through Gemini's male voices or
> an ElevenLabs male voice.

## Backend proxy

Every provider call can be relayed through a Cloudflare Worker, so user keys
never face provider CORS rules and are never stored server side.

```
POST {proxy}/api/proxy   { provider, kind, model, voice, locale, text, speed, apiKey, baseUrl }
                         -> audio, plus x-tts-engine / x-tts-voice headers
POST {proxy}/api/tts     { engine: "edge" | "facebook", text, voice, speed }
                         -> audio
GET  {proxy}/health      -> { status, service, version }
```

The default proxy is `https://tts.burme.workers.dev` and is editable in
**Settings → Backend proxy**. Source: [`workers/tts-proxy`](workers/tts-proxy).

```bash
cd workers/tts-proxy
wrangler deploy --name tts        # /api/proxy, /api/tts, /health
wrangler secret put HF_TOKEN      # optional, Facebook MMS
```

## Run

```bash
flutter pub get
flutter run -d chrome
```

```bash
flutter build web --release --base-href /app/
flutter build apk --release
```

## Download

| Platform | File | Notes |
|---|---|---|
| Android | [`myanmar-tts.apk`](https://github.com/amkyawdev/my-tts.app/releases/latest/download/myanmar-tts.apk) | 52 MB · Android 8+ · debug-signed |
| iOS | `./tools/build_ios.sh` on a Mac | unsigned IPA, sideload with AltStore/Sideloadly |
| Web | [amkyawdev.github.io/my-tts.app/app](https://amkyawdev.github.io/my-tts.app/app/) | any modern browser |

iOS builds need macOS + Xcode; `.github/workflows/ios.yml` does the same on a
macOS runner when the account has minutes. TestFlight needs an Apple Developer
account and a distribution certificate.

## Deploy

| Target | How |
|---|---|
| GitHub Pages | `.github/workflows/pages.yml` — landing at `/`, app at `/app/` |
| Cloudflare Pages | `.github/workflows/cloudflare-pages.yml` — needs `CLOUDFLARE_API_TOKEN` (Pages:Edit) and `CLOUDFLARE_ACCOUNT_ID` secrets |
| Worker | `cd workers/tts-proxy && wrangler deploy --name tts` |

## Architecture

```
lib/
  app.dart                     AppScope / GenScope InheritedNotifiers + MaterialApp.router
  main.dart                    bootstrap: prefs -> AppState.load -> GeneratorController
  core/
    app_info.dart              version + release links
    theme/app_theme.dart       design tokens, light/dark Material 3, bundled Myanmar font
    router/app_router.dart     go_router ShellRoute
    utils/text.dart            SRT -> plain text, word/rune counts, formatting
    widgets/                   PageBody, SectionCard, StatusPill, AutoAvatar, Waveform, BrandMark
  data/
    audio/wav.dart             PCM16 -> RIFF/WAVE
    models/                    TtsProviderSpec, TtsVoice, TtsResult, HistoryItem, UserProfile
    services/
      provider_registry.dart   built-in providers, auto order, Myanmar-only voices
      tts_service.dart         direct adapters + Worker proxy + offline engines
      key_store.dart           KeyStore.secure (platform) / KeyStore.memory (tests)
      prefs_store.dart         theme, language, profile, history, proxy URL
  features/                    one folder per route
  l10n/                        mm/en string maps (no codegen)
  state/
    app_state.dart             settings, profile, history, key presence, proxy URL
    generator_controller.dart  auto provider/speaker, generation, playback, download
workers/tts-proxy/             Cloudflare Worker: /api/proxy, /api/tts, /health
tools/                         make_icons.py, build_ios.sh
screenshots/                   README images
```

State is plain `ChangeNotifier` behind `InheritedNotifier`: no codegen, no
third-party state package. Playback uses `audioplayers` `BytesSource`, so audio
bytes never touch disk before playing.

## Test

```bash
flutter analyze
flutter test
```

19 tests cover the WAV header writer, SRT stripping, the provider registry,
Gemini's 15/15 gender split, the Azure voice pair, the Myanmar-only speaker rule,
and widget layout at 1440 px and 390 px.

## Notes

- **Formats**: Gemini returns PCM, so only WAV is offered. MP3 stays disabled for
  providers that cannot produce MP3; other formats get their own button.
- **Fonts**: Noto Sans Myanmar ships with the app so Burmese renders on hosts
  without a Myanmar system font.
- **Kotlin layer**: Android is a standard Flutter host today. Native share-sheet
  and media-session hooks are the next step.

## License

Apache-2.0. See [LICENSE](LICENSE).
