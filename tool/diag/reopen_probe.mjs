// Temporary diagnostic: open the web app, then "reopen" it in several ways
// (reload, new tab in same profile, with saved prefs) and report console
// errors / blank screens. Used only by .github/workflows/diag_web_reopen.yml.
import puppeteer from 'puppeteer-core';
import { PNG } from 'pngjs';
import fs from 'node:fs';

const [,, baseUrl, label] = process.argv;
const out = [];
const log = (s) => { out.push(s); console.log(s); fs.appendFileSync(`probe-${label}.txt`, s + '\n'); };

function analyse(buf) {
  const png = PNG.sync.read(Buffer.from(buf));
  const colors = new Map();
  for (let y = 0; y < png.height; y += 4) {
    for (let x = 0; x < png.width; x += 4) {
      const i = (png.width * y + x) << 2;
      const k = (png.data[i] >> 3) + ',' + (png.data[i + 1] >> 3) + ',' + (png.data[i + 2] >> 3);
      colors.set(k, (colors.get(k) || 0) + 1);
    }
  }
  const total = [...colors.values()].reduce((a, b) => a + b, 0);
  const top = [...colors.entries()].sort((a, b) => b[1] - a[1])[0];
  return { distinct: colors.size, dominant: top[0], dominantPct: Math.round(top[1] * 100 / total) };
}

const browser = await puppeteer.launch({
  executablePath: process.env.CHROME || '/usr/bin/google-chrome',
  headless: 'new',
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader', '--window-size=412,900'],
  defaultViewport: { width: 412, height: 900 },
});
const ctx = await browser.createBrowserContext();

let current = [];
function attach(page) {
  page.on('console', (m) => current.push(`[console.${m.type()}] ${m.text()}`.slice(0, 1500)));
  page.on('pageerror', (e) => current.push(`[pageerror] ${String(e && e.stack || e)}`.slice(0, 3000)));
  page.on('requestfailed', (r) => current.push(`[requestfailed] ${r.url()} ${r.failure()?.errorText}`));
  page.on('response', (r) => { if (r.status() >= 400) current.push(`[http ${r.status()}] ${r.url()}`); });
}

async function snap(page, name, waitMs = 20000) {
  await new Promise((r) => setTimeout(r, waitMs));
  const buf = await page.screenshot({ type: 'png' });
  fs.writeFileSync(`shots/${label}-${name}.png`, buf);
  let a;
  try { a = analyse(buf); } catch (e) { a = { distinct: -1, dominant: String(e), dominantPct: 0 }; }
  const dom = await page.evaluate(async () => ({
    flutterView: !!document.querySelector('flutter-view, flt-glass-pane'),
    sw: navigator.serviceWorker ? (await navigator.serviceWorker.getRegistrations()).map((r) => r.active?.scriptURL || '?') : [],
    controlled: !!(navigator.serviceWorker && navigator.serviceWorker.controller),
    ls: Object.keys(localStorage).filter((k) => k.startsWith('flutter.')).map((k) => k + '=' + localStorage.getItem(k).slice(0, 60)),
  })).catch((e) => ({ err: String(e) }));
  const blank = a.distinct >= 0 && a.distinct <= 3;
  log(`### ${label} / ${name}: ${blank ? 'BLANK' : 'rendered'} (distinct=${a.distinct}, dominant=${a.dominant} ${a.dominantPct}%)`);
  log('dom: ' + JSON.stringify(dom));
  const interesting = current.filter((l) => !/\[console\.(debug|verbose)\]/.test(l));
  for (const l of interesting.slice(0, 40)) log('  ' + l);
  if (interesting.length > 40) log(`  ... ${interesting.length - 40} more`);
  current = [];
}

fs.mkdirSync('shots', { recursive: true });
let page = await ctx.newPage();
attach(page);
await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
await snap(page, '1-first-open');
await page.reload({ waitUntil: 'domcontentloaded' });
await snap(page, '2-reload');
await page.close();
page = await ctx.newPage();
attach(page);
await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
await snap(page, '3-reopen-new-tab');

await page.evaluate(() => localStorage.setItem('flutter.vdp_onboarding_done', 'true'));
await page.reload({ waitUntil: 'domcontentloaded' });
await snap(page, '4-onboarded-reload');

for (const loc of ['en', 'si', 'zh', 'zh_TW', 'my', 'hi', 'ja', 'th', 'vi']) {
  await page.evaluate((l) => {
    localStorage.setItem('flutter.abhidhamma_content_locale', JSON.stringify(l));
    localStorage.setItem('flutter.abhidhamma_ui_locale', JSON.stringify(l));
  }, loc);
  await page.reload({ waitUntil: 'domcontentloaded' });
  await snap(page, `5-locale-${loc}`, 15000);
}

await browser.close();

