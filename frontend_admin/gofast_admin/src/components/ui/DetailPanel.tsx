import type { ReactNode } from 'react'

type DetailPanelProps = {
  title: string
  description: string
  children: ReactNode
}

export function DetailPanel({ title, description, children }: DetailPanelProps) {
  return (
    <section className="overview-panel detail-panel">
      <header className="section-heading">
        <div><h2>{title}</h2><p>{description}</p></div>
      </header>
      {children}
    </section>
  )
}
