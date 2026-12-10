# Images belong to the site, shared by its team

**Date:** 2026-12-10
**Status:** accepted

## Decision

- Each site has an image library (`pt_site_image`) that everyone on its team sees and picks from. Personal image libraries are hidden: the admin and the AI tools no longer show them, and their data stays in place. Reusable blocks and templates stay personal.
- Uploads made while working on a site go into its library. On pages outside a site (prayer library editor, reusable blocks, the staff's email) the picker only uploads: the image is stored and used without joining a library.
- A migration filled each library once with the images the site already used on prayer.tools' own storage: its own prayer content, campaign headers and share images, landing sections, email notes and logos. Nothing adds images to the library when content is saved later.
- Images from prayer libraries a site follows are not in the site's library; they belong to the library.
- Owners and editors describe, credit, archive and restore images (permission `pt.images.manage`). Anyone whose role edits something that shows an image can upload. Every team member can pick.
- Archiving takes an image out of the library only. Image files are never deleted, so content and sent emails that use them keep working.
- The AI image tools work on a site's library; with `store_only` they only store an image.

## Why

- Corsac's reason: on WordPress, a campaign admin had the site's media library, and in v3 none of it was available, so imported champions saw "No images yet".
- Corsac chose site libraries over personal ones ("hide or disable the personal libraries for now and just use the site libraries"), so a team shares one set of images the way it did on WordPress.
- A stored list, rather than one worked out from the site's content each time the picker opens, avoids searching every day of content on each opening, keeps one description and credit per image, and holds only images the crop step can read.
- Files are shared across sites and named by their content, and sent emails load images from storage, so deleting a file can break things no search of current content would find.

## Ruled out

- Keeping personal libraries and adding a section of the images used on the site, worked out from content on each opening: slow on large sites, listed images that couldn't be cropped, and gave the same image different descriptions from one opening to the next. This was the first version of the change, replaced before merging.
- Adding images to the library whenever content is saved: every way of adding an image goes through the library already. Pictures pasted into the editor are a separate problem (issue #75).
- Importing each WordPress site's whole media library, unused uploads included. Corsac's reason: "so we don't have a whole bunch of extra media that wasn't being used."
- Permanent delete: see the files reason above.

## Open

- Picking images from another site the champion is on, and an image list per prayer library, can be added later on the same design.
- WordPress alt text and captions for images whose content has no description were not imported.
