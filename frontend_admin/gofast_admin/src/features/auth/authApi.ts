import { apiRequest } from '../../services/apiClient'

export type UserProfile = {
  id: string
  fullName: string
  phone: string | null
  email: string | null
  language: string
  role: string
  status?: string
  createdAt?: string
  updatedAt?: string
}

export type ProfileUpdate =
  | { fullName: string; language?: 'fr' | 'en' }
  | { fullName?: string; language: 'fr' | 'en' }

type SessionUser = Pick<UserProfile, 'id' | 'fullName' | 'phone' | 'email' | 'language' | 'role'>

export type Session = {
  user: SessionUser | UserProfile
  tokens: {
    accessToken: string
    refreshToken: string
    tokenType: 'Bearer'
    expiresIn: number
    refreshExpiresIn: number
  }
}

export const authApi = {
  loginAdmin(email: string, password: string) {
    return apiRequest<{ data: Session }>(
      '/auth/admin/login',
      { method: 'POST', body: JSON.stringify({ email, password }) },
    )
  },

  refresh(refreshToken: string) {
    return apiRequest<{ data: Session }>(
      '/auth/refresh',
      { method: 'POST', body: JSON.stringify({ refreshToken }) },
    )
  },

  getProfile(accessToken: string) {
    return apiRequest<{ data: UserProfile }>('/users/me', {
      headers: { Authorization: `Bearer ${accessToken}` },
    })
  },

  updateProfile(accessToken: string, profile: ProfileUpdate) {
    return apiRequest<{ data: UserProfile }>('/users/me', {
      method: 'PATCH',
      headers: { Authorization: `Bearer ${accessToken}` },
      body: JSON.stringify(profile),
    })
  },
}
