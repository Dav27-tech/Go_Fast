import { EmptyState } from '../../../components/ui/EmptyState'
import { FeatureUnavailableNotice } from '../../../components/ui/FeatureUnavailableNotice'
import { Icon } from '../../../components/ui/Icon'
import { PageHeader } from '../../../components/ui/PageHeader'

const reportAreas = [
  { title: 'Activité des courses', description: 'Les données de trajets ne sont pas encore accessibles.' },
  { title: 'Activité des conducteurs', description: 'Les données de comptes et de vérification ne sont pas encore accessibles.' },
  { title: 'Synthèse financière', description: 'Aucun endpoint de paiement ou de revenus n’est disponible.' },
]

export function ReportsPage() {
  return (
    <>
      <PageHeader
        eyebrow="Opérations"
        title="Rapports"
        description="Consultez les indicateurs opérationnels et financiers lorsque les données seront disponibles."
      />
      <FeatureUnavailableNotice message="Le backend ne fournit pas encore d’endpoints de rapports ou de statistiques. Aucun chiffre ni export ne sera généré ici." />
      <section className="report-grid" aria-label="Domaines de rapports prévus">
        {reportAreas.map((report) => (
          <article className="report-card" key={report.title}>
            <div className="report-card__heading">
              <span className="module-icon"><Icon name="chart" /></span>
              <h2>{report.title}</h2>
            </div>
            <EmptyState title="Données indisponibles" description={report.description} />
            <button type="button" className="secondary-button" disabled>Rapport bientôt disponible</button>
          </article>
        ))}
      </section>
    </>
  )
}
