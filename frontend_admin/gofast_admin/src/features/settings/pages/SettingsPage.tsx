import { type FormEvent, useState } from 'react'
import { ErrorState } from '../../../components/ui/ErrorState'
import { FeatureUnavailableNotice } from '../../../components/ui/FeatureUnavailableNotice'
import { FormField } from '../../../components/ui/FormField'
import { PageHeader } from '../../../components/ui/PageHeader'
import type { Session } from '../../auth/authApi'
import { useAuth } from '../../auth/useAuth'

export function SettingsPage() {
  const { session } = useAuth()
  if (!session) return null
  return <SettingsContent profile={session.user} />
}

function SettingsContent({ profile }: { profile: Session['user'] }) {
  const { updateProfile } = useAuth()
  const [fullName, setFullName] = useState(profile.fullName)
  const [language, setLanguage] = useState<'fr' | 'en'>(profile.language === 'en' ? 'en' : 'fr')
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [message, setMessage] = useState('')

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault()
    setError('')
    setMessage('')
    const nextName = fullName.trim()
    if (!nextName) {
      setError('Le nom complet ne peut pas être vide.')
      return
    }
    if (nextName === profile.fullName && language === profile.language) {
      setMessage('Aucune modification à enregistrer.')
      return
    }

    setSaving(true)
    try {
      if (nextName === profile.fullName) await updateProfile({ language })
      else if (language === profile.language) await updateProfile({ fullName: nextName })
      else await updateProfile({ fullName: nextName, language })
      setMessage('Profil mis à jour.')
    } catch (saveError) {
      setError(saveError instanceof Error ? saveError.message : 'Le profil ne peut pas être mis à jour.')
    } finally {
      setSaving(false)
    }
  }

  return (
    <>
      <PageHeader
        eyebrow="Compte"
        title="Paramètres"
        description="Gérez les informations de votre compte administrateur et consultez les paramètres de la plateforme."
      />
      <section className="settings-section">
        <div className="settings-section__heading">
          <div><h2>Compte administrateur</h2><p>Ces champs sont enregistrés via le profil utilisateur authentifié.</p></div>
        </div>
        {error && <ErrorState title="Mise à jour impossible" message={error} />}
        {message && <p className="success-message" role="status">{message}</p>}
        <form className="profile-form settings-form" onSubmit={submit}>
          <FormField id="settings-name" label="Nom complet">
            <input id="settings-name" value={fullName} maxLength={150} onChange={(event) => setFullName(event.target.value)} required />
          </FormField>
          <FormField id="settings-email" label="Adresse e-mail administrateur" hint="L’adresse de connexion est configurée lors du seed et n’est pas modifiable via l’API de profil.">
            <input id="settings-email" value={profile.email ?? ''} readOnly />
          </FormField>
          <FormField id="settings-phone" label="Téléphone">
            <input id="settings-phone" value={profile.phone ?? '—'} readOnly />
          </FormField>
          <FormField id="settings-language" label="Langue">
            <select id="settings-language" value={language} onChange={(event) => setLanguage(event.currentTarget.value === 'en' ? 'en' : 'fr')}>
              <option value="fr">Français</option>
              <option value="en">English</option>
            </select>
          </FormField>
          <button className="primary-button settings-submit" disabled={saving}>{saving ? 'Enregistrement…' : 'Enregistrer le profil'}</button>
        </form>
      </section>
      <section className="settings-section platform-settings">
        <div className="settings-section__heading">
          <div><h2>Configuration de la plateforme</h2><p>Ces réglages concernent l’ensemble du service GOFAST.</p></div>
        </div>
        <FeatureUnavailableNotice message="Aucun endpoint de configuration globale n’est disponible. Les tarifs, rôles, règles de validation et paramètres opérationnels ne peuvent pas être modifiés ici." />
        <div className="platform-setting-list">
          <div><strong>Règles de tarification</strong><span>En attente d’une API de configuration</span></div>
          <div><strong>Règles opérationnelles</strong><span>En attente d’un contrat backend</span></div>
          <div><strong>Notifications de la plateforme</strong><span>Non configurables actuellement</span></div>
        </div>
      </section>
    </>
  )
}
