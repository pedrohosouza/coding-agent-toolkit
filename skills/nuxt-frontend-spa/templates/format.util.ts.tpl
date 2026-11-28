const EMPTY_VALUE = '—'

const dateFormatter = new Intl.DateTimeFormat('pt-BR', {
  day: '2-digit',
  month: '2-digit',
  year: 'numeric'
})

const dateTimeFormatter = new Intl.DateTimeFormat('pt-BR', {
  day: '2-digit',
  month: '2-digit',
  year: 'numeric',
  hour: '2-digit',
  minute: '2-digit'
})

// Date-only values ('2026-03-01') are parsed as UTC midnight; formatting them
// in UTC keeps them from shifting one day back in negative-offset time zones.
const dateOnlyFormatter = new Intl.DateTimeFormat('pt-BR', {
  day: '2-digit',
  month: '2-digit',
  year: 'numeric',
  timeZone: 'UTC'
})

const currencyFormatter = new Intl.NumberFormat('pt-BR', {
  style: 'currency',
  currency: 'BRL'
})

type DateValue = string | Date | null | undefined

export function onlyDigits(value: string | null | undefined) {
  return (value ?? '').replace(/\D/g, '')
}

export function formatDate(value: DateValue) {
  if (!value) {
    return EMPTY_VALUE
  }

  return dateFormatter.format(new Date(value))
}

export function formatDateTime(value: DateValue) {
  if (!value) {
    return EMPTY_VALUE
  }

  return dateTimeFormatter.format(new Date(value))
}

export function formatDateOnly(value: string | null | undefined) {
  if (!value) {
    return EMPTY_VALUE
  }

  return dateOnlyFormatter.format(new Date(value))
}

export function formatCurrencyFromCents(cents: number | null | undefined) {
  if (cents === null || cents === undefined) {
    return EMPTY_VALUE
  }

  return currencyFormatter.format(cents / 100)
}

export function formatDocument(value: string | null | undefined) {
  const digits = onlyDigits(value)

  if (digits.length === 11) {
    return digits.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/, '$1.$2.$3-$4')
  }

  if (digits.length === 14) {
    return digits.replace(
      /(\d{2})(\d{3})(\d{3})(\d{4})(\d{2})/,
      '$1.$2.$3/$4-$5'
    )
  }

  return value || EMPTY_VALUE
}

export function formatZipCode(value: string | null | undefined) {
  const digits = onlyDigits(value)

  if (digits.length === 8) {
    return digits.replace(/(\d{5})(\d{3})/, '$1-$2')
  }

  return value || EMPTY_VALUE
}

export function formatPhone(value: string | null | undefined) {
  const digits = onlyDigits(value)

  if (digits.length === 10) {
    return digits.replace(/(\d{2})(\d{4})(\d{4})/, '($1) $2-$3')
  }

  if (digits.length === 11) {
    return digits.replace(/(\d{2})(\d{5})(\d{4})/, '($1) $2-$3')
  }

  return value || EMPTY_VALUE
}
