import { z } from 'zod'

export const CLIENT_ERROR_SOURCES = [
  'vue:error',
  'app:error',
  'unhandledrejection'
] as const

export const CLIENT_ERROR_KINDS = [
  'type',
  'reference',
  'range',
  'syntax',
  'other'
] as const

const UNKNOWN_ROUTE = 'unknown'
const ROUTE_NAME_PATTERN = /^[a-z0-9-]{1,64}$/

export const clientErrorSchema = z.strictObject({
  source: z.enum(CLIENT_ERROR_SOURCES),
  route: z.string().regex(ROUTE_NAME_PATTERN),
  kind: z.enum(CLIENT_ERROR_KINDS)
})

export type ClientErrorReport = z.infer<typeof clientErrorSchema>

export function classifyError(cause: unknown): ClientErrorReport['kind'] {
  if (cause instanceof TypeError) return 'type'
  if (cause instanceof ReferenceError) return 'reference'
  if (cause instanceof RangeError) return 'range'
  if (cause instanceof SyntaxError) return 'syntax'

  return 'other'
}

export function resolveClientErrorRoute(name: unknown): string {
  return typeof name === 'string' && ROUTE_NAME_PATTERN.test(name)
    ? name
    : UNKNOWN_ROUTE
}
