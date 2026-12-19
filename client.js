/* Client companion: consume a clicked notification token and open its originating Session. */
window.__ModuleLoader__.load({
  id: 'dsh-task-toast-summary',
  factory() {
    const ENDPOINT = '/dsh-task-toast-summary/attention-click'
    const POLL_MS = 1000

    async function takeTarget() {
      try {
        const response = await fetch(ENDPOINT, {
          method: 'POST',
          cache: 'no-store',
          credentials: 'same-origin',
          headers: { 'X-DSH-Task-Toast-Summary': 'attention-click' },
        })
        if (!response.ok) return null
        const payload = await response.json()
        const target = payload && payload.ok ? payload.target : null
        return target && typeof target.sessionId === 'string' && target.sessionId.length > 0 ? target : null
      } catch {
        return null
      }
    }

    return {
      inject: ['uiWorkspace'],
      apply(ctx) {
        let disposed = false
        let busy = false
        let timer = null

        const focused = () => typeof document !== 'undefined'
          && document.visibilityState === 'visible'
          && document.hasFocus()

        async function poll() {
          if (disposed || busy || !focused()) return
          busy = true
          try {
            const target = await takeTarget()
            if (disposed || !target) return
            try {
              await ctx.uiWorkspace.openSession(target.sessionId)
            } catch (error) {
              console.warn('[dsh-task-toast-summary] could not open the notified session: '
                + String((error && error.message) || error))
            }
          } finally {
            busy = false
          }
        }

        function sync() {
          if (disposed) return
          if (!focused()) {
            if (timer !== null) {
              clearInterval(timer)
              timer = null
            }
            return
          }
          if (timer === null) timer = setInterval(() => { void poll() }, POLL_MS)
          void poll()
        }

        ctx.effect(() => {
          document.addEventListener('visibilitychange', sync)
          window.addEventListener('focus', sync)
          window.addEventListener('blur', sync)
          sync()
          return () => {
            disposed = true
            if (timer !== null) clearInterval(timer)
            timer = null
            document.removeEventListener('visibilitychange', sync)
            window.removeEventListener('focus', sync)
            window.removeEventListener('blur', sync)
          }
        }, 'dsh-task-toast-summary: notification navigation')
      }
    }
  }
})
