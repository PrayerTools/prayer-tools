// The site's image library, newest first; `?archived=1` lists the archived
// images instead. Says whether the caller can upload and manage images.
export default definePtHandler('pt.site.read', async (event, tx, ctx) => {
  const archived = getQuery(event).archived === '1'
  const images = await ptTx(tx).selectFrom('pt_site_image as i')
    .leftJoin('users as u', 'u.id', 'i.added_by')
    .select(['i.id', 'i.url', 'i.url_small', 'i.width', 'i.height', 'i.alt', 'i.credit', 'i.created_at', 'i.archived_at', 'u.display_name as added_by_name'])
    .where('i.archived_at', archived ? 'is not' : 'is', null)
    .orderBy(archived ? 'i.archived_at' : 'i.created_at', 'desc')
    .execute()
  return { images, canUpload: ptCanUploadImages(ctx.perms), canManage: ctx.perms.has('pt.images.manage' as never) }
})
