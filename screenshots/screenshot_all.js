// Screenshot the running Hábitos web build for every primary tab.
// Connects to a headless Chrome via CDP, clicks each nav destination,
// captures the viewport.
//
// Usage:
//   1. cd build/web && python3 -m http.server 9876
//   2. node screenshots/screenshot_all.js
//
// Outputs go to screenshots/ in the project root.

const puppeteer = require('puppeteer-core');
const fs = require('fs');
const path = require('path');

const URL_BASE = 'http://localhost:9876/';
const URL = URL_BASE + '?skip_welcome=1';
const OUT = path.resolve(__dirname, '..', 'screenshots');

const W = 411, H = 891;
// Bottom NavigationBar sits at the bottom. With 6 destinations the
// bars are evenly spaced across W. Y is near the bottom — ~40 dp up
// from H so the tap lands on the icon row, not the bar's bottom edge.
const NAV_Y = H - 40;
const navXFor = (index) => Math.round(((index + 0.5) * W) / 6);

const tabs = [
  { name: '01_welcome' },
  { name: '02_home' },
  { name: '03_calendar',  click: { x: navXFor(1), y: NAV_Y } },
  { name: '04_readings',  click: { x: navXFor(2), y: NAV_Y } },
  { name: '05_profile',   click: { x: navXFor(3), y: NAV_Y } },
  { name: '06_saint',     click: { x: navXFor(4), y: NAV_Y } },
  { name: '07_lectio',    click: { x: navXFor(5), y: NAV_Y } },
];

async function sleep(ms) { return new Promise((r) => setTimeout(r, ms)); }

async function tap(page, x, y) {
  // Flutter web requires a real DOM pointer event sequence.
  // page.mouse.click works for buttons in the renderer, but the
  // MaterialApp landing-page button sometimes needs a faster
  // single-pointer approach via dispatchEvent at the canvas level.
  await page.mouse.move(x, y);
  await page.mouse.down();
  await sleep(50);
  await page.mouse.up();
}

async function main() {
  if (!fs.existsSync(OUT)) fs.mkdirSync(OUT, { recursive: true });
  const browser = await puppeteer.launch({
    executablePath: '/usr/bin/google-chrome',
    headless: true,
    args: ['--no-sandbox', '--disable-gpu', '--hide-scrollbars'],
  });
  const page = await browser.newPage();
  await page.setViewport({ width: W, height: H, deviceScaleFactor: 2 });

  // 00_welcome: actual welcome screen (no skip).
  await page.goto(URL_BASE, { waitUntil: 'networkidle0', timeout: 30000 });
  await sleep(2500);
  await page.screenshot({
    path: path.join(OUT, '00_welcome.png'),
    fullPage: false,
  });
  console.log('saved 00_welcome.png');

  // The rest: skip welcome and tab through.
  await page.goto(URL, { waitUntil: 'networkidle0', timeout: 30000 });
  await sleep(2500);

  await page.screenshot({
    path: path.join(OUT, '01_welcome.png'),
    fullPage: false,
  });
  console.log('saved 01_welcome.png (home, from skip)');

  for (const y of [640, 670, 700]) {
    await tap(page, W / 2, y);
    await sleep(1200);
  }
  await sleep(1500);

  for (const tab of tabs.slice(1)) {
    if (tab.click) {
      await tap(page, tab.click.x, tab.click.y);
      await sleep(2200);
    }
    const file = path.join(OUT, tab.name + '.png');
    await page.screenshot({ path: file, fullPage: false });
    console.log('saved', file);
  }

  await browser.close();
}

main().catch((e) => { console.error(e); process.exit(1); });
