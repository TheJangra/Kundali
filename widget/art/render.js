// Rasterises art/svg/*.svg to transparent PNGs inside the asset catalog.
const { chromium } = require('playwright');
const fs = require('fs'), path = require('path');
const [svgDir, assets, ...names] = process.argv.slice(2);
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 360, height: 432 } });
  for (const n of names) {
    await page.setContent(`<style>html,body{margin:0}svg{display:block}</style>${fs.readFileSync(path.join(svgDir, n + '.svg'), 'utf8')}`);
    await page.screenshot({ path: path.join(assets, n + '.imageset', n + '.png'), omitBackground: true });
  }
  await browser.close();
})();
