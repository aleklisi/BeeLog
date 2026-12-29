const { test, expect } = require('@playwright/test');

const GSI_URL = 'https://accounts.google.com/gsi/client';
const GSI_STUB = 'window.google = { accounts: { id: { initialize() {}, renderButton(container) { const btn = document.createElement("button"); btn.type = "button"; btn.dataset.testid = "google-signin-button"; btn.textContent = "Zaloguj przez Google"; container.replaceChildren(btn); } } } };';

test.describe('Lighthouse v3 mobile performance', { annotation: [{ type: 'openspec', description: 'openspec/changes/lighthouse-v3-mobile-performance/specs/lighthouse-v3-mobile-performance/spec.md' }] }, () => {
  test('public landing renders without auth gate, GSI, Firestore, or Analytics', async ({ page }) => {
    const requests = [];
    page.on('request', (req) => requests.push(req.url()));
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: false, decidedAt: new Date().toISOString() }));
    });
    await page.goto('/');
    await expect(page.getByTestId('public-login-button')).toBeVisible();
    await expect(page.getByTestId('auth-loading-placeholder')).toHaveCount(0);
    await expect(page.locator('#google-signin-button')).toHaveCount(0);

    expect(requests.some((u) => u.includes('accounts.google.com/gsi/client'))).toBe(false);
    expect(requests.some((u) => u.includes('__/auth/iframe'))).toBe(false);
    expect(requests.some((u) => u.includes('apis.google.com/js/api.js'))).toBe(false);
    expect(requests.some((u) => u.includes('relyingparty/getProjectConfig'))).toBe(false);
    expect(requests.some((u) => u.includes('googletagmanager.com/gtag/js'))).toBe(false);
    expect(requests.some((u) => /\/assets\/firebase-firestore-/.test(u))).toBe(false);
    expect(requests.some((u) => /\/assets\/firebase-analytics-/.test(u))).toBe(false);
  });

  test('authenticated /panel/ustawienia preserves Settings route and avoids GSI, iframe, Trello, apiaries, and queen rearing loads', async ({ page }) => {
    const requests = [];
    page.on('request', (req) => requests.push(req.url()));
    await page.route(GSI_URL, (route) => route.fulfill({ status: 200, contentType: 'application/javascript', body: GSI_STUB }));
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: false, decidedAt: new Date().toISOString() }));
      localStorage.setItem('__E2E_AUTH__', JSON.stringify({ uid: 'lh-v3-user', email: 'lhv3@beelog.test' }));
      localStorage.removeItem('__E2E_STATE__');
    });

    await page.goto('/panel/ustawienia');
    await expect(page.getByRole('heading', { name: '⚙️ Ustawienia' })).toBeVisible();
    await expect(page.getByTestId('settings-tab-public-profile')).toBeVisible();
    await expect(page.locator('#google-signin-button')).toHaveCount(0);

    // Wait a moment to ensure no stray background module loads occur
    await page.waitForTimeout(300);

    expect(requests.some((u) => u.includes('accounts.google.com/gsi/client'))).toBe(false);
    expect(requests.some((u) => u.includes('__/auth/iframe'))).toBe(false);
    expect(requests.some((u) => u.includes('apis.google.com/js/api.js'))).toBe(false);
    expect(requests.some((u) => u.includes('relyingparty/getProjectConfig'))).toBe(false);
    expect(requests.some((u) => u.includes('api.trello.com'))).toBe(false);
    expect(requests.some((u) => u.includes('googletagmanager.com/gtag/js'))).toBe(false);

    // Route-specific modules: settings & publicProfile loaded, unrelated feature modules NOT loaded
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/settings\.mjs|assets\/settings-)/.test(u))).toBe(true);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/publicProfile\.mjs|assets\/publicProfile-)/.test(u))).toBe(true);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/apiaries\.mjs|assets\/apiaries-)/.test(u))).toBe(false);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/queenRearing\.mjs|assets\/queenRearing-)/.test(u))).toBe(false);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/hives\.mjs|assets\/hives-)/.test(u))).toBe(false);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/uliki\.mjs|assets\/uliki-)/.test(u))).toBe(false);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/notes\.mjs|assets\/notes-)/.test(u))).toBe(false);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/trello\.mjs|assets\/trello-)/.test(u))).toBe(false);

    // Switching tabs inside Settings must still not load apiaries or queenRearing
    await page.getByTestId('settings-tab-general').click();
    await page.getByTestId('settings-tab-commercial-apiaries').click();
    await page.waitForTimeout(200);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/apiaries\.mjs|assets\/apiaries-)/.test(u))).toBe(false);
    expect(requests.some((u) => /\/(?:frontend\/src\/js\/queenRearing\.mjs|assets\/queenRearing-)/.test(u))).toBe(false);
    expect(requests.some((u) => u.includes('api.trello.com'))).toBe(false);
  });

  test('unauthenticated /panel/ustawienia loads GSI only after resolving to login view', async ({ page }) => {
    const requests = [];
    page.on('request', (req) => requests.push(req.url()));
    await page.route(GSI_URL, (route) => route.fulfill({ status: 200, contentType: 'application/javascript', body: GSI_STUB }));
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: false, decidedAt: new Date().toISOString() }));
      localStorage.removeItem('__E2E_AUTH__');
    });

    await page.goto('/panel/ustawienia');
    await expect(page.getByTestId('google-signin-button')).toBeVisible();
    expect(requests.some((u) => u.includes('accounts.google.com/gsi/client'))).toBe(true);
    expect(requests.some((u) => u.includes('__/auth/iframe'))).toBe(false);
  });

  test('deferred analytics queues pre-idle events and skips init when consent is revoked before idle', async ({ page }) => {
    // Capture requestIdleCallback so we can assert pre-idle state deterministically
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: true, decidedAt: new Date().toISOString() }));
      localStorage.setItem('__E2E_AUTH__', JSON.stringify({ uid: 'lh-v3-analytics', email: 'analytics@beelog.test' }));
      window.__deferredIdleCallbacks = [];
      window.requestIdleCallback = (cb) => {
        window.__deferredIdleCallbacks.push(cb);
        return window.__deferredIdleCallbacks.length;
      };
      window.cancelIdleCallback = (id) => {
        window.__deferredIdleCallbacks[id - 1] = null;
      };
    });

    await page.goto('/panel/ustawienia');
    await expect(page.getByRole('heading', { name: '⚙️ Ustawienia' })).toBeVisible();

    // Before idle fires: analytics must NOT be initialized and gtag/js must NOT be present
    const stateBeforeIdle = await page.evaluate(() => window.__beelogAnalyticsState);
    expect(stateBeforeIdle).toEqual({ initialized: false, collectionEnabled: false });
    expect(await page.locator('script[src*="googletagmanager.com/gtag/js"]').count()).toBe(0);

    // Ensure lazy settings module finishes initial load before changing language
    await page.waitForLoadState('networkidle');

    // Trigger real Elm analytics events & user property updates before idle
    await page.getByTestId('settings-tab-general').click();
    await expect(page.getByTestId('language-select')).toHaveValue('pl');
    await page.getByTestId('language-select').selectOption('en');
    await expect(page.getByTestId('language-select')).toHaveValue('en');
    await page.getByTestId('main-menu-toggle').click();
    await page.getByTestId('menu-todo').click();

    // Wait two frames so requestAnimationFrame registers the idle callback
    await page.evaluate(() => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r))));
    expect(await page.evaluate(() => window.__beelogAnalyticsState)).toEqual({ initialized: false, collectionEnabled: false });

    // Now flush idle callback -> analytics initializes and delivers queued events in order
    await page.evaluate(() => {
      const cbs = window.__deferredIdleCallbacks.splice(0);
      cbs.forEach((cb) => typeof cb === 'function' && cb({ didTimeout: false, timeRemaining: () => 50 }));
    });
    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsState)).toEqual({
      initialized: true,
      collectionEnabled: true
    });
    const eventsAfterIdle = await page.evaluate(() => window.__beelogAnalyticsEvents);
    expect(eventsAfterIdle.some((e) => e.eventName === 'app_section_view' && e.params.screen_name === 'todo')).toBe(true);
    expect(await page.evaluate(() => window.__beelogAnalyticsUserProperties()?.app_language)).toBe('en');
  });

  test('revoking consent before idle prevents analytics initialization', async ({ page }) => {
    const requests = [];
    page.on('request', (req) => requests.push(req.url()));
    await page.addInitScript(() => {
      window.__E2E__ = true;
      localStorage.setItem('beelog_language', 'pl');
      localStorage.setItem('beelog_consent', JSON.stringify({ necessary: true, analytics: true, decidedAt: new Date().toISOString() }));
      localStorage.setItem('__E2E_AUTH__', JSON.stringify({ uid: 'lh-v3-revoke', email: 'revoke@beelog.test' }));
      window.__deferredIdleCallbacks = [];
      window.requestIdleCallback = (cb) => {
        window.__deferredIdleCallbacks.push(cb);
        return window.__deferredIdleCallbacks.length;
      };
      window.cancelIdleCallback = (id) => {
        window.__deferredIdleCallbacks[id - 1] = null;
      };
    });

    await page.goto('/panel/ustawienia');
    await expect(page.getByRole('heading', { name: '⚙️ Ustawienia' })).toBeVisible();
    await page.getByTestId('settings-tab-general').click();
    await page.getByTestId('analytics-toggle').click();

    await expect.poll(async () => page.evaluate(() => window.__beelogAnalyticsState)).toEqual({
      initialized: false,
      collectionEnabled: false
    });
    expect(requests.some((u) => u.includes('googletagmanager.com/gtag/js'))).toBe(false);
    expect(await page.evaluate(() => window.__beelogAnalyticsEvents)).toEqual([]);
  });
});
