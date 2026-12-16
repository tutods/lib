# Uploads

- Collection-level `formatOptions` also converts GIF, including animated ones. Convert selected formats in a hook when GIF must stay GIF.
- SVG is not resized and gets no image sizes. Render it from `url`, and do not use it as a social image.
- Strip scripts, `foreignObject`, event attributes and external links from SVG. Reject a file with nothing left.
- Set `withoutEnlargement` on image sizes deliberately: it decides whether a small source still produces that size.
- Default size file names include dimensions, so replacing or cropping a file changes URLs. Use `generateImageName` when URLs must stay stable.
- Without `overwriteExistingFiles`, a replacement given the stored name is saved as `photo-1.webp`, because the document itself holds `photo.webp`. Refuse a replacement of another file type, or the extension stops matching the content. A browser or CDN can serve the old file until its cache expires.
- Replacing a file, cropping and moving the focal point all regenerate files. Guard all three.
- Deleting media does not check rich text or typed URLs. If content must not break, add a `beforeDelete` guard that scans current documents, globals and versions with `overrideAccess: true` and the delete's `req`. Match URL-encoded file names too, and refuse the delete when the scan fails.
- The original file is stored as uploaded, EXIF and GPS included, unless it is animated or `formatOptions`, `resizeOptions`, `trimOptions` or `constructorOptions` re-encodes it. Re-encode with `withMetadata` off to strip location data.
- The Local API skips the upload size limit, and a small file can declare a huge canvas. Check bytes and pixel count yourself before decoding.
