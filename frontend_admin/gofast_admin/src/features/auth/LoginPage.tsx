import { type FormEvent, useState } from 'react'
import { useNavigate, useSearchParams } from 'react-router-dom'
import { useAuth } from './useAuth'

export function LoginPage() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [searchParams] = useSearchParams()
  const navigate = useNavigate()
  const { login } = useAuth()

  async function submitLogin(event: FormEvent) {
    event.preventDefault()
    setError('')
    if (!email.trim() || !password) {
      setError('Entrez votre adresse e-mail et votre mot de passe.')
      return
    }
    setLoading(true)
    try {
      await login(email.trim(), password)
      navigate('/', { replace: true })
    } catch (loginError) {
      setError(loginError instanceof Error ? loginError.message : 'Connexion impossible.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <main className="login-page">
      <section className="login-brand" aria-label="GOFAST">
        <div className="brand-row"><img className="brand-logo" src="/gofast-logo.png" alt="" /><strong>GOFAST</strong></div>
        <div className="brand-copy"><span>Administration</span><h1>La mobilité urbaine, maîtrisée.</h1><p>Gérez les opérations de transport avec une vue claire et sécurisée.</p></div>
      </section>
      <section className="login-panel">
        <div className="login-card">
          <div className="mobile-brand"><img className="brand-logo" src="/gofast-logo.png" alt="" /><strong>GOFAST</strong></div>
          <div className="login-heading"><span className="eyebrow">Espace administrateur</span><h2>Connexion</h2><p>Connectez-vous avec votre adresse e-mail et votre mot de passe administrateur.</p></div>
          {searchParams.get('access') === 'denied' && <div className="alert" role="alert">Ce compte n’a pas accès à l’administration.</div>}
          {error && <div className="alert" role="alert">{error}</div>}
          <form onSubmit={submitLogin} className="login-form">
            <label htmlFor="email">Adresse e-mail</label>
            <input id="email" className="phone-input" name="email" type="email" autoComplete="username" placeholder="admin@gofast.dev" value={email} onChange={(event) => setEmail(event.target.value)} required />
            <label htmlFor="password">Mot de passe</label>
            <input id="password" className="phone-input" name="password" type="password" autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} required />
            <button className="primary-button" disabled={loading || !email.trim() || !password}>{loading ? 'Connexion…' : 'Se connecter'}</button>
          </form>
          <p className="login-footer">Seuls les comptes administrateurs peuvent accéder à cet espace.</p>
        </div>
      </section>
    </main>
  )
}
