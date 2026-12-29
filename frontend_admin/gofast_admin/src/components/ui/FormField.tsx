import type { ReactNode } from 'react'

type FormFieldProps = {
  id: string
  label: string
  hint?: string
  children: ReactNode
}

export function FormField({ id, label, hint, children }: FormFieldProps) {
  return (
    <div className="form-field">
      <label htmlFor={id}>{label}</label>
      {children}
      {hint && <span className="field-note">{hint}</span>}
    </div>
  )
}
