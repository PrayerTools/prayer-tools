// Sites post their feedback widget's sign-in code from their own origin; the
// route takes only the code, never a session.
import { registerCrossOriginWrite } from '#core/server/utils/cross-origin-registry'

export default defineNitroPlugin(() => {
  registerCrossOriginWrite('/api/pt/feedback-token')
})
