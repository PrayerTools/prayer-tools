// Mailbox providers post one-click unsubscribes (RFC 8058) from their own
// origin. The endpoint acts on the signed token in the link, never on a session.
import { registerCrossOriginWrite } from '#core/server/utils/cross-origin-registry'

export default defineNitroPlugin(() => {
  registerCrossOriginWrite('/api/marketing/unsubscribe')
})
