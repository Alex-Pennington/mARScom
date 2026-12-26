// TEMPORARY: MAIN, the Out Box and its GUIDE page from the real core, in new:en and new:ste.
import { expect, test } from '@playwright/test';
import { API, line, open } from './core';

test.skip(process.env.GALE_REAL_MODE !== 'pair', 'disposable controller-free pair only');

for (const lang of ['en', 'ste']) {
  test(`zz pictures new:${lang}`, async ({ page }, info) => {
    const dir = `${info.project.outputDir}/../pictures`;
    expect((await line(API, { cmd: 'settings_set', key: 'screen-profile', value: `new:${lang}` })).ok).toBe(true);
    await open(page);
    await expect(page.locator('html')).toHaveAttribute('lang', lang);
    await page.waitForTimeout(800);
    await page.screenshot({ path: `${dir}/main.${lang}.png` });
    await page.keyboard.press('o');
    await expect(page.getByTestId('screen-MSG-OUTBOX')).toBeVisible();
    await page.waitForTimeout(500);
    await page.screenshot({ path: `${dir}/outbox.${lang}.png` });
    await page.keyboard.press('F1');
    const guide = page.getByTestId('guide-page');
    await expect(guide).toBeVisible();
    await page.waitForTimeout(800);
    console.log(`--- GUIDE new:${lang}\n${await guide.innerText()}\n--- end ${lang}`);
    await page.screenshot({ path: `${dir}/guide.${lang}.png` });
    for (const i of [1, 2, 3]) {
      await page.keyboard.press('PageDown');
      await page.waitForTimeout(300);
      await page.screenshot({ path: `${dir}/guide.${lang}.${i}.png` });
    }
    expect((await line(API, { cmd: 'settings_set', key: 'screen-profile', value: 'new:en' })).ok).toBe(true);
  });
}
