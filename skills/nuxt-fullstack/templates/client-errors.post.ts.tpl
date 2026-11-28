import { logger } from '~~/server/utils/logger'
import { validateBody } from '~~/server/utils/validation'
import { clientErrorSchema } from '~~/shared/schemas/client-error.validation'

const MAX_REPORT_BYTES = 512

export default defineEventHandler(async (event) => {
  const contentLength = Number(getRequestHeader(event, 'content-length'))
  const contentType = getRequestHeader(event, 'content-type')?.split(';')[0]

  if (contentType !== 'application/json' || !contentLength) {
    throw createError({
      statusCode: 400,
      message: 'Expected a JSON report with known length'
    })
  }

  if (contentLength > MAX_REPORT_BYTES) {
    throw createError({ statusCode: 413, message: 'Report too large' })
  }

  const report = await validateBody(event, clientErrorSchema)

  logger.error('client_error', report)

  return sendNoContent(event, 204)
})
