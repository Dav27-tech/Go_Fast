import { useState } from 'react'
import { NavLink, Outlet } from 'react-router-dom'
import { useAuth } from '../../features/auth/useAuth'
import { Icon, type IconName } from '../ui/Icon'

const primaryNavigation: { label: string; to: string; icon: IconName; end?: boolean }[] = [
  { label: 'Vue d’ensemble', to: '/', icon: 'grid', end: true },
  { label: 'Utilisateurs', to: '/users', icon: 'users' },
  { label: 'Conducteurs', to: '/drivers', icon: 'steering' },
  { label: 'Véhicules', to: '/vehicles', icon: 'car' },
  { label: 'Courses', to: '/trips', icon: 'route' },
]

const operationsNavigation: { label: string; to: string; icon: IconName }[] = [
  { label: 'Tarifs', to: '/fares', icon: 'settings' },
  { label: 'Paiements', to: '/payments', icon: 'wallet' },
  { label: 'Rapports', to: '/reports', icon: 'chart' },
]

export function AdminLayout() {
  const { session, sessionError, logout } = useAuth()
  const [sidebarOpen, setSidebarOpen] = useState(false)

  function closeSidebar() {
    setSidebarOpen(false)
  }

  return (
    <div className="dashboard">
      <aside id="admin-sidebar" className={`sidebar ${sidebarOpen ? 'open' : ''}`}>
        <div className="sidebar-brand">
          <img className="brand-logo" src="/gofast-logo.png" alt="" />
          <strong>GOFAST</strong>
        </div>
        <nav aria-label="Navigation principale">
          <p className="nav-label">Plateforme</p>
          {primaryNavigation.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              onClick={closeSidebar}
              className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
            >
              <Icon name={item.icon} /><span>{item.label}</span>
            </NavLink>
          ))}
          <p className="nav-label secondary">Opérations</p>
          {operationsNavigation.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              onClick={closeSidebar}
              className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
            >
              <Icon name={item.icon} /><span>{item.label}</span>
            </NavLink>
          ))}
          <p className="nav-label secondary">Compte</p>
          <NavLink
            to="/settings"
            onClick={closeSidebar}
            className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
          >
            <Icon name="settings" /><span>Paramètres</span>
          </NavLink>
        </nav>
        <button className="logout-button" onClick={logout}>
          <Icon name="logout" /><span>Déconnexion</span>
        </button>
      </aside>
      {sidebarOpen && <button className="sidebar-backdrop" aria-label="Fermer le menu" onClick={closeSidebar} />}
      <div className="main-shell">
        <header className="topbar">
          <button
            className="menu-button"
            aria-label="Ouvrir le menu"
            aria-controls="admin-sidebar"
            aria-expanded={sidebarOpen}
            onClick={() => setSidebarOpen(true)}
          >
            <Icon name="menu" />
          </button>
          <span className="topbar-label">Espace d’administration</span>
          <div className="profile-control">
            <div className="avatar">{session?.user.fullName.slice(0, 1).toUpperCase()}</div>
            <div><strong>{session?.user.fullName}</strong><span>Administrateur</span></div>
          </div>
        </header>
        <main className="content">
          {sessionError && (
            <div className="session-warning" role="alert">
              <strong>Renouvellement de session en attente</strong>
              <span>{sessionError}</span>
            </div>
          )}
          <Outlet />
        </main>
      </div>
    </div>
  )
}
