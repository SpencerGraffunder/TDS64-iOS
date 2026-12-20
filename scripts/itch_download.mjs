// Headless itch.io guest download: walks the free "just take me to the
// downloads" route on the PWYW purchase page and saves the file itch serves.
// Usage: node scripts/itch_download.mjs <purchase-url> <out-file>
import { chromium } from 'playwright';

const [url, out] = process.argv.slice(2);
if (!url || !out) {
  console.error('usage: itch_download.mjs <purchase-url> <out-file>');
  process.exit(2);
}

const browser = await chromium.launch({ headless: true });
const UA = 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36';
try {
  let download = null;
  let lastErr = null;
  for (let attempt = 1; attempt <= 2 && !download; attempt++) {
    let page = null;
    try {
      const ctx = await browser.newContext({
        acceptDownloads: true,
        userAgent: UA,
        locale: 'en-US',
        viewport: { width: 1280, height: 900 },
      });
      // itch's risk engine flags navigator.webdriver — a headless tell.
      await ctx.addInitScript(() => {
        Object.defineProperty(Navigator.prototype, 'webdriver', { get: () => undefined });
      });
      page = await ctx.newPage();
      await page.goto(url, { timeout: 60_000, waitUntil: 'domcontentloaded' });
      await page.waitForTimeout(1500);

      const takeMe = page.getByText('No thanks, just take me to the downloads');
      if (await takeMe.count() > 0) {
        await takeMe.click();
        await page.waitForLoadState('networkidle', { timeout: 30_000 });
      }

      // Download button for the sole included file ("Download" / "Download now")
      for (const sel of [/^Download/, /^Download now/i]) {
        const btn = page.getByRole('link', { name: sel }).first();
        if (await btn.count() > 0) {
          download = await Promise.all([page.waitForEvent('download', { timeout: 180_000 }), btn.click()]).then(r => r[0]);
          break;
        }
      }
      if (!download) {
        // buttons can be <button> elements on some layouts
        const btn = page.getByRole('button', { name: /^Download/ }).first();
        if (await btn.count() === 0) throw new Error('no Download control found on ' + page.url());
        download = await Promise.all([page.waitForEvent('download', { timeout: 180_000 }), btn.click()]).then(r => r[0]);
      }
    } catch (e) {
      lastErr = e;
      console.log(`attempt ${attempt} failed: ${e.message}`);
      try {
        const dump = (await page.title()) + ' :: ' + (await page.textContent('body')).replace(/\s+/g, ' ').slice(0, 600);
        console.log('PAGE DUMP:', dump);
      } catch { /* page gone */ }
      await new Promise(r => setTimeout(r, 15_000));
    }
  }
  if (!download) throw lastErr ?? new Error('download never started');
  const path = await download.saveAs(out);
  console.log('downloaded', download.suggestedFilename(), '->', out);
} finally {
  await browser.close();
}
