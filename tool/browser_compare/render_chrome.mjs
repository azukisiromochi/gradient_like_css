// Renders each case in test/browser_compare/cases.json with headless
// Chromium, and saves the pixels as raw RGBA bytes, one file per case.
//
// Usage: node render_chrome.mjs <cases.json> <output folder>
import fs from 'node:fs';
import path from 'node:path';

import { chromium } from 'playwright';
import { PNG } from 'pngjs';

const [casesPath, outputDir] = process.argv.slice(2);
const cases = JSON.parse(fs.readFileSync(casesPath, 'utf8'));
fs.mkdirSync(outputDir, { recursive: true });

const browser = await chromium.launch({
  args: ['--force-color-profile=srgb'],
});
const page = await browser.newPage({
  viewport: { width: 800, height: 800 },
  deviceScaleFactor: 1,
});

for (const testCase of cases) {
  await page.setContent(
    '<!doctype html><html><body style="margin:0;background:#fff">' +
      `<div id="box" style="width:${testCase.width}px;` +
      `height:${testCase.height}px"></div></body></html>`,
  );
  await page.$eval(
    '#box',
    (box, css) => {
      box.style.backgroundImage = css;
      if (!box.style.backgroundImage) {
        throw new Error(`Chromium did not accept: ${css}`);
      }
    },
    testCase.css,
  );
  const screenshot = await page.screenshot({
    clip: { x: 0, y: 0, width: testCase.width, height: testCase.height },
  });
  const png = PNG.sync.read(screenshot);
  if (png.width !== testCase.width || png.height !== testCase.height) {
    throw new Error(`Wrong screenshot size for ${testCase.name}`);
  }
  fs.writeFileSync(path.join(outputDir, `${testCase.name}.rgba`), png.data);
}

console.log(`Rendered ${cases.length} cases with Chromium ${browser.version()}`);
await browser.close();
