import type { ReactNode } from 'react'

export type OverviewMetric = {
  label: string
  value?: number | string
}

type OverviewMetricCardProps = {
  title: string
  icon: ReactNode
  metrics: OverviewMetric[]
  description: string
}

export function OverviewMetricCard({ title, icon, metrics, description }: OverviewMetricCardProps) {
  const hasData = metrics.some((metric) => metric.value !== undefined)

  return (
    <article className="overview-card">
      <div className="overview-card__heading">
        <span className="module-icon">{icon}</span>
        <div>
          <h3>{title}</h3>
          <span className="data-pending">{hasData ? 'Données disponibles' : 'Données à venir'}</span>
        </div>
      </div>
      <ul className="overview-metrics">
        {metrics.map((metric) => (
          <li key={metric.label}>
            <span>{metric.label}</span>
            {metric.value !== undefined && <strong>{metric.value}</strong>}
          </li>
        ))}
      </ul>
      {!hasData && <p>{description}</p>}
    </article>
  )
}
