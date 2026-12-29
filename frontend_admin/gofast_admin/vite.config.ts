import react from '@vitejs/plugin-react'
import { defineConfig, loadEnv } from 'vite'

export default defineConfig(({ command, mode }) => {
  const env = loadEnv(mode, process.cwd(), '')
  const proxyTarget = env.VITE_API_PROXY_TARGET
  if (command === 'serve' && !proxyTarget) {
    throw new Error('VITE_API_PROXY_TARGET is required. Copy .env.example to .env.local.')
  }

  return {
    plugins: [react()],
    server: {
      proxy: proxyTarget
        ? {
            '/v1': {
              target: proxyTarget,
              changeOrigin: true,
            },
            '/health': {
              target: proxyTarget,
              changeOrigin: true,
            },
          }
        : undefined,
    },
  }
})
