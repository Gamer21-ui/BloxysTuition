const { chromium } = require('playwright');
(async () => {
  const shots = JSON.parse(process.argv[2]);
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader','--enable-unsafe-swiftshader'] });
  const page = await browser.newPage({ viewport: { width: 1400, height: 900 }, deviceScaleFactor: 2 });
  page.on('console', m => console.log('console:', m.text()));
  page.on('pageerror', e => console.log('pageerror:', e.message));
  for (const s of shots) {
    await page.goto(`http://127.0.0.1:8765/render.html?f=${s.f}&cam=${encodeURIComponent(JSON.stringify(s.cam))}`);
    await page.waitForFunction('window.DONE === true', null, { timeout: 60000 });
    await page.screenshot({ path: s.out });
    console.log('saved', s.out);
  }
  await browser.close();
})();
