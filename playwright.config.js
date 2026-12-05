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
const baseURL = process.env.PLAYWRIGHT_BASE_URL || `http://localhost:${port}`;

module.exports = defineConfig({
  testDir: './e2e',
  timeout: 30000,
  workers: 1,
  use: {
    headless: true,
    baseURL,
  },
  webServer: {
    command: 'npm run dev',
    url: `${baseURL}/frontend/index.html`,
    timeout: 120 * 1000,
    reuseExistingServer: !process.env.CI,
  },
});
