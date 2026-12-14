async function dismissConsentIfVisible(page) {
  const consentButton = page.getByRole('button', { name: 'Tylko niezbędne' });
  if (await consentButton.isVisible().catch(() => false)) await consentButton.click();
}

async function installE2ESession(page) {
  await page.addInitScript(() => {
    window.__E2E__ = true;
    if (!sessionStorage.getItem('__PRESERVE_LANGUAGE__')) localStorage.setItem('beelog_language', 'pl');
  });
  await page.route('https://accounts.google.com/gsi/client', route => route.fulfill({
    status: 200,
    contentType: 'application/javascript',
    body: 'window.google = { accounts: { id: { initialize() {}, renderButton(container, config) { const button = document.createElement("button"); button.type = "button"; button.dataset.testid = "google-signin-button"; button.textContent = config.locale === "en" ? "Sign in with Google" : "Zaloguj przez Google"; container.replaceChildren(button); } } } };'
  }));
  await page.goto('/');
  await dismissConsentIfVisible(page);
}

async function signIn(page, { uid, email }) {
  await page.evaluate(({ uid, email }) => window.app.ports.authStateChanged.send({ uid, email }), { uid, email });
}

async function resetE2EState(page) {
  await page.evaluate(() => localStorage.removeItem('__E2E_STATE__'));
  await page.reload();
}

module.exports = { dismissConsentIfVisible, installE2ESession, signIn, resetE2EState };
