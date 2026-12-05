/**
 * TTS proxy Worker.
 *
 * POST /api/proxy  { provider, kind, model, voice, locale, text, speed, apiKey }
 *   Calls the provider with the caller's key and streams audio back, so the
 *   browser never hits provider CORS rules and keys are not stored here.
 *
 * POST /api/tts    { engine: "edge" | "facebook", text, voice, speed }
 *   Offline engines. Edge uses the read-aloud websocket, Facebook uses the
 *   Meta MMS models on Hugging Face (needs HF_TOKEN for private/quota).
 *
 * GET  /health
 */

const CORS = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'Content-Type, Authorization',
  'access-control-allow-methods': 'GET, POST, OPTIONS',
  'access-control-max-age': '86400',
};

const json = (body, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', ...CORS },
  });

const audio = (bytes, mime) =>
  new Response(bytes, {
    headers: { 'content-type': mime, 'cache-control': 'no-store', ...CORS },
  });

const fail = (message, status = 400, detail) => json({ error: message, detail }, status);

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });

    if (url.pathname === '/health') {
      return json({ status: 'ok', service: 'tts-proxy', version: '3.0.0', timestamp: new Date().toISOString() });
    }
    if (request.method === 'POST' && url.pathname === '/api/proxy') {
      return proxyProvider(request, env);
    }
    if (request.method === 'POST' && url.pathname === '/api/tts') {
      return offlineTts(request, env);
    }
    return fail('Not found', 404, url.pathname);
  },
};

/* ------------------------------------------------------------------ proxy */

async function proxyProvider(request, env) {
  let body;
  try {
    body = await request.json();
  } catch {
    return fail('Invalid JSON body');
  }
  const text = (body.text || '').toString().trim();
  if (!text) return fail('Text is required');

  const kind = body.kind || providerKind(body.provider);
  const key = (body.apiKey || '').toString();
  const model = (body.model || '').toString();
  const voice = (body.voice || '').toString();
  const locale = (body.locale || 'my-MM').toString();
  const speed = Number(body.speed) || 1;

  try {
    switch (kind) {
      case 'gemini':
        return await geminiTts({ key, model, voice, text });
      case 'elevenLabs':
        return await elevenLabsTts({ key, model, voice, text, speed });
      case 'googleCloud':
        return await googleCloudTts({ key, voice, locale, text, speed });
      case 'openAiCompatible':
        return await openAiTts({ key, model, voice, text, speed, baseUrl: body.baseUrl });
      default:
        return fail(`Unsupported provider kind: ${kind}`);
    }
  } catch (error) {
    return fail('Provider call failed', 502, String(error && error.message ? error.message : error));
  }
}

function providerKind(provider) {
  if (provider === 'elevenlabs') return 'elevenLabs';
  if (provider === 'google-cloud') return 'googleCloud';
  if (provider === 'openai-compatible') return 'openAiCompatible';
  return 'gemini';
}

async function geminiTts({ key, model, voice, text }) {
  if (!key) return fail('Missing API key', 401);
  const name = model || 'gemini-2.5-flash-preview-tts';
  const resp = await fetch(
    `https://generativelanguage.googleapis.com/v1beta/models/${name}:generateContent`,
    {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-goog-api-key': key },
      body: JSON.stringify({
        contents: [{ parts: [{ text }] }],
        generationConfig: {
          responseModalities: ['AUDIO'],
          speechConfig: { voiceConfig: { prebuiltVoiceConfig: { voiceName: voice || 'Kore' } } },
        },
      }),
    },
  );
  if (!resp.ok) return upstreamError(resp);
  const data = await resp.json();
  const part = data?.candidates?.[0]?.content?.parts?.find((p) => p.inlineData || p.inline_data);
  const inline = part?.inlineData || part?.inline_data;
  if (!inline?.data) return fail('Provider returned no audio', 502);
  const rate = Number(/rate=(\d+)/.exec(inline.mimeType || '')?.[1] || 24000);
  const pcm = base64ToBytes(inline.data);
  return audio(pcmToWav(pcm, rate), 'audio/wav');
}

async function elevenLabsTts({ key, model, voice, text, speed }) {
  if (!key) return fail('Missing API key', 401);
  const resp = await fetch(
    `https://api.elevenlabs.io/v1/text-to-speech/${encodeURIComponent(voice || '21m00Tcm4TlvDq8ikWAM')}?output_format=mp3_44100_128`,
    {
      method: 'POST',
      headers: { 'xi-api-key': key, 'content-type': 'application/json', accept: 'audio/mpeg' },
      body: JSON.stringify({
        text,
        model_id: model || 'eleven_multilingual_v2',
        voice_settings: {
          stability: 0.5,
          similarity_boost: 0.75,
          speed: Math.min(1.2, Math.max(0.7, speed)),
        },
      }),
    },
  );
  if (!resp.ok) return upstreamError(resp);
  return audio(await resp.arrayBuffer(), 'audio/mpeg');
}

async function googleCloudTts({ key, voice, locale, text, speed }) {
  if (!key) return fail('Missing API key', 401);
  const resp = await fetch('https://texttospeech.googleapis.com/v1/text:synthesize', {
    method: 'POST',
    headers: { 'content-type': 'application/json', 'x-goog-api-key': key },
    body: JSON.stringify({
      input: { text },
      voice: { languageCode: locale || 'my-MM', name: voice || 'my-MM-Standard-A' },
      audioConfig: { audioEncoding: 'MP3', speakingRate: Math.min(4, Math.max(0.25, speed)) },
    }),
  });
  if (!resp.ok) return upstreamError(resp);
  const data = await resp.json();
  if (!data.audioContent) return fail('Provider returned no audio', 502);
  return audio(base64ToBytes(data.audioContent), 'audio/mpeg');
}

async function openAiTts({ key, model, voice, text, speed, baseUrl }) {
  if (!key) return fail('Missing API key', 401);
  const base = (baseUrl || 'https://api.openai.com/v1').replace(/\/+$/, '');
  const resp = await fetch(`${base}/audio/speech`, {
    method: 'POST',
    headers: { authorization: `Bearer ${key}`, 'content-type': 'application/json' },
    body: JSON.stringify({
      model: model || 'tts-1',
      input: text,
      voice: voice || 'alloy',
      speed: Math.min(4, Math.max(0.25, speed)),
      response_format: 'mp3',
    }),
  });
  if (!resp.ok) return upstreamError(resp);
  return audio(await resp.arrayBuffer(), 'audio/mpeg');
}

async function upstreamError(resp) {
  let detail;
  try {
    const data = await resp.json();
    detail = data?.error?.message || data?.detail || JSON.stringify(data).slice(0, 300);
  } catch {
    detail = (await resp.text().catch(() => '')).slice(0, 300);
  }
  return json({ error: 'Provider error', status: resp.status, detail }, resp.status);
}

/* ---------------------------------------------------------------- offline */

async function offlineTts(request, env) {
  let body;
  try {
    body = await request.json();
  } catch {
    return fail('Invalid JSON body');
  }
  const text = (body.text || '').toString().trim();
  if (!text) return fail('Text is required');
  const engine = (body.engine || 'edge').toString();
  const speed = Number(body.speed) || 1;

  if (engine === 'edge') return edgeTts({ text, voice: body.voice, speed });
  if (engine === 'facebook') return facebookTts({ text, voice: body.voice, env });
  return fail(`Unknown engine: ${engine}`);
}

const EDGE_TOKEN = '6A5AA1D4EAFF4E9FB37E23D68491D6F4';
// Workers need an https URL plus an Upgrade header; wss:// is rejected by fetch.
const EDGE_HOST = 'https://speech.platform.bing.com/consumer/speech/synthesize/readaloud/edge/v1';

async function edgeTts({ text, voice, speed }) {
  const requested = (voice || 'my-MM-NilarNeural').toString();
  const candidates = requested.startsWith('en-')
    ? [requested]
    : [requested, 'my-MM-ThihaNeural', 'en-US-AriaNeural'];
  let lastError = 'no audio';

  for (const name of candidates) {
    try {
      const bytes = await edgeSynthesize(text, name, speed);
      if (bytes && bytes.byteLength > 0) return audio(bytes, 'audio/mpeg');
    } catch (error) {
      lastError = String(error && error.message ? error.message : error);
    }
  }

  // Edge is blocked from some Cloudflare egress ranges; keep a keyless
  // Burmese fallback so the offline path still produces audio.
  const google = await googleTts(text, 'my');
  if (google) return audio(google, 'audio/mpeg');
  const english = await googleTts(text, 'en');
  if (english) return audio(english, 'audio/mpeg');

  return fail('Edge TTS failed', 502, lastError);
}

async function googleTts(text, lang) {
  try {
    const chunks = [];
    for (let i = 0; i < text.length; i += 180) chunks.push(text.slice(i, i + 180));
    const buffers = [];
    for (const chunk of chunks) {
      const url =
        `https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&tl=${lang}` +
        `&q=${encodeURIComponent(chunk)}`;
      const resp = await fetch(url, {
        headers: {
          'user-agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
          referer: 'https://translate.google.com/',
        },
      });
      if (!resp.ok) return null;
      buffers.push(new Uint8Array(await resp.arrayBuffer()));
    }
    const total = buffers.reduce((sum, b) => sum + b.length, 0);
    const out = new Uint8Array(total);
    let offset = 0;
    for (const b of buffers) {
      out.set(b, offset);
      offset += b.length;
    }
    return out;
  } catch {
    return null;
  }
}

async function edgeSynthesize(text, voice, speed) {
  const connectionId = crypto.randomUUID().replace(/-/g, '');
  const url = `${EDGE_HOST}?TrustedClientToken=${EDGE_TOKEN}&Sec-MS-GEC=${await edgeGec()}&Sec-MS-GEC-Version=1-130.0.2849.68&ConnectionId=${connectionId}`;

  const resp = await fetch(url, {
    headers: {
      Upgrade: 'websocket',
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36 Edg/130.0.0.0',
      Origin: 'chrome-extension://jdiccldimpdaibmpdkjnbmckianbfold',
    },
  });
  const ws = resp.webSocket;
  if (!ws) throw new Error(`edge handshake failed: ${resp.status}`);
  ws.accept();

  const chunks = [];
  let done;
  const finished = new Promise((resolve, reject) => {
    done = { resolve, reject };
  });

  ws.addEventListener('message', (event) => {
    if (typeof event.data === 'string') {
      if (event.data.includes('Path:turn.end')) done.resolve();
      return;
    }
    const buffer = new Uint8Array(event.data);
    if (buffer.length < 2) return;
    const headerLength = (buffer[0] << 8) | buffer[1];
    const header = new TextDecoder().decode(buffer.subarray(2, 2 + headerLength));
    if (!header.includes('Path:audio')) return;
    chunks.push(buffer.subarray(2 + headerLength));
  });
  ws.addEventListener('error', () => done.reject(new Error('edge socket error')));
  ws.addEventListener('close', () => done.resolve());

  ws.send(
    `X-Timestamp:${new Date().toString()}\r\nContent-Type:application/json; charset=utf-8\r\nPath:speech.config\r\n\r\n` +
      JSON.stringify({
        context: {
          synthesis: {
            audio: {
              metadataoptions: { sentenceBoundaryEnabled: 'false', wordBoundaryEnabled: 'false' },
              outputFormat: 'audio-24khz-48kbitrate-mono-mp3',
            },
          },
        },
      }),
  );

  const rate = Math.round((speed - 1) * 100);
  const ssml =
    `<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='en-US'>` +
    `<voice name='${voice}'><prosody pitch='+0Hz' rate='${rate >= 0 ? '+' : ''}${rate}%' volume='+0%'>` +
    `${escapeXml(text)}</prosody></voice></speak>`;
  ws.send(
    `X-RequestId:${crypto.randomUUID().replace(/-/g, '')}\r\nContent-Type:application/ssml+xml\r\n` +
      `X-Timestamp:${new Date().toString()}Z\r\nPath:ssml\r\n\r\n${ssml}`,
  );

  const timeout = new Promise((_, reject) => setTimeout(() => reject(new Error('edge timeout')), 30000));
  await Promise.race([finished, timeout]);
  ws.close();

  const total = chunks.reduce((sum, c) => sum + c.length, 0);
  const out = new Uint8Array(total);
  let offset = 0;
  for (const chunk of chunks) {
    out.set(chunk, offset);
    offset += chunk.length;
  }
  return out;
}

async function edgeGec() {
  const ticks = Math.floor(Date.now() / 1000 + 11644473600) * 10000000;
  const rounded = Math.floor(ticks / 300000000) * 300000000;
  const data = new TextEncoder().encode(`${rounded}${EDGE_TOKEN}`);
  const digest = await crypto.subtle.digest('SHA-256', data);
  return [...new Uint8Array(digest)].map((b) => b.toString(16).padStart(2, '0')).join('').toUpperCase();
}

async function facebookTts({ text, voice, env }) {
  if (!env.HF_TOKEN) {
    return fail('HF_TOKEN is not configured on this Worker', 501);
  }
  const model = (voice || 'facebook/mms-tts-mya').toString();
  const headers = {
    'content-type': 'application/json',
    authorization: `Bearer ${env.HF_TOKEN}`,
  };

  const attempt = async (name) =>
    fetch(`https://router.huggingface.co/hf-inference/models/${name}`, {
      method: 'POST',
      headers,
      body: JSON.stringify({ inputs: text }),
    });

  let resp = await attempt(model);
  if (!resp.ok && model !== 'facebook/mms-tts-eng') {
    resp = await attempt('facebook/mms-tts-eng');
  }
  if (!resp.ok) return upstreamError(resp);
  const mime = resp.headers.get('content-type') || 'audio/flac';
  return audio(await resp.arrayBuffer(), mime);
}

/* ----------------------------------------------------------------- utils */

function pcmToWav(pcm, sampleRate) {
  const channels = 1;
  const bits = 16;
  const header = new ArrayBuffer(44);
  const view = new DataView(header);
  const write = (offset, value) => {
    for (let i = 0; i < value.length; i++) view.setUint8(offset + i, value.charCodeAt(i));
  };
  write(0, 'RIFF');
  view.setUint32(4, 36 + pcm.length, true);
  write(8, 'WAVE');
  write(12, 'fmt ');
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, channels, true);
  view.setUint32(24, sampleRate, true);
  view.setUint32(28, sampleRate * channels * (bits / 8), true);
  view.setUint16(32, channels * (bits / 8), true);
  view.setUint16(34, bits, true);
  write(36, 'data');
  view.setUint32(40, pcm.length, true);

  const out = new Uint8Array(44 + pcm.length);
  out.set(new Uint8Array(header), 0);
  out.set(pcm, 44);
  return out;
}

function base64ToBytes(base64) {
  const binary = atob(base64);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes;
}

function escapeXml(value) {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&apos;');
}
