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
    host: '127.0.0.1',
    port: ports[worktree] || 3000,
    hmr: {
      overlay: false
    }
  },
  build: {
    outDir: 'dist',
    sourcemap: true,
    chunkSizeWarningLimit: 1500,
    rolldownOptions: {
      input: 'frontend/index.html',
      output: {
        codeSplitting: {
          groups: [
            {
              name: 'firebase-core',
              test: /node_modules[\\/](?:@firebase[\\/](?:app|util|component|logger)|firebase[\\/]app|idb|tslib)[\\/]/,
              priority: 50
            },
            {
              name: 'firebase-firestore',
              test: /node_modules[\\/](?:@firebase[\\/](?:firestore|webchannel-wrapper)|firebase[\\/]firestore|re2js)[\\/]/,
              priority: 40
            },
            {
              name: 'firebase-auth',
              test: /node_modules[\\/](?:@firebase[\\/]auth|firebase[\\/]auth)[\\/]/,
              priority: 30
            },
            {
              name: 'firebase-analytics',
              test: /node_modules[\\/](?:@firebase[\\/](?:analytics|installations)|firebase[\\/]analytics)[\\/]/,
              priority: 30
            },
            {
              name: 'firebase',
              test: /node_modules[\\/](?:firebase|@firebase)[\\/]/,
              priority: 20
            },
            {
              name: 'leaflet',
              test: /node_modules[\\/]leaflet[\\/]/,
              priority: 15
            },
            {
              name: 'markdown',
              test: /node_modules[\\/](?:marked|dompurify)[\\/]/,
              priority: 15
            },
            {
              name: 'vendor',
              test: /node_modules[\\/]/,
              priority: 10
            }
          ]
        }
      }
    }
  }
});
