# Myanmar TTS Studio

Burmese text to speech, one editor for every provider. Flutter web first, with
Android and iOS from the same codebase.

**မြန်မာစာသားကို အသံဖိုင်အဖြစ် ပြောင်းလဲပေးတဲ့ Flutter app။**
AI Studio၊ Gemini၊ ElevenLabs နဲ့ အော့ဖ်လိုင်း Edge/Facebook အသံများကို
editor တစ်ခုတည်းကနေ သုံးနိုင်ပါတယ်။

## Screens

| Route | Screen | What it does |
|---|---|---|
| `/` | Get started | Hero, provider/voice stats, three-step walkthrough, CTA |
| `/generator` | Generator | Auto provider + speaker, script editor with SRT/TXT upload, speed, generate, waveform, play, WAV/MP3 download, history |
| `/docs` | Docs | Searchable quick start, providers, SRT, CORS, proxy, limits, keys |
| `/about` | About | App, project, admin, stack |
| `/download` | Download app | Android/iOS cards, web entry point, requirements |
| `/profile` | User info | 30 generated avatars (15 boy, 15 girl), name, Gmail, phone, gender |
| `/settings` | Settings | Light/dark/system, mm/en, API keys, backend proxy, custom providers, autoplay, clear history, terms |

## Providers

The picker shows **Auto**, **AI Studio TTS**, **Gemini TTS** and **ElevenLabs**.

- **Auto** picks the first provider that has a key (AI Studio → Gemini →
  ElevenLabs). With no key it falls back to the offline engine, so the app still
  speaks Burmese out of the box.
- **Speaker** is chosen automatically too: the first Burmese voice of the active
  provider. Pick another one any time; switching provider resets to auto.

| Provider | Protocol | Key | Output |
|---|---|---|---|
| AI Studio TTS | `generativelanguage.googleapis.com` | required | 24 kHz PCM wrapped to WAV |
| Gemini TTS | same API, Pro model | required | WAV |
| ElevenLabs | `/v1/text-to-speech/{voice}` | required | MP3 |
| Edge TTS (offline) | Worker → Microsoft read-aloud | none | MP3, `my-MM-NilarNeural` / `my-MM-ThihaNeural` |
| Facebook MMS (offline) | Worker → HF `facebook/mms-tts-mya` | none | FLAC |

Offline engines stay out of the picker. The speaker list only ever contains
voices that can speak Burmese; if the Worker cannot reach a Burmese voice it
falls back to English on the server, so the UI never offers an English speaker.

## Backend proxy

Every API call goes through the Worker, so user keys never face provider CORS
rules and are never stored server side.

```
POST {proxy}/api/proxy   { provider, kind, model, voice, locale, text, speed, apiKey } -> audio
POST {proxy}/api/tts     { engine: "edge" | "facebook", text, voice, speed }            -> audio
GET  {proxy}/health
```

Set the URL in **Settings → Backend proxy** (default
`https://tts.burme.workers.dev`). The Worker source lives in
[`workers/tts-proxy`](workers/tts-proxy):

```bash
cd workers/tts-proxy
wrangler deploy                       # publishes the script
wrangler secret put HF_TOKEN          # optional, for Facebook MMS
```

Then point the `tts.burme.workers.dev` route at that script (or set the proxy URL
to the `*.workers.dev` host of the new script). Nothing is compiled into the
client: no keys, no tokens.

## Cloudflare (backend + website)

The Worker is deployed as `tts` and serves `https://tts.burme.workers.dev`:

```bash
cd workers/tts-proxy
wrangler deploy --name tts        # backend: /api/proxy, /api/tts, /health
```

The site deploys to Cloudflare Pages from `.github/workflows/cloudflare-pages.yml`
once the repository has `CLOUDFLARE_API_TOKEN` and `CLOUDFLARE_ACCOUNT_ID`
secrets (the token needs **Cloudflare Pages: Edit** in addition to Workers).
Manual deploy:

```bash
flutter build web --release --base-href /app/
mkdir -p dist/app && cp index.html dist/index.html && cp -r build/web/. dist/app/
wrangler pages deploy dist --project-name my-tts --branch main
```

## Run

```bash
flutter pub get
flutter run -d chrome
flutter build web --release --base-href /my-tts.app/
```

## GitHub Pages

`index.html` at the repository root is the static landing page (no build step).
`.github/workflows/pages.yml` publishes it at `/` and the Flutter build at
`/app/` on every push to `main`. One-time setup: **Settings → Pages → Source: GitHub Actions**.
The app then lives at `https://<user>.github.io/my-tts.app/`.

## iOS

`ios/` ships the generated `AppIcon.appiconset` and a release config, but an
iOS binary needs macOS + Xcode. On a Mac:

```bash
./tools/build_ios.sh        # -> build/myanmar-tts-unsigned.ipa
```

The IPA is unsigned; install it with AltStore or Sideloadly, which re-sign it
with your Apple ID. TestFlight/App Store needs an Apple Developer account and a
distribution certificate. `.github/workflows/ios.yml` runs the same build on a
macOS runner when one is available on the account.

## Test

```bash
flutter test
flutter analyze
```

13 tests: WAV header writer, SRT stripping, registry + picker rules, offline
voice fallbacks, and widget layout at 1440 px and 390 px.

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
      provider_registry.dart   built-in providers + auto order + 30 Gemini voices
      tts_service.dart         direct adapters and Worker proxy/offline routes
      key_store.dart           KeyStore.secure (platform) / KeyStore.memory (tests)
      prefs_store.dart         theme, language, profile, history, configs, proxy URL
  features/                    one folder per route
  l10n/                        mm/en string maps (no codegen)
  state/
    app_state.dart             settings, profile, history, key presence, proxy URL
    generator_controller.dart  auto provider/speaker, generation, playback, download
workers/tts-proxy/             Cloudflare Worker: /api/proxy, /api/tts, /health
```

State is plain `ChangeNotifier` behind `InheritedNotifier`: no codegen, no
third-party state package. Playback uses `audioplayers` `BytesSource`, so audio
bytes never touch disk before playing.

## Notes

- **Keys** live in the platform secure store (Keychain, Keystore, encrypted web
  storage) and are sent only to the configured proxy or provider.
- **Formats**: Gemini returns PCM, so the app offers WAV only. MP3 stays disabled
  for providers that cannot produce MP3; other formats get their own button.
- **5,000 word cap** per render, enforced in the editor and the controller.
- **Kotlin layer**: Android is a standard Flutter host today. Native share-sheet
  and media-session hooks are the next step.

## License

Apache-2.0. See [LICENSE](LICENSE).
