import { DataTable } from '../../../components/ui/DataTable'
import { FeatureUnavailableNotice } from '../../../components/ui/FeatureUnavailableNotice'
import { FormField } from '../../../components/ui/FormField'
import { PageHeader } from '../../../components/ui/PageHeader'

export function FaresPage() {
  return (
    <>
      <PageHeader
        eyebrow="Opérations"
        title="Tarifs et prix"
        description="Préparez la consultation et la configuration des règles tarifaires."
        action={<button className="secondary-button" type="button" disabled>Ajouter un tarif</button>}
      />
      <FeatureUnavailableNotice message="Aucun endpoint de lecture ou de modification des tarifs n’est actuellement disponible. Les champs métier restent à définir avec le contrat backend." />
      <section className="management-panel">
        <div className="section-heading">
          <div><h2>Barèmes tarifaires</h2><p>La structure de ce tableau est indicative; aucune valeur n’est configurée.</p></div>
        </div>
        <DataTable
          columns={[
            { key: 'name', label: 'Paramètre' },
            { key: 'value', label: 'Valeur' },
            { key: 'currency', label: 'Devise' },
            { key: 'updatedAt', label: 'Dernière modification' },
          ]}
          rows={[]}
          emptyTitle="Aucun tarif à afficher"
          emptyDescription="Les règles de tarification ne seront affichées qu’après la mise en place des endpoints correspondants."
        />
      </section>
      <section className="detail-panel pricing-form-panel">
        <div className="section-heading">
          <div><h2>Éditeur de configuration</h2><p>Formulaire désactivé jusqu’à la définition du modèle tarifaire côté backend.</p></div>
        </div>
        <div className="draft-form">
          <FormField id="fare-name" label="Nom du paramètre" hint="Champ indicatif, contrat backend à confirmer.">
            <input id="fare-name" disabled />
          </FormField>
          <FormField id="fare-value" label="Valeur" hint="Aucune valeur d’exemple n’est préremplie.">
            <input id="fare-value" type="number" disabled />
          </FormField>
          <FormField id="fare-currency" label="Devise" hint="La devise applicable devra être précisée par l’API.">
            <input id="fare-currency" disabled />
          </FormField>
          <button type="submit" className="primary-button" disabled>Enregistrer les tarifs</button>
        </div>
      </section>
    </>
  )
}
