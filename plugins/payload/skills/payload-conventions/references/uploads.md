# Uploads

- Collection-level `formatOptions` also converts GIF, including animated ones. Convert selected formats in a hook when GIF must stay GIF.
- SVG is not resized and gets no image sizes. Render it from `url`, and do not use it as a social image.
- Strip scripts, `foreignObject`, event attributes and external links from SVG. Reject a file with nothing left.
- Set `withoutEnlargement` on image sizes deliberately: it decides whether a small source still produces that size.
- Default size file names include dimensions, so replacing or cropping a file changes URLs. Use `generateImageName` when URLs must stay stable.
- Replacing a file, cropping and moving the focal point all regenerate files. Guard all three.
- Deleting media does not check rich text or typed URLs. If content must not break, add a `beforeDelete` guard that scans current documents and versions with `overrideAccess: true` and the delete's `req`.
