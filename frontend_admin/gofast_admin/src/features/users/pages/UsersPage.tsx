import { ManagementTablePage } from '../../../components/ui/ManagementTablePage'

export function UsersPage() {
  return (
    <ManagementTablePage<never>
      title="Utilisateurs"
      description="Recherchez et consultez les comptes passagers et leurs états."
      unavailableMessage="La liste, la recherche et la gestion des passagers ne sont pas encore prises en charge par l’API."
      searchLabel="Rechercher un utilisateur"
      filters={[{ label: 'Type de compte' }, { label: 'Statut du compte' }]}
      columns={[
        { key: 'name', label: 'Nom complet' },
        { key: 'phone', label: 'Téléphone' },
        { key: 'type', label: 'Type de compte' },
        { key: 'status', label: 'Statut' },
        { key: 'created', label: 'Date de création' },
      ]}
      emptyTitle="Aucun compte utilisateur à afficher"
      emptyDescription="Les passagers apparaîtront ici lorsque les endpoints d’administration des utilisateurs seront disponibles."
    />
  )
}
