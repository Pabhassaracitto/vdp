// Temporary diagnostic: drive the app through its semantics tree like a user
// (onboarding, tabs, a study module, settings), then reopen it and report
// console errors / blank screens.
import puppeteer from 'puppeteer-core';
import { PNG } from 'pngjs';
import fs from 'node:fs';

const [,, baseUrl, label] = process.argv;
const outFile = `probe-${label}.txt`;
fs.writeFileSync(outFile, '');
const log = (s) => { console.log(s); fs.appendFileSync(outFile, s + '\n'); };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function distinctColors(buf) {
  const png = PNG.sync.read(Buffer.from(buf));
  const colors = new Set();
  for (let y = 0; y < png.height; y += 4) for (let x = 0; x < png.width; x += 4) {
    const i = (png.width * y + x) << 2;
    colors.add((png.data[i] >> 3) + ',' + (png.data[i + 1] >> 3) + ',' + (png.data[i + 2] >> 3));
  }
  return colors.size;
}

const browser = await puppeteer.launch({
  executablePath: process.env.CHROME || '/usr/bin/google-chrome',
  headless: 'new',
  args: ['--no-sandbox', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'],
  defaultViewport: { width: 412, height: 900 },
});
const ctx = await browser.createBrowserContext();
let buffer = [];
function attach(page) {
  page.on('console', (m) => buffer.push(`[console.${m.type()}] ${m.text()}`.slice(0, 2500)));
  page.on('pageerror', (e) => buffer.push(`[pageerror] ${String(e && e.stack || e)}`.slice(0, 3000)));
  page.on('requestfailed', (r) => buffer.push(`[requestfailed] ${r.url()} ${r.failure()?.errorText}`));
  page.on('response', (r) => { if (r.status() >= 400) buffer.push(`[http ${r.status()}] ${r.url()}`); });
}

async function enableSemantics(page) {
  await page.evaluate(() => {
    const p = document.querySelector('flt-semantics-placeholder');
    if (p) p.click();
  });
  await sleep(1500);
}

async function labels(page) {
  return page.evaluate(() => {
    const out = [];
    for (const n of document.querySelectorAll('flt-semantics')) {
      const role = n.getAttribute('role') || '';
      const lab = (n.getAttribute('aria-label') || '').trim() || (n.childElementCount === 0 ? (n.textContent || '').trim() : '');
      if (lab) out.push((role ? role + ':' : '') + lab.replace(/\s+/g, ' ').slice(0, 60));
    }
    return out;
  });
}

async function tap(page, pattern, { last = false } = {}) {
  return page.evaluate((src, last) => {
    const re = new RegExp(src, 'i');
    const nodes = [...document.querySelectorAll('flt-semantics')].filter((n) => {
      const lab = (n.getAttribute('aria-label') || '') + ' ' + (n.childElementCount === 0 ? (n.textContent || '') : '');
      return re.test(lab);
    });
    const actionable = nodes.filter((n) => ['button', 'tab', 'link', 'menuitem', 'radio', 'checkbox', 'switch', 'option'].includes(n.getAttribute('role')) || n.hasAttribute('flt-tappable'));
    const pick = (actionable.length ? actionable : nodes);
    const n = last ? pick[pick.length - 1] : pick[0];
    if (!n) return null;
    n.click();
    return (n.getAttribute('aria-label') || n.textContent || '').slice(0, 60);
  }, pattern.source || String(pattern), last);
}

async function step(page, name, { wait = 3000, showLabels = true } = {}) {
  await sleep(wait);
  let colors = -1;
  try { colors = distinctColors(await page.screenshot({ type: 'png' })); } catch (e) { colors = -1; }
  log(`### ${label} / ${name}: ${colors >= 0 && colors <= 3 ? 'BLANK' : 'rendered'} (distinct=${colors})`);
  if (showLabels) {
    const l = await labels(page).catch((e) => ['labels failed ' + e]);
    log('  labels: ' + JSON.stringify(l.slice(0, 45)));
  }
  for (const b of buffer.slice(0, 30)) log('  ' + b);
  if (buffer.length > 30) log(`  ... ${buffer.length - 30} more`);
  buffer = [];
}

let page = await ctx.newPage();
attach(page);
await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
await sleep(18000);
await enableSemantics(page);
await step(page, '01-open');

// Onboarding: press the forward/skip button until home appears.
for (let i = 0; i < 6; i++) {
  const t = await tap(page, /bắt đầu|start|begin|get started|tiếp|next|bỏ qua|skip|done|xong/i, { last: true });
  log(`  tap onboarding -> ${t}`);
  if (!t) break;
  await sleep(1500);
}
await step(page, '02-after-onboarding');

for (const tab of [/Học|Study/, /Nhân Duyên|Conditions/, /Lộ Trình|Mind process|Vithi/, /Cài đặt|Settings/, /Bảng|Matrix/]) {
  const t = await tap(page, tab, { last: true });
  await step(page, `03-tab ${t}`, { wait: 2500 });
}

// Study: open the first module and look around.
await tap(page, /Học|Study/, { last: true });
await sleep(1500);
const m = await tap(page, /M1|Module 1|Bài 1|Cơ bản|Basics|Abhidhamma/i);
await step(page, `04-module ${m}`, { wait: 4000 });
const lesson = await tap(page, /Học|Learn|Lesson|Bài học/i);
await step(page, `05-lesson ${lesson}`, { wait: 3000 });
const listen = await tap(page, /Nghe|Listen|Play|Phát/i);
await step(page, `06-listen ${listen}`, { wait: 5000 });
await page.goBack().catch(() => {});

// Settings: try switching content language to Sinhala.
await tap(page, /Cài đặt|Settings/, { last: true });
await step(page, '07-settings', { wait: 2500 });
const lang = await tap(page, /Ngôn ngữ nội dung|Content language|nội dung/i);
await step(page, `08-content-lang ${lang}`, { wait: 2500 });
const si = await tap(page, /සිංහල|Sinhala/i);
await step(page, `09-si ${si}`, { wait: 5000 });

const ls = await page.evaluate(() => Object.keys(localStorage).filter((k) => k.startsWith('flutter.')).map((k) => k + '=' + localStorage.getItem(k).slice(0, 80)));
log('  localStorage: ' + JSON.stringify(ls));

// Reopen: close the tab, open a new one in the same profile.
await page.close();
page = await ctx.newPage();
attach(page);
await page.goto(baseUrl, { waitUntil: 'domcontentloaded' });
await sleep(20000);
await enableSemantics(page);
await step(page, '10-REOPEN');
await page.reload({ waitUntil: 'domcontentloaded' });
await sleep(20000);
await enableSemantics(page);
await step(page, '11-REOPEN-reload');
for (const tab of [/Học|Study|ඉගෙන/, /Cài đặt|Settings|සැකසුම්/]) {
  const t = await tap(page, tab, { last: true });
  await step(page, `12-reopen-tab ${t}`, { wait: 2500 });
}
await browser.close();
