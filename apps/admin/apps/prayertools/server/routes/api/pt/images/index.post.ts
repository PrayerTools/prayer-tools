// Stores an uploaded image (multipart `file`) without adding it to any
// library, for pages that aren't part of a site: prayer libraries, blocks and
// the staff's email. Returns its address.
export default defineEventHandler(async (event) => {
  const user = await ptUser(event)
  const form = await ptReadImageForm(event, user.userId)
  const img = await ptProcessImage(form.data)
  return { image: { url: img.url, url_small: img.urlSmall, width: img.width, height: img.height } }
})
