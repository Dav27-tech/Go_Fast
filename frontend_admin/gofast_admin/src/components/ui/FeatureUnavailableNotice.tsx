import { StatusBadge } from './StatusBadge'

export function FeatureUnavailableNotice({ message }: { message: string }) {
  return (
    <div className="feature-notice">
      <StatusBadge label="En attente du backend" tone="warning" />
      <p>{message}</p>
    </div>
  )
}
