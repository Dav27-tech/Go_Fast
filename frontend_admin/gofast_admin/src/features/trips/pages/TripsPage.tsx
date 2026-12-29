import { ManagementTablePage } from '../../../components/ui/ManagementTablePage'

export function TripsPage() {
  return (
    <ManagementTablePage<never>
      title="Courses"
      description="Consultez les trajets et leur évolution lorsque les données opérationnelles seront accessibles."
      unavailableMessage="Aucun endpoint de consultation ou de gestion des courses n’est actuellement documenté."
      searchLabel="Rechercher une course"
      filters={[{ label: 'Statut de la course' }, { label: 'Période' }]}
      columns={[
        { key: 'reference', label: 'Référence' },
        { key: 'passenger', label: 'Passager' },
        { key: 'driver', label: 'Conducteur' },
        { key: 'route', label: 'Trajet' },
        { key: 'status', label: 'Statut' },
        { key: 'date', label: 'Date' },
      ]}
      emptyTitle="Aucune course à afficher"
      emptyDescription="L’historique des courses restera vide jusqu’à la mise à disposition d’un endpoint de lecture."
    />
  )
}
