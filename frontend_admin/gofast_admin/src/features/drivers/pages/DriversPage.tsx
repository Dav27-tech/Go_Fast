import { DetailPanel } from '../../../components/ui/DetailPanel'
import { EmptyState } from '../../../components/ui/EmptyState'
import { ManagementTablePage } from '../../../components/ui/ManagementTablePage'
import { StatusBadge } from '../../../components/ui/StatusBadge'

export function DriversPage() {
  return (
    <>
      <ManagementTablePage<never>
        title="Conducteurs"
        description="Consultez les comptes, statuts et dossiers de vérification des conducteurs."
        unavailableMessage="Les listes de conducteurs, leurs détails et leurs documents ne sont pas encore accessibles par l’API."
        searchLabel="Rechercher un conducteur"
        filters={[{ label: 'Statut du compte' }, { label: 'Statut de vérification' }]}
        columns={[
          { key: 'name', label: 'Conducteur' },
          { key: 'phone', label: 'Téléphone' },
          { key: 'verification', label: 'Vérification' },
          { key: 'vehicle', label: 'Véhicule' },
          { key: 'status', label: 'Statut du compte' },
        ]}
        emptyTitle="Aucun dossier conducteur à afficher"
        emptyDescription="Les dossiers et leur état de vérification apparaîtront ici quand les endpoints correspondants seront implémentés."
      >
        <div className="detail-grid">
          <DetailPanel title="Détail du conducteur" description="Informations du dossier sélectionné">
            <EmptyState
              title="Aucun conducteur sélectionné"
              description="La consultation d’un profil conducteur dépend de l’API de gestion des conducteurs."
            />
          </DetailPanel>
          <DetailPanel title="Revue des documents" description="Examen et suivi des pièces justificatives">
            <EmptyState
              title="Documents indisponibles"
              description="Le backend ne fournit pas encore d’endpoint pour consulter ou vérifier les documents."
            />
            <div className="document-review-actions">
              <StatusBadge label="Revue en attente de l’API" tone="warning" />
              <div>
                <button className="secondary-button" type="button" disabled>Approuver le dossier</button>
                <button className="secondary-button" type="button" disabled>Demander une correction</button>
              </div>
            </div>
          </DetailPanel>
        </div>
      </ManagementTablePage>
    </>
  )
}
