import { type ReactNode, useCallback, useEffect, useRef, useState } from 'react'
import { ApiError } from '../../services/apiClient'
import { authApi, type ProfileUpdate, type Session } from './authApi'
import { AuthContext } from './AuthContext'

function errorMessage(error: unknown): string {
  return error instanceof Error ? error.message : 'Une erreur inattendue est survenue.'
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null)
  const [sessionError, setSessionError] = useState<string | null>(null)
  const sessionRef = useRef<Session | null>(null)
  const refreshPromiseRef = useRef<Promise<Session> | null>(null)
  const refreshGenerationRef = useRef(0)

  const setCurrentSession = useCallback((next: Session | null) => {
    sessionRef.current = next
    setSession(next)
  }, [])

  const logout = useCallback(() => {
    setSessionError(null)
    refreshGenerationRef.current += 1
    refreshPromiseRef.current = null
    setCurrentSession(null)
  }, [setCurrentSession])

  const refreshSession = useCallback((): Promise<Session> => {
    const current = sessionRef.current
    if (!current) {
      return Promise.reject(new ApiError('La session a expiré. Veuillez vous reconnecter.', 401))
    }
    if (refreshPromiseRef.current) return refreshPromiseRef.current
    const generation = ++refreshGenerationRef.current

    const pending = authApi.refresh(current.tokens.refreshToken)
      .then(({ data }) => {
        if (sessionRef.current?.tokens.refreshToken !== current.tokens.refreshToken) {
          throw new ApiError('La session a été fermée.', 401)
        }
        if (data.user.role !== 'admin') {
          logout()
          throw new ApiError('Ce compte ne dispose plus du rôle administrateur.', 403, 'ADMIN_ROLE_REQUIRED')
        }
        const refreshed = { ...data, user: { ...current.user, ...data.user } }
        setCurrentSession(refreshed)
        setSessionError(null)
        return refreshed
      })
      .catch((error: unknown) => {
        if (
          error instanceof ApiError &&
          error.status === 401 &&
          sessionRef.current?.tokens.refreshToken === current.tokens.refreshToken
        ) {
          logout()
        }
        throw error
      })
      .finally(() => {
        if (refreshGenerationRef.current === generation) refreshPromiseRef.current = null
      })
    refreshPromiseRef.current = pending
    return pending
  }, [logout, setCurrentSession])

  const authenticatedRequest = useCallback(async <T,>(request: (accessToken: string) => Promise<T>): Promise<T> => {
    const current = sessionRef.current
    if (!current) throw new ApiError('La session a expiré. Veuillez vous reconnecter.', 401)

    try {
      return await request(current.tokens.accessToken)
    } catch (error) {
      if (!(error instanceof ApiError) || error.status !== 401) throw error
      const refreshed = await refreshSession()
      return request(refreshed.tokens.accessToken)
    }
  }, [refreshSession])

  const getProfile = useCallback(async () => {
    const result = await authenticatedRequest((accessToken) => authApi.getProfile(accessToken))
    if (result.data.role !== 'admin') {
      logout()
      throw new ApiError('Ce compte ne dispose pas du rôle administrateur.', 403, 'ADMIN_ROLE_REQUIRED')
    }
    const current = sessionRef.current
    if (current) setCurrentSession({ ...current, user: result.data })
    setSessionError(null)
    return result.data
  }, [authenticatedRequest, logout, setCurrentSession])

  const updateProfile = useCallback(async (profile: ProfileUpdate) => {
    const result = await authenticatedRequest((accessToken) => authApi.updateProfile(accessToken, profile))
    if (result.data.role !== 'admin') {
      logout()
      throw new ApiError('Ce compte ne dispose pas du rôle administrateur.', 403, 'ADMIN_ROLE_REQUIRED')
    }
    const current = sessionRef.current
    if (current) setCurrentSession({ ...current, user: result.data })
    setSessionError(null)
    return result.data
  }, [authenticatedRequest, logout, setCurrentSession])

  const login = useCallback(async (email: string, password: string) => {
    const { data } = await authApi.loginAdmin(email, password)
    if (data.user.role !== 'admin') {
      throw new ApiError('Ce compte ne dispose pas du rôle administrateur.', 403, 'ADMIN_ROLE_REQUIRED')
    }
    const profile = await authApi.getProfile(data.tokens.accessToken)
    if (profile.data.role !== 'admin') {
      throw new ApiError('Ce compte ne dispose pas du rôle administrateur.', 403, 'ADMIN_ROLE_REQUIRED')
    }
    setSessionError(null)
    setCurrentSession({ ...data, user: profile.data })
  }, [setCurrentSession])

  useEffect(() => {
    if (!session) return
    let timer: number
    const refresh = () => {
      void refreshSession().catch((error: unknown) => {
        if (!sessionRef.current || (error instanceof ApiError && error.status === 401)) return
        setSessionError(errorMessage(error))
        timer = window.setTimeout(refresh, 15_000)
      })
    }
    timer = window.setTimeout(refresh, Math.max(0, (session.tokens.expiresIn - 60) * 1000))
    return () => window.clearTimeout(timer)
  }, [refreshSession, session])

  return (
    <AuthContext.Provider value={{ session, sessionError, login, logout, getProfile, updateProfile }}>
      {children}
    </AuthContext.Provider>
  )
}
