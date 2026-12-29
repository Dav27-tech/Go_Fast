import { ManagementTablePage } from '../../../components/ui/ManagementTablePage'

export function PaymentsPage() {
  return (
    <ManagementTablePage<never>
      title="Paiements"
      description="Préparez le suivi des transactions et des règlements de courses."
      unavailableMessage="Le backend n’expose pas encore d’endpoint de consultation ou de gestion des paiements."
      searchLabel="Rechercher un paiement"
      filters={[{ label: 'Statut du paiement' }, { label: 'Période' }]}
      columns={[
        { key: 'reference', label: 'Référence' },
        { key: 'trip', label: 'Course associée' },
        { key: 'amount', label: 'Montant' },
        { key: 'method', label: 'Mode de paiement' },
        { key: 'status', label: 'Statut' },
        { key: 'date', label: 'Date' },
      ]}
      emptyTitle="Aucun paiement à afficher"
      emptyDescription="Aucune transaction ni donnée financière n’est simulée. La consultation attend les endpoints backend."
    />
  )
}
