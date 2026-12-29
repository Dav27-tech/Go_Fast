import { createContext } from 'react'
import type { ProfileUpdate, Session, UserProfile } from './authApi'

export type AuthContextValue = {
  session: Session | null
  sessionError: string | null
  login: (email: string, password: string) => Promise<void>
  logout: () => void
  getProfile: () => Promise<UserProfile>
  updateProfile: (profile: ProfileUpdate) => Promise<UserProfile>
}

export const AuthContext = createContext<AuthContextValue | null>(null)
