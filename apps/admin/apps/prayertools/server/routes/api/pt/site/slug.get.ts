// Who has been emailed links to the site's address, for the warning before changing it.
export default definePtHandler('pt.site.manage', async (_event, tx) => await ptAddressLock(tx))
