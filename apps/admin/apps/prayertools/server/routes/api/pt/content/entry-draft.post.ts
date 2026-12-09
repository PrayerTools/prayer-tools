// Makes an entry a draft or publishes it, with the permission editing that
// language needs.
export default definePtHandler(null, async (event, tx, ctx) => ptSetEntryDraft(tx, ctx, await ptBody(event)))
