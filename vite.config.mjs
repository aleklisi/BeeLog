import { defineConfig } from 'vite';
import elmPlugin from 'vite-plugin-elm';
import tailwindcss from '@tailwindcss/vite';

const worktree = process.cwd().split('/').pop();
const ports = {
  'BeeLog-agent-codex': 5174,
  'BeeLog-agent-agy': 5175,
  'BeeLog-agent-kilo': 5176,
  'BeeLog-agent-claude': 5177,
  'BeeLog-agent-opencode': 5178,
  'BeeLog': 3000,
};

export default defineConfig({
  plugins: [
    elmPlugin(),
    tailwindcss(),
    {
      name: 'html-transform',
      configureServer(server) {
        server.middlewares.use((req, res, next) => {
          if (req.headers.accept?.includes('text/html') && req.url?.startsWith('/')) {
            req.url = '/frontend/index.html';
          }
          next();
        });
      }
    }
  ],
  root: '.',
  server: {
    port: ports[worktree] || 3000,
    hmr: {
      overlay: false
    }
  },
  build: {
    outDir: 'dist',
    rollupOptions: {
      input: 'frontend/index.html'
    }
  }
});
