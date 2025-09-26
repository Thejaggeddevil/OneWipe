import { test, expect } from '@playwright/test';

test('portal loads and shows core controls', async ({ page }) => {
  await page.goto('/');
  await expect(page.getByRole('button', { name: 'Generate PDF' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Verify' })).toBeVisible();
});