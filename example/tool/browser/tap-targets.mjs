import assert from 'node:assert/strict';
import { setTimeout } from 'node:timers/promises';
import { writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { devices } from 'playwright';

const viewport = { width: 360, height: 1100 };
const transactionId = 'TRX-004071';
const account = '8808 0012 3456 7890';
const clipboard = (page) => page.evaluate(() => navigator.clipboard.readText());
const waitForClipboard = (page, text) => page.waitForFunction(
  async (expected) => (await navigator.clipboard.readText()) === expected, text,
);

async function box(locator) {
  await locator.waitFor({ state: 'attached' });
  const rect = await locator.boundingBox();
  assert(rect, 'Missing Flutter semantics bounds');
  return rect;
}

async function tap(page, locator) {
  const { x, y, width, height } = await box(locator);
  await page.touchscreen.tap(x + width / 2, y + height / 2);
}

async function selectWord(page, point, word, screenshot, receipt = false) {
  const sentinel = 'rakit-browser-proof: before selection';
  await page.evaluate((text) => navigator.clipboard.writeText(text), sentinel);
  await page.mouse.move(point.x - 24, point.y);
  await page.mouse.move(point.x, point.y, { steps: 8 });
  await page.touchscreen.tap(point.x, point.y);
  if (receipt) {
    await page.waitForFunction((value) => document.querySelector('textarea[aria-label="ID transaksi"]')?.value === value, transactionId);
  }
  // Treat the focus tap and hold as separate gestures, past Flutter's
  // double-tap window (300 ms).
  await setTimeout(350);
  const copy = page.getByRole('button', { name: 'Salin', exact: true });
  const existing = await copy.evaluateAll((nodes) => nodes.map((node) => node.id));

  const input = await page.context().newCDPSession(page);
  try {
    await input.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [point] });
    // Hold past Flutter's long-press deadline; this is gesture input, not a UI wait.
    await setTimeout(850);
    await input.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  } finally {
    await input.detach();
  }
  const menuCopy = copy.and(page.locator(`*[id]${existing.map((id) => `:not([id="${id}"])`).join('')}`));
  await menuCopy.waitFor();
  await page.screenshot({ path: screenshot });
  assert.equal(await clipboard(page), sentinel, 'Selection gestures should not write to the clipboard');
  await tap(page, menuCopy);
  await waitForClipboard(page, word);
  await menuCopy.waitFor({ state: 'hidden' });
}

export default async function run({ browser, origin, output }) {
  const results = [];
  const failures = [];
  for (const scale of [100, 200]) {
    for (const variant of ['receipt-no-copy', 'receipt-copy', 'payment-code']) {
      const name = `${variant}-${scale}`;
      const receipt = variant.startsWith('receipt-');
      const withCopy = variant !== 'receipt-no-copy';
      const context = await browser.newContext({
        ...devices['Pixel 7'], viewport, deviceScaleFactor: 2,
        recordVideo: { dir: output, size: viewport },
      });
      try {
        await context.grantPermissions(['clipboard-read', 'clipboard-write'], { origin });
        const page = await context.newPage();
        const errors = [];
        page.on('pageerror', (error) => errors.push(error.message));
        page.on('console', (message) => {
          if (message.type() === 'error') errors.push(message.text());
        });
        page.setDefaultTimeout(7000);
        const url = new URL(origin);
        url.searchParams.set('specimen', receipt ? 'PaymentReceipt' : 'PaymentCode');
        if (!withCopy) url.searchParams.set('copy', 'off');
        await page.goto(url.href);
        const gallery = page.getByRole('tab', { name: 'Galeri', exact: true });
        await gallery.waitFor();
        assert(await page.evaluate(() => matchMedia('(pointer: coarse)').matches &&
          innerWidth === 360 && devicePixelRatio === 2), 'Expected touch emulation at 360 CSS px, DPR 2');
        await tap(page, gallery);
        await page.getByRole('tab', { name: 'Galeri', selected: true }).waitFor();
        await tap(page, page.getByRole('button', { name: 'Pengaturan tampilan' }));
        await page.getByRole('checkbox', { name: `${scale}%`, exact: true }).tap();
        await page.getByRole('checkbox', { name: `${scale}%`, checked: true }).waitFor();
        await page.touchscreen.tap(180, 30); // Dismiss the settings sheet via its scrim.
        await page.getByRole('checkbox', { name: `${scale}%` }).waitFor({ state: 'hidden' });

        const id = page.getByRole('textbox', { name: 'ID transaksi' });
        const byCode = (text) => page.getByText(text, { exact: true }).locator('xpath=ancestor-or-self::flt-semantics[1]');
        const targets = receipt
          ? [[variant, await box(id.locator('..'))]]
          : [
              ['code-no-copy', await box(byCode('TRX-DEMO-42'))],
              ['code-copy', await box(byCode(`Nomor virtual account ${account}`))],
              ['code-copy-button', await box(page.getByRole('button', { name: 'Salin', exact: true }))],
            ];
        for (const [target, { width, height }] of targets) {
          results.push({ target, scale, width, height });
          if (width < 48 || height < 48) failures.push(`${target} at ${scale}%: ${width}×${height} < 48×48 CSS px`);
        }
        await page.screenshot({ path: join(output, `${name}.png`) });

        // Keep semantics for measurement, but deliver gestures to Flutter's
        // canvas, not to the overlay's merged receipt textarea.
        await page.addStyleTag({ content: 'flt-semantics, flt-semantics * { pointer-events: none !important; }' });
        if (receipt) {
          const [, row] = targets[0];
          // The receipt moves the value below its label at large text.
          const point = scale === 200
            ? { x: row.x + 100, y: row.y + row.height - 20 }
            : { x: row.x + row.width - (withCopy ? 85 : 25), y: row.y + Math.min(22, row.height / 2) };
          await selectWord(page, point, '004071', join(output, `${name}-long-press.png`), true);
          results.push({ target: variant, scale, selection: '004071' });
        } else {
          for (const [index, word] of [[0, 'TRX'], [1, '8808']]) {
            const [target, rect] = targets[index];
            const x = rect.x + 18;
            const y = rect.y + Math.min(24, rect.height / 2);
            await selectWord(page, { x, y }, word, join(output, `${target}-${scale}-long-press.png`));
            results.push({ target, scale, selection: word });
          }
        }

        if (withCopy) {
          const [, rect] = receipt ? targets[0] : targets[2];
          // The receipt's merged semantics node has no standalone copy role.
          // Tap the trailing edge of the row, well inside the copy affordance.
          await page.touchscreen.tap(rect.x + rect.width - (receipt ? 10 : 4), rect.y + 24);
          const expected = receipt ? transactionId : account;
          await waitForClipboard(page, expected);
          results.push({ target: variant, scale, clipboard: expected });
          await page.screenshot({ path: join(output, `${name}-copied.png`) });
        }
        assert.deepEqual(errors, [], 'Unexpected browser console or page errors');
      } catch (error) {
        failures.push(`${name}: ${error.message}`);
      } finally {
        const [page] = context.pages();
        await context.close();
        if (page) {
          const video = page.video();
          await video.saveAs(join(output, `${name}.webm`));
          await video.delete();
        }
      }
    }
  }
  console.table(results);
  await writeFile(join(output, 'results.json'), `${JSON.stringify({ results, failures }, null, 2)}\n`);
  assert.deepEqual(failures, [], 'Browser gallery proof failed');
}
