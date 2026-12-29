import { ApiHealthStatus } from '../../../components/ui/ApiHealthStatus'
import { EmptyState } from '../../../components/ui/EmptyState'
import { Icon, type IconName } from '../../../components/ui/Icon'
import { PageHeader } from '../../../components/ui/PageHeader'
import { useAuth } from '../../auth/useAuth'
import { OverviewMetricCard, type OverviewMetric } from '../components/OverviewMetricCard'

const overviewGroups: { title: string; icon: IconName; metrics: OverviewMetric[]; description: string }[] = [
  {
    title: 'Comptes',
    icon: 'users',
    metrics: [{ label: 'Passagers' }, { label: 'Conducteurs' }],
    description: 'Les volumes de comptes seront disponibles avec les endpoints de gestion des utilisateurs.',
  },
  {
    title: 'Vérifications et véhicules',
    icon: 'steering',
    metrics: [{ label: 'Vérifications en attente' }, { label: 'Véhicules actifs' }],
    description: 'Le suivi des dossiers conducteurs et du parc n’est pas encore exposé par l’API.',
  },
  {
    title: 'Courses',
    icon: 'route',
    metrics: [{ label: 'Total' }, { label: 'Terminées' }, { label: 'Annulées' }],
    description: 'Les indicateurs de courses apparaîtront lorsque les endpoints de trajets seront disponibles.',
  },
  {
    title: 'Finances',
    icon: 'wallet',
    metrics: [{ label: 'Revenus' }, { label: 'Résumé des paiements' }],
    description: 'Aucune donnée financière n’est fournie par l’API à ce stade.',
  },
]

const pendingActions: { title: string; icon: IconName }[] = [
  { title: 'Examiner les vérifications conducteur', icon: 'steering' },
  { title: 'Suivre les véhicules et les courses', icon: 'car' },
  { title: 'Consulter les paiements', icon: 'wallet' },
]

export function OverviewPage() {
  const { session } = useAuth()
  if (!session) return null

  return (
    <>
      <PageHeader
        eyebrow="Administration GOFAST"
        title="Vue d’ensemble"
        description="Un aperçu clair de la plateforme et des activités à suivre."
        action={<ApiHealthStatus />}
      />
      <section className="welcome-card">
        <div>
          <span>Espace administrateur</span>
          <h2>Bonjour, {session.user.fullName}</h2>
          <p>Retrouvez ici les informations clés de votre plateforme.</p>
        </div>
      </section>
      <section className="overview-section" aria-labelledby="overview-title">
        <div className="section-heading">
          <div>
            <h2 id="overview-title">Aperçu de la plateforme</h2>
            <p>Les indicateurs seront renseignés dès que les API d’administration seront disponibles.</p>
          </div>
        </div>
        <div className="overview-grid">
          {overviewGroups.map((group) => (
            <OverviewMetricCard key={group.title} {...group} icon={<Icon name={group.icon} />} />
          ))}
        </div>
      </section>
      <div className="overview-lower">
        <section className="overview-panel" aria-labelledby="activity-title">
          <div className="section-heading">
            <div><h2 id="activity-title">Activité récente</h2><p>Événements récents de la plateforme</p></div>
          </div>
          <EmptyState
            icon={<Icon name="route" size={22} />}
            title="Aucune activité à afficher"
            description="L’API ne fournit pas encore de flux d’activité ou de courses récentes."
          />
        </section>
        <section className="overview-panel" aria-labelledby="actions-title">
          <div className="section-heading">
            <div><h2 id="actions-title">Actions administratives</h2><p>Outils de suivi de la plateforme</p></div>
          </div>
          <div className="admin-actions">
            {pendingActions.map((action) => (
              <div className="admin-action" key={action.title}>
                <span className="action-icon"><Icon name={action.icon} size={18} /></span>
                <span>{action.title}</span>
                <button type="button" disabled title="En attente d’un endpoint backend">Bientôt</button>
              </div>
            ))}
          </div>
          <p className="actions-note">Ces actions seront activées lorsque les endpoints correspondants existeront.</p>
        </section>
      </div>
    </>
  )
}
