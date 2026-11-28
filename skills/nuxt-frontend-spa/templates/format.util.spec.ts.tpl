import { describe, expect, it } from 'vitest'
import {
  formatCurrencyFromCents,
  formatDateOnly,
  formatDocument,
  formatPhone,
  formatZipCode,
  onlyDigits
} from '~/utils/format.util'

describe('format.util', () => {
  it('renders an em dash for empty values', () => {
    expect(formatDateOnly(null)).toBe('—')
    expect(formatCurrencyFromCents(undefined)).toBe('—')
    expect(formatDocument('')).toBe('—')
  })

  it('keeps date-only values on the same day', () => {
    expect(formatDateOnly('2026-03-01')).toBe('01/03/2026')
  })

  it('formats integer cents as BRL', () => {
    expect(formatCurrencyFromCents(123456)).toMatch(/R\$\s1\.234,56/)
  })

  it('formats CPF, CNPJ, CEP and phone', () => {
    expect(formatDocument('12345678901')).toBe('123.456.789-01')
    expect(formatDocument('12345678000195')).toBe('12.345.678/0001-95')
    expect(formatZipCode('01310100')).toBe('01310-100')
    expect(formatPhone('11987654321')).toBe('(11) 98765-4321')
  })

  it('strips non-digit characters', () => {
    expect(onlyDigits('123.456-78')).toBe('12345678')
  })
})
