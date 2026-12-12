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
try {
  const ctx = await browser.newContext({ acceptDownloads: true });
  const page = await ctx.newPage();
  await page.goto(url, { timeout: 60_000, waitUntil: 'domcontentloaded' });
  await page.waitForTimeout(1500);

  const takeMe = page.getByText('No thanks, just take me to the downloads');
  if (await takeMe.count() > 0) {
    await takeMe.click();
    await page.waitForLoadState('networkidle', { timeout: 30_000 });
  }

  // Download button for the sole included file ("Download" / "Download now")
  let download = null;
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

  const path = await download.saveAs(out);
  console.log('downloaded', download.suggestedFilename(), '->', out);
} finally {
  await browser.close();
}
