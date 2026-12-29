import type { ReactNode } from 'react'
import { DataFilterBar } from './DataFilterBar'
import { DataTable, type DataTableColumn } from './DataTable'
import { FeatureUnavailableNotice } from './FeatureUnavailableNotice'
import { PageHeader } from './PageHeader'

type ManagementTablePageProps<Row> = {
  title: string
  description: string
  unavailableMessage: string
  searchLabel: string
  filters: { label: string }[]
  columns: DataTableColumn<Row>[]
  emptyTitle: string
  emptyDescription: string
  children?: ReactNode
}

export function ManagementTablePage<Row>({
  title,
  description,
  unavailableMessage,
  searchLabel,
  filters,
  columns,
  emptyTitle,
  emptyDescription,
  children,
}: ManagementTablePageProps<Row>) {
  return (
    <>
      <PageHeader eyebrow="Administration GOFAST" title={title} description={description} />
      <FeatureUnavailableNotice message={unavailableMessage} />
      <section className="management-panel">
        <DataFilterBar searchLabel={searchLabel} filters={filters} />
        <DataTable columns={columns} rows={[]} emptyTitle={emptyTitle} emptyDescription={emptyDescription} />
      </section>
      {children}
    </>
  )
}
