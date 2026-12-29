import { ManagementTablePage } from '../../../components/ui/ManagementTablePage'

export function VehiclesPage() {
  return (
    <ManagementTablePage<never>
      title="Véhicules"
      description="Préparez le suivi du parc et l’association des véhicules aux conducteurs."
      unavailableMessage="Le backend n’expose pas encore de liste ni d’opérations de gestion des véhicules."
      searchLabel="Rechercher un véhicule"
      filters={[{ label: 'Catégorie' }, { label: 'Statut' }]}
      columns={[
        { key: 'vehicle', label: 'Véhicule' },
        { key: 'driver', label: 'Conducteur associé' },
        { key: 'registration', label: 'Immatriculation' },
        { key: 'category', label: 'Catégorie' },
        { key: 'status', label: 'Statut' },
      ]}
      emptyTitle="Aucun véhicule à afficher"
      emptyDescription="Aucun véhicule n’est chargé ou simulé. Les informations seront affichées lorsque l’API de gestion du parc sera disponible."
    />
  )
}
