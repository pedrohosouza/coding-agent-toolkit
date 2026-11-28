type LogLevel = 'debug' | 'info' | 'warn' | 'error'

type LogContext = Record<string, unknown>

const LOG_LEVEL_PRIORITY: Readonly<Record<LogLevel, number>> = {
  debug: 10,
  info: 20,
  warn: 30,
  error: 40
}

const MINIMUM_LEVEL: LogLevel = import.meta.dev ? 'debug' : 'info'

function write(level: LogLevel, message: string, context: LogContext = {}) {
  if (LOG_LEVEL_PRIORITY[level] < LOG_LEVEL_PRIORITY[MINIMUM_LEVEL]) {
    return
  }

  const entry = JSON.stringify({
    level,
    message,
    timestamp: new Date().toISOString(),
    context
  })

  if (level === 'error' || level === 'warn') {
    process.stderr.write(`${entry}\n`)
    return
  }

  process.stdout.write(`${entry}\n`)
}

export function serializeError(error: unknown): LogContext {
  if (!(error instanceof Error)) {
    return { value: String(error) }
  }

  return { name: error.name, message: error.message, stack: error.stack }
}

export const logger = {
  debug: (message: string, context?: LogContext) =>
    write('debug', message, context),
  info: (message: string, context?: LogContext) =>
    write('info', message, context),
  warn: (message: string, context?: LogContext) =>
    write('warn', message, context),
  error: (message: string, context?: LogContext) =>
    write('error', message, context)
}
