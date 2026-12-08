// Temporary diagnostic: measure web load time under throttled networks.
import puppeteer from 'puppeteer-core';
import fs from 'node:fs';

const [,, baseUrl, label] = process.argv;
const outFile = `probe-${label}.txt`;
fs.writeFileSync(outFile, '');
const log = (s) => { console.log(s); fs.appendFileSync(outFile, s + '\n'); };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const profiles = {
  '4G': { downloadThroughput: 9e6 / 8, uploadThroughput: 1.5e6 / 8, latency: 60 },
  '3G': { downloadThroughput: 1.6e6 / 8, uploadThroughput: 0.75e6 / 8, latency: 150 },
};

const browser = await puppeteer.launch({
  executablePath: process.env.CHROME || '/usr/bin/google-chrome',
  headless: 'new',
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
  defaultViewport: { width: 412, height: 900 },
});

async function run(ctx, profileName, runName) {
  const page = await ctx.newPage();
  const cdp = await page.createCDPSession();
  await cdp.send('Network.enable');
  await cdp.send('Network.emulateNetworkConditions', { offline: false, ...profiles[profileName] });
  const reqs = new Map();
  cdp.on('Network.requestWillBeSent', (e) => { reqs.set(e.requestId, { url: e.request.url, start: e.timestamp }); });
  cdp.on('Network.responseReceived', (e) => {
    const r = reqs.get(e.requestId); if (!r) return;
    r.status = e.response.status; r.enc = (e.response.headers['content-encoding'] || e.response.headers['Content-Encoding'] || '-');
    r.cache = e.response.fromDiskCache || e.response.fromMemoryCache ? 'cache' : '';
  });
  cdp.on('Network.loadingFinished', (e) => { const r = reqs.get(e.requestId); if (r) { r.end = e.timestamp; r.bytes = e.encodedDataLength; } });
  cdp.on('Network.loadingFailed', (e) => { const r = reqs.get(e.requestId); if (r) { r.end = e.timestamp; r.failed = e.errorText; } });
  await page.evaluateOnNewDocument(() => {
    window.addEventListener('flutter-first-frame', () => { window.__ff = performance.now(); });
  });
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e).slice(0, 300)));
  page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text().slice(0, 300)); });

  const t0 = Date.now();
  await page.goto(baseUrl, { waitUntil: 'domcontentloaded', timeout: 120000 });
  let ready = null, ff = null, firstPaintVisible = null;
  const deadline = Date.now() + 150000;
  while (Date.now() < deadline) {
    const st = await page.evaluate(() => {
      const p = document.querySelector('flt-semantics-placeholder');
      if (p) p.click();
      const labels = [...document.querySelectorAll('flt-semantics')].map((n) => n.getAttribute('aria-label') || '').join('|');
      const loader = document.getElementById('vdp-loader');
      return { ff: window.__ff || null, labels, loader: !!loader };
    }).catch(() => null);
    if (st) {
      if (firstPaintVisible === null && st.loader) firstPaintVisible = Date.now() - t0;
      if (st.ff && ff === null) ff = Math.round(st.ff);
      if (/Next|Skip|Search citta|Tiếp|Bỏ qua/.test(st.labels)) { ready = Date.now() - t0; break; }
    }
    await sleep(200);
  }
  const t0s = Math.min(...[...reqs.values()].map((r) => r.start));
  const list = [...reqs.values()].filter((r) => !r.url.startsWith('data:'));
  const total = list.reduce((a, r) => a + (r.bytes || 0), 0);
  log(`## ${label} ${profileName} ${runName}: firstFrame=${ff}ms appReady=${ready}ms loaderShownAt=${firstPaintVisible ?? '-'}ms requests=${list.length} transferred=${(total / 1048576).toFixed(2)}MB`);
  const top = list.sort((a, b) => (b.bytes || 0) - (a.bytes || 0)).slice(0, 14);
  for (const r of top) {
    const u = r.url.replace(/^https?:\/\/[^/]+/, '');
    log(`   ${((r.bytes || 0) / 1024).toFixed(0).padStart(6)}KB  ${String(Math.round(((r.start - t0s)) * 1000)).padStart(6)}→${String(Math.round(((r.end || r.start) - t0s) * 1000)).padStart(6)}ms enc=${r.enc} ${r.cache || ''} ${r.failed || ''} ${r.url.includes('gstatic') ? '[gstatic] ' : ''}${u.slice(0, 90)}`);
  }
  for (const e of errors.slice(0, 5)) log('   ERR ' + e);
  await page.close();
}

for (const profile of ['4G', '3G']) {
  const ctx = await browser.createBrowserContext();
  await run(ctx, profile, 'cold');
  await run(ctx, profile, 'reopen');
  await ctx.close();
}
await Promise.race([browser.close(), sleep(5000)]);
process.exit(0);
