// The Gospel Ambition CRM posts news list changes from its own server; the
// route checks the request's signature, never a session.
import { registerCrossOriginWrite } from '#core/server/utils/cross-origin-registry'

export default defineNitroPlugin(() => {
  registerCrossOriginWrite('/api/pt/go-crm/consent')
})
