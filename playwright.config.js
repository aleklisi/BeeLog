const { defineConfig } = require('@playwright/test');

const worktree = process.cwd().split('/').pop();
const ports = {
  'BeeLog-agent-codex': 5174,
  'BeeLog-agent-agy': 5175,
  'BeeLog-agent-kilo': 5176,
  'BeeLog-agent-claude': 5177,
  'BeeLog-agent-opencode': 5178,
  'BeeLog': 3000,
};
const port = process.env.VITE_PORT || process.env.PLAYWRIGHT_PORT || ports[worktree] || 3000;
const baseURL = process.env.PLAYWRIGHT_BASE_URL || `http://127.0.0.1:${port}`;

const isCI = !!process.env.CI;
const defaultWorkers = isCI ? 2 : 3;
const workers = process.env.PLAYWRIGHT_WORKERS
  ? Number(process.env.PLAYWRIGHT_WORKERS)
  : (process.env.PLAYWRIGHT_WORKERS_PERCENT || defaultWorkers);

module.exports = defineConfig({
  testDir: './e2e',
  timeout: 30000,
  fullyParallel: true,
  workers,
  use: {
    headless: true,
    baseURL,
  },
  webServer: isCI
    ? {
        command: `npm run preview -- --port ${port} --strictPort`,
        url: `${baseURL}/`,
        timeout: 120 * 1000,
        reuseExistingServer: false,
      }
    : {
        command: 'npm run dev',
        url: `${baseURL}/frontend/index.html`,
        timeout: 120 * 1000,
        reuseExistingServer: true,
      },
});
