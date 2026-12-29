import { appConfig } from '../config/env'

type ApiErrorResponse = {
  error?: {
    code?: string
    message?: string
  }
}

export class ApiError extends Error {
  readonly status: number
  readonly code?: string

  constructor(message: string, status: number, code?: string) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
  }
}

async function request<T>(url: string, options: RequestInit): Promise<T> {
  const headers = new Headers(options.headers)
  if (options.body !== undefined && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json')
  }

  let response: Response
  try {
    response = await fetch(url, {
      ...options,
      headers,
    })
  } catch (error) {
    if (error instanceof TypeError) {
      throw new ApiError('Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.', 0)
    }
    throw error
  }

  const contentType = response.headers.get('content-type')
  const responseText: unknown = contentType?.includes('application/json')
    ? await response.json()
    : await response.text()

  if (!response.ok) {
    const apiError = typeof responseText === 'object' && responseText !== null && 'error' in responseText
      ? (responseText as ApiErrorResponse)
      : undefined
    throw new ApiError(
      apiError?.error?.message ?? `La requête a échoué (${response.status})`,
      response.status,
      apiError?.error?.code,
    )
  }

  return responseText as T
}

export function apiRequest<T>(path: string, options: RequestInit = {}): Promise<T> {
  return request(`${appConfig.apiBaseUrl}${path}`, options)
}

export function apiRequestAtRoot<T>(path: string, options: RequestInit = {}): Promise<T> {
  if (!path.startsWith('/') || path.startsWith('//')) {
    throw new Error('API path must be a same-origin absolute path.')
  }
  return request(path, options)
}
