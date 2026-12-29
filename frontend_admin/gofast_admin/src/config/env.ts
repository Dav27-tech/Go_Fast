const configuredApiBaseUrl = import.meta.env.VITE_API_BASE_URL?.trim() || '/v1'

if (!configuredApiBaseUrl.startsWith('/') || configuredApiBaseUrl.startsWith('//')) {
  throw new Error('VITE_API_BASE_URL must be a same-origin path such as /v1')
}

export const appConfig = {
  apiBaseUrl: configuredApiBaseUrl.replace(/\/+$/, ''),
}
