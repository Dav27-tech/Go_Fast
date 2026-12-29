import { useEffect, useState } from 'react'
import { apiRequestAtRoot } from '../../services/apiClient'

type ApiHealth = {
  status: string
  service: string
}

type HealthState =
  | { kind: 'checking' }
  | { kind: 'available' }
  | { kind: 'unavailable'; message: string }

export function ApiHealthStatus() {
  const [health, setHealth] = useState<HealthState>({ kind: 'checking' })

  useEffect(() => {
    let active = true
    apiRequestAtRoot<ApiHealth>('/health')
      .then((response) => {
        if (!active) return
        if (response.status === 'ok' && response.service === 'gofast-api') {
          setHealth({ kind: 'available' })
        } else {
          setHealth({ kind: 'unavailable', message: 'Réponse de santé inattendue.' })
        }
      })
      .catch((error: unknown) => {
        if (!active) return
        setHealth({
          kind: 'unavailable',
          message: error instanceof Error ? error.message : 'L’API ne répond pas.',
        })
      })

    return () => {
      active = false
    }
  }, [])

  return (
    <aside className={`api-health api-health--${health.kind}`} aria-live="polite">
      <span className="api-health__indicator" aria-hidden="true" />
      <div>
        <strong>
          {health.kind === 'checking'
            ? 'Vérification de l’API…'
            : health.kind === 'available'
              ? 'API joignable'
              : 'API indisponible'}
        </strong>
        <span>
          {health.kind === 'unavailable'
            ? health.message
            : 'Contrôle HTTP /health uniquement'}
        </span>
      </div>
    </aside>
  )
}
