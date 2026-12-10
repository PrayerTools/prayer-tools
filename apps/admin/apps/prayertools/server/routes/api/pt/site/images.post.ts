// Uploads an image into the site's library (multipart `file`, optional `alt`
// TranslatableText JSON and `credit`).
import { withOrgContext } from '#tenant/server'

export default defineEventHandler(async (event) => {
  const user = await ptUser(event)
  await withOrgContext(event, { appId: 'site' }, async (_tx, ctx) => ptNeedImageUpload(ctx.perms))
  const form = await ptReadImageForm(event, user.userId)
  const img = await ptProcessImage(form.data)
  const image = await withOrgContext(event, { appId: 'site' }, async (tx, ctx) => {
    ptNeedImageUpload(ctx.perms)
    return await ptAddSiteImage(ptTx(tx), user.userId, img, form)
  })
  return { image }
})
