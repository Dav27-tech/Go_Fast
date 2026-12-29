import { Navigate, Outlet } from 'react-router-dom'
import { useAuth } from './useAuth'

export function RequireAdmin() {
  const { session, logout } = useAuth()
  if (!session) return <Navigate to="/login" replace />
  if (session.user.role !== 'admin') {
    return (
      <main className="access-denied">
        <div className="denied-card">
          <h1>Accès refusé</h1>
          <p>Ce compte ne dispose pas du rôle administrateur.</p>
          <button className="primary-button" onClick={logout}>Revenir à la connexion</button>
        </div>
      </main>
    )
  }
  return <Outlet />
}
