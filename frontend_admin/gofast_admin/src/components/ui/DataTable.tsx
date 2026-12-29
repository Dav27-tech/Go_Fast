import type { ReactNode } from 'react'

export type DataTableColumn<Row> = {
  key: string
  label: string
  render?: (row: Row) => ReactNode
}

type DataTableProps<Row> = {
  columns: DataTableColumn<Row>[]
  rows: Row[]
  emptyTitle: string
  emptyDescription: string
}

export function DataTable<Row>({ columns, rows, emptyTitle, emptyDescription }: DataTableProps<Row>) {
  return (
    <div className="data-table-scroll">
      <table className="data-table">
        <thead>
          <tr>{columns.map((column) => <th key={column.key} scope="col">{column.label}</th>)}</tr>
        </thead>
        <tbody>
          {rows.length === 0 ? (
            <tr>
              <td colSpan={columns.length}>
                <div className="table-empty-state">
                  <h3>{emptyTitle}</h3>
                  <p>{emptyDescription}</p>
                </div>
              </td>
            </tr>
          ) : rows.map((row, index) => (
            <tr key={index}>
              {columns.map((column) => <td key={column.key}>{column.render?.(row)}</td>)}
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
