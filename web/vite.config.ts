/// <reference types="vitest" />
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    // The browser talks to /api on the same origin; the dev server forwards it to Spring Boot.
    proxy: { '/api': 'http://localhost:8080' },
  },
  test: { environment: 'jsdom', setupFiles: './src/test-setup.ts', globals: true },
});
