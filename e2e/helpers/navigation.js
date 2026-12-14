const { expect } = require('@playwright/test');

// Po zalogowaniu domyślnym widokiem jest To-Do. Przycisk wstecz na tym
// widoku (pusta historia) prowadzi do połączonej listy pasieczysk.
async function openApiariesList(page, english = false) {
  await page.getByRole('button', { name: english ? '← Back' : '← Powrót' }).click();
  await expect(page.getByText(english ? 'Your Apiaries' : 'Twoje Pasieczyska')).toBeVisible();
}

module.exports = { openApiariesList };
