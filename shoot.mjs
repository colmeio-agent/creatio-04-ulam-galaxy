import { createRequire } from 'module';
const require = createRequire('/root/creatio/bin/probe-layout.mjs');
const { chromium } = require('playwright');

const browser = await chromium.launch({ args: ['--no-sandbox'] });
const shots = [
  { path: 'shots/home.png',   viewport: { width: 1440, height: 900 } },
  { path: 'shots/mobile.png', viewport: { width: 390,  height: 844 } },
];
for (const s of shots) {
  const page = await browser.newPage({ viewport: s.viewport });
  await page.goto('file:///root/creatio/creatio-04-ulam-galaxy/dist/index.html?headless=1');
  await page.waitForFunction(
    () => (document.getElementById('report').textContent || '').length > 2,
    null, { timeout: 20000 }
  );
  await page.waitForTimeout(300);
  await page.screenshot({ path: s.path });
  const rep = await page.evaluate(() => document.getElementById('report').textContent);
  console.log(s.path, rep.slice(0, 260));
  await page.close();
}
await browser.close();
console.log('SHOTS OK');
