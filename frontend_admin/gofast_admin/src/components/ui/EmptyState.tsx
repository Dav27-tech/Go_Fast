import type { ReactNode } from 'react'

type EmptyStateProps = {
  title: string
  description: string
  icon?: ReactNode
}

export function EmptyState({ title, description, icon }: EmptyStateProps) {
  return (
    <div className="overview-empty">
      {icon && <span className="empty-mark">{icon}</span>}
      <h3>{title}</h3>
      <p>{description}</p>
    </div>
  )
}
