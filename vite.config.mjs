import { defineConfig } from 'vite';
import elmPlugin from 'vite-plugin-elm';
import tailwindcss from '@tailwindcss/vite';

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
    port: 3000,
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
