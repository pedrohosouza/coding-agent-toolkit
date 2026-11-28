import {
  classifyError,
  resolveClientErrorRoute
} from '#shared/schemas/client-error.validation'
import type { ClientErrorReport } from '#shared/schemas/client-error.validation'

export default defineNuxtPlugin((nuxtApp) => {
  const reported = new WeakSet<object>()

  function report(source: ClientErrorReport['source'], cause: unknown) {
    if (typeof cause === 'object' && cause !== null) {
      if (reported.has(cause)) return
      reported.add(cause)
    }

    const payload: ClientErrorReport = {
      source,
      route: resolveClientErrorRoute(nuxtApp.$router.currentRoute.value.name),
      kind: classifyError(cause)
    }

    void fetch('/api/client-errors', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
      credentials: 'omit',
      referrerPolicy: 'no-referrer',
      keepalive: true
    }).catch(() => undefined)
  }

  nuxtApp.hook('vue:error', (error) => report('vue:error', error))
  nuxtApp.hook('app:error', (error) => report('app:error', error))
  window.addEventListener('unhandledrejection', (event) =>
    report('unhandledrejection', event.reason)
  )
})
