// web/piper/vdp_piper.js
//
// VDP Piper engine cho Flutter Web (VDP-PIPER-001) — chạy hoàn toàn trong
// trình duyệt, không backend sinh giọng, không API bên thứ ba tạo âm thanh.
//
// Thiết kế theo thư nhiệm vụ:
// * Model `.onnx` + `.onnx.json` chỉ tải khi BẤM NGHE LẦN ĐẦU, ghi vào
//   Cache API (`vdp-piper-models-v1`); runtime Piper (ORT/phonemize)
//   ghi vào Cache API riêng (`vdp-piper-runtime-v1`). Lần sau/offline
//   đọc cache — không phát request mạng lại cho model/runtime nữa
//   (bằng chứng DevTools: Application → Cache Storage, và tab Network).
// * Suy luận: ONNX Runtime Web (WASM, single-thread, non-SIMD để dùng
//   đúng một file wasm xác định — không cần COOP/COEP vốn không đặt
//   được trên GitHub Pages) + piper-phonemize WASM. File thư viện được
//   ghim phiên bản qua jsDelivr ở lần tải đầu rồi lưu Cache API; âm
//   thanh sinh ra tại thiết bị, CDN không sinh giọng thay.
// * Một `<audio>` duy nhất: câu mới dừng câu cũ; `URL.revokeObjectURL`
//   sau khi phát xong/dừng/lỗi.
// * Thuật toán suy luận (phonemize → input_ids → scales/sid → PCM → WAV)
//   theo định dạng Piper công khai và cách làm của
//   @mintplex-labs/piper-tts-web (MIT) — bản này tự giữ tầng lưu model
//   bằng Cache API thay cho OPFS mặc định của thư viện đó.
//
// Cầu nối Dart: `window.VdpPiper` (xem lib/features/audio/piper/
// piper_web_engine.dart).

const CACHE_NAME = 'vdp-piper-models-v1';
const RUNTIME_CACHE_NAME = 'vdp-piper-runtime-v1';

// Thư viện ghim phiên bản (không dùng "latest" để hành vi ổn định).
const ORT_ENTRY =
  'https://cdn.jsdelivr.net/npm/onnxruntime-web@1.18.0/dist/esm/ort.wasm.min.js';
const ORT_WASM_BASE =
  'https://cdn.jsdelivr.net/npm/onnxruntime-web@1.18.0/dist/';
// Ghim non-SIMD + single-thread (xem loadOrt) nên ORT chỉ cần đúng file
// wasm không-SIMD này; các biến thể còn lại giữ làm fallback trên CDN.
const ORT_WASM_FILE = 'ort-wasm.wasm';
const ORT_WASM = ORT_WASM_BASE + ORT_WASM_FILE;
// Glue ESM của piper-phonemize do @mintplex-labs/piper-tts-web đóng gói
// (file chunk theo đúng phiên bản 1.0.5 đã kiểm tra; khi nâng phiên bản
// thư viện phải đối chiếu lại tên chunk này).
const PHONEMIZE_GLUE =
  'https://cdn.jsdelivr.net/npm/@mintplex-labs/piper-tts-web@1.0.5/dist/piper-o91UDS6e.js';
// Package thật trên npm là @diffusionstudio/piper-wasm (KHÔNG có dấu '-'
// giữa diffusion và studio): scope @diffusion-studio/... trả 404.
const PHONEMIZE_WASM =
  'https://cdn.jsdelivr.net/npm/@diffusionstudio/piper-wasm@1.0.0/build/piper_phonemize.wasm';
const PHONEMIZE_DATA =
  'https://cdn.jsdelivr.net/npm/@diffusionstudio/piper-wasm@1.0.0/build/piper_phonemize.data';

const MAX_CHUNK_LENGTH = 400;

let ortModulePromise = null;
let phonemizeModulePromise = null;
// Blob URL tạo từ file runtime đã lấy qua Cache API (giữ cả đời trang:
// ORT/phonemize còn tham chiếu khi suy luận; không revoke giữa chừng).
const runtimeObjectUrls = new Set();
let phonemizeWasmUrl = null;
let phonemizeDataUrl = null;
const sessions = new Map(); // key: voiceId|modelUrl -> {session, config}

// ─── Một audio stream ──────────────────────────────────────────────────────
let audioElement = null;
let currentObjectUrl = null;
let playGeneration = 0;
let pendingResolve = null; // {generation, resolve}

function getAudio() {
  if (!audioElement) audioElement = new Audio();
  return audioElement;
}

function revokeCurrentUrl() {
  if (currentObjectUrl) {
    URL.revokeObjectURL(currentObjectUrl);
    currentObjectUrl = null;
  }
}

function settlePending(value) {
  if (pendingResolve) {
    const { resolve } = pendingResolve;
    pendingResolve = null;
    resolve(value);
  }
}

// Dừng phát ngay: hủy lượt đang chờ (giải quyết `false`), rút URL.
// Không tăng generation ở đây — nơi gọi quyết định.
function stopAudioInternal() {
  const audio = getAudio();
  audio.pause();
  try {
    audio.currentTime = 0;
  } catch (_) {
    // Một số trình duyệt ném khi chưa có src — bỏ qua.
  }
  settlePending(false);
  revokeCurrentUrl();
  audio.removeAttribute('src');
}

function playBlob(blob, generation) {
  return new Promise((resolve, reject) => {
    const audio = getAudio();
    pendingResolve = { generation, resolve };
    currentObjectUrl = URL.createObjectURL(blob);
    audio.src = currentObjectUrl;
    audio.onended = () => {
      if (generation !== playGeneration) return;
      revokeCurrentUrl();
      settlePending(true);
    };
    audio.onerror = () => {
      if (generation !== playGeneration) return;
      revokeCurrentUrl();
      pendingResolve = null;
      reject(new Error('Không phát được âm thanh Piper (audio element error).'));
    };
    audio.play().catch((error) => {
      if (generation !== playGeneration) return;
      revokeCurrentUrl();
      pendingResolve = null;
      reject(error);
    });
  });
}

// ─── Cache API: tải model lần đầu, offline từ cache ────────────────────────
async function fetchThroughCache(
  url,
  onProgress,
  cacheName = CACHE_NAME,
) {
  const cache = await caches.open(cacheName);
  const hit = await cache.match(url);
  if (hit) {
    const buffer = await hit.arrayBuffer();
    onProgress('loading-model', buffer.byteLength, buffer.byteLength, 'cache');
    return { buffer, source: 'cache' };
  }

  const response = await fetch(url);
  if (!response.ok) {
    throw new Error(
      `Tải tài nguyên Piper thất bại: HTTP ${response.status} cho ${url}`,
    );
  }
  const total = Number(response.headers.get('Content-Length') ?? 0);
  let buffer;
  if (response.body && total > 0) {
    const reader = response.body.getReader();
    const chunks = [];
    let loaded = 0;
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      chunks.push(value);
      loaded += value.length;
      onProgress('loading-model', loaded, total, 'network');
    }
    buffer = await new Blob(chunks).arrayBuffer();
  } else {
    buffer = await response.arrayBuffer();
    onProgress('loading-model', buffer.byteLength, buffer.byteLength, 'network');
  }
  // Ghi cache TRƯỚC khi suy luận để lần sau/offline không tải lại mạng.
  await cache.put(url, new Response(buffer));
  return { buffer, source: 'network' };
}

// ─── Nạp thư viện qua Cache API (lazy, chỉ khi bấm nghe) ──────────────────
// Lần đầu: fetch file thư viện ghim phiên bản từ jsDelivr rồi ghi vào
// Cache API runtime. Lần sau/offline: dựng Blob URL từ cache và import
// từ Blob — Network không còn request runtime. Blob URL được giữ trong
// runtimeObjectUrls cả đời trang vì engine còn tham chiếu khi chạy.
function objectUrlForBuffer(buffer, type) {
  const url = URL.createObjectURL(new Blob([buffer], { type }));
  runtimeObjectUrls.add(url);
  return url;
}

async function importModuleThroughCache(url) {
  const result = await fetchThroughCache(url, () => {}, RUNTIME_CACHE_NAME);
  const moduleUrl = objectUrlForBuffer(result.buffer, 'text/javascript');
  return import(/* @vite-ignore */ moduleUrl);
}

async function fetchAsObjectUrl(url, type) {
  const result = await fetchThroughCache(url, () => {}, RUNTIME_CACHE_NAME);
  return objectUrlForBuffer(result.buffer, type);
}

function loadOrt() {
  if (!ortModulePromise) {
    ortModulePromise = (async () => {
      const [mod, wasmResult] = await Promise.all([
        importModuleThroughCache(ORT_ENTRY),
        fetchThroughCache(ORT_WASM, () => {}, RUNTIME_CACHE_NAME),
      ]);
      const ort = mod.default || mod;
      if (ort.env) {
        if ('allowLocalModels' in ort.env) ort.env.allowLocalModels = false;
        if (ort.env.wasm) {
          // Single-thread chủ động: GitHub Pages/Cloudflare Pages không
          // đặt được COOP/COEP nên đa luồng không dùng được ở mọi host.
          ort.env.wasm.numThreads = 1;
          // Non-SIMD chủ động: chỉ cần đúng một file wasm lấy từ cache
          // (xem ORT_WASM_FILE), không phụ thuộc máy có SIMD hay không.
          ort.env.wasm.simd = false;
          const wasmUrl = objectUrlForBuffer(
            wasmResult.buffer,
            'application/wasm',
          );
          ort.env.wasm.wasmPaths = {
            [ORT_WASM_FILE]: wasmUrl,
            // Biến thể khác vẫn trỏ CDN làm fallback phòng khi ORT đổi
            // cách chọn file; đường đi chính không cần mạng sau lần đầu.
            'ort-wasm-simd.wasm': ORT_WASM_BASE + 'ort-wasm-simd.wasm',
            'ort-wasm-threaded.wasm':
              ORT_WASM_BASE + 'ort-wasm-threaded.wasm',
            'ort-wasm-simd-threaded.wasm':
              ORT_WASM_BASE + 'ort-wasm-simd-threaded.wasm',
          };
        }
      }
      return ort;
    })();
  }
  return ortModulePromise;
}

function loadPhonemizeFactory() {
  if (!phonemizeModulePromise) {
    phonemizeModulePromise = (async () => {
      const [mod, wasmUrl, dataUrl] = await Promise.all([
        importModuleThroughCache(PHONEMIZE_GLUE),
        fetchAsObjectUrl(PHONEMIZE_WASM, 'application/wasm'),
        fetchAsObjectUrl(PHONEMIZE_DATA, 'application/octet-stream'),
      ]);
      phonemizeWasmUrl = wasmUrl;
      phonemizeDataUrl = dataUrl;
      return mod.createPiperPhonemize;
    })();
  }
  return phonemizeModulePromise;
}

async function ensureSession(request, onProgress) {
  const key = `${request.voiceId}|${request.modelUrl}`;
  const existing = sessions.get(key);
  if (existing) return existing;

  const [ort, createPhonemize] = await Promise.all([
    loadOrt(),
    loadPhonemizeFactory(),
  ]);
  const configResult = await fetchThroughCache(request.configUrl, onProgress);
  const config = JSON.parse(new TextDecoder().decode(configResult.buffer));
  const modelResult = await fetchThroughCache(request.modelUrl, onProgress);
  const session = await ort.InferenceSession.create(modelResult.buffer, {
    executionProviders: ['wasm'],
  });
  const entry = { session, config, createPhonemize, ort };
  sessions.set(key, entry);
  return entry;
}

// ─── Phonemize + suy luận (định dạng Piper) ────────────────────────────────
function splitIntoChunks(text, maxLength = MAX_CHUNK_LENGTH) {
  const trimmed = String(text ?? '').trim();
  if (!trimmed) return [];
  if (trimmed.length <= maxLength) return [trimmed];
  const sentences =
    trimmed.match(/[^.!?…\n]+[.!?…]*\s*/g) ?? [trimmed];
  const chunks = [];
  let current = '';
  const pushCurrent = () => {
    const value = current.trim();
    if (value) chunks.push(value);
    current = '';
  };
  for (const sentence of sentences) {
    if ((current + sentence).length > maxLength) pushCurrent();
    if (sentence.length > maxLength) {
      let piece = '';
      for (const word of sentence.split(/\s+/)) {
        if ((piece + ' ' + word).trim().length > maxLength) {
          const value = piece.trim();
          if (value) chunks.push(value);
          piece = word;
        } else {
          piece = piece ? `${piece} ${word}` : word;
        }
      }
      current = piece;
    } else {
      current += sentence;
    }
  }
  pushCurrent();
  return chunks;
}

async function phonemize(text, voice, entry) {
  const input = JSON.stringify([{ text: text.trim() }]);
  return new Promise((resolve, reject) => {
    let settled = false;
    const fail = (message) => {
      if (!settled) {
        settled = true;
        reject(new Error(`Piper phonemize lỗi: ${message}`));
      }
    };
    entry
      .createPhonemize({
        print: (data) => {
          if (settled) return;
          settled = true;
          try {
            resolve(JSON.parse(data).phoneme_ids);
          } catch (error) {
            reject(error);
          }
        },
        printErr: fail,
        locateFile: (url) => {
          if (url.endsWith('.wasm')) return phonemizeWasmUrl || PHONEMIZE_WASM;
          if (url.endsWith('.data')) return phonemizeDataUrl || PHONEMIZE_DATA;
          return url;
        },
      })
      .then((module) => {
        if (settled) return;
        module.callMain([
          '-l',
          voice,
          '--input',
          input,
          '--espeak_data',
          '/espeak-ng-data',
        ]);
      })
      .catch(fail);
  });
}

function pcm2wav(buffer, numChannels, sampleRate) {
  const pcmLength = buffer.length;
  const bytesPerSample = 2;
  const headerLength = 44;
  const dataLength = pcmLength * numChannels * bytesPerSample;
  const view = new DataView(
    new ArrayBuffer(headerLength + dataLength),
  );
  const writeAscii = (offset, text) => {
    for (let i = 0; i < text.length; i++) {
      view.setUint8(offset + i, text.charCodeAt(i));
    }
  };
  writeAscii(0, 'RIFF');
  view.setUint32(4, 36 + dataLength, true);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, numChannels, true);
  view.setUint32(24, sampleRate, true);
  view.setUint32(28, sampleRate * numChannels * bytesPerSample, true);
  view.setUint16(32, numChannels * bytesPerSample, true);
  view.setUint16(34, 16, true);
  writeAscii(36, 'data');
  view.setUint32(40, dataLength, true);
  let offset = headerLength;
  for (let i = 0; i < pcmLength; i++) {
    const sample = Math.max(-1, Math.min(1, buffer[i]));
    view.setInt16(offset, sample < 0 ? sample * 32768 : sample * 32767, true);
    offset += bytesPerSample;
  }
  return view.buffer;
}

async function synthesize(request, onProgress) {
  const entry = await ensureSession(request, onProgress);
  const config = entry.config;
  const ort = entry.ort;
  const sampleRate = config.audio?.sample_rate ?? 22050;
  const espeakVoice = config.espeak?.voice ?? 'vi';
  const inference = config.inference ?? {};
  const noiseScale = inference.noise_scale ?? 0.667;
  const baseLengthScale = inference.length_scale ?? 1.0;
  const noiseW = inference.noise_w ?? 0.8;
  const speed = request.speed && request.speed > 0 ? request.speed : 1.0;
  // length_scale nhỏ hơn = đọc nhanh hơn.
  const lengthScale = baseLengthScale / speed;
  const speakerMap = config.speaker_id_map ?? {};
  const hasSpeakers = Object.keys(speakerMap).length > 0;

  const chunks = splitIntoChunks(request.text);
  if (chunks.length === 0) throw new Error('Văn bản trống — không có gì để đọc.');
  const pcms = [];
  for (let i = 0; i < chunks.length; i++) {
    onProgress('synthesizing', i, chunks.length, '');
    const phonemeIds = await phonemize(chunks[i], espeakVoice, entry);
    const feeds = {
      input: new ort.Tensor('int64', phonemeIds, [1, phonemeIds.length]),
      input_lengths: new ort.Tensor('int64', [phonemeIds.length]),
      scales: new ort.Tensor('float32', [noiseScale, lengthScale, noiseW]),
    };
    if (hasSpeakers) {
      feeds.sid = new ort.Tensor('int64', [request.speakerId ?? 0]);
    }
    const output = await entry.session.run(feeds);
    pcms.push(output.output.data);
  }
  const totalLength = pcms.reduce((sum, pcm) => sum + pcm.length, 0);
  const merged = new Float32Array(totalLength);
  let offset = 0;
  for (const pcm of pcms) {
    merged.set(pcm, offset);
    offset += pcm.length;
  }
  return new Blob([pcm2wav(merged, 1, sampleRate)], { type: 'audio/wav' });
}

// ─── API cho Dart ───────────────────────────────────────────────────────────
if (typeof window !== 'undefined') {
  window.__vdpPiperReady = true;
  window.VdpPiper = {
    isAvailable: async () =>
      typeof WebAssembly !== 'undefined' &&
      'caches' in window &&
      typeof Audio !== 'undefined',

    // Trả true khi phát xong tự nhiên; false khi bị stop/câu mới cắt ngang.
    speak: async (request, onProgress) => {
      const progress = typeof onProgress === 'function' ? onProgress : () => {};
      // Một stream: câu mới luôn dừng câu đang phát.
      stopAudioInternal();
      const generation = ++playGeneration;
      const wav = await synthesize(request, progress);
      if (generation !== playGeneration) return false;
      progress('playing', 1, 1, '');
      return playBlob(wav, generation);
    },

    pause: async () => {
      getAudio().pause();
    },

    resume: async () => {
      await getAudio().play();
    },

    stop: async () => {
      playGeneration++;
      stopAudioInternal();
    },

    setVolume: async (volume) => {
      const value = Math.max(0, Math.min(1, Number(volume) || 0));
      getAudio().volume = value;
    },

    // Xóa toàn bộ cache model của VDP (dùng khi đổi nguồn model).
    // Cache runtime tách riêng (RUNTIME_CACHE_NAME) được giữ lại;
    // session suy luận đang mở bị hủy để lần nghe sau nạp model mới.
    clearModelCache: async () => {
      playGeneration++;
      stopAudioInternal();
      sessions.clear();
      await caches.delete(CACHE_NAME);
    },
  };
}
