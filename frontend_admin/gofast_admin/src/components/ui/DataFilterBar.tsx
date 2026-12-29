type FilterItem = {
  label: string
}

type DataFilterBarProps = {
  searchLabel: string
  filters: FilterItem[]
}

export function DataFilterBar({ searchLabel, filters }: DataFilterBarProps) {
  return (
    <div className="data-filter-bar" aria-label="Recherche et filtres">
      <label className="data-search">
        <span>{searchLabel}</span>
        <input type="search" placeholder="Indisponible sans endpoint de liste" disabled />
      </label>
      {filters.map((filter) => (
        <label className="data-filter" key={filter.label}>
          <span>{filter.label}</span>
          <select disabled defaultValue="">
            <option value="">Filtrage indisponible</option>
          </select>
        </label>
      ))}
    </div>
  )
}
