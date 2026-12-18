/**
 * Converts a string into a URL-safe slug: lowercased, accent-stripped and hyphen-separated.
 *
 * @example
 * ```ts
 * slugify('Promoções de Verão!'); // 'promocoes-de-verao'
 * ```
 */
function slugify(value: string): string {
  return value
    .toLowerCase()
    .normalize('NFKD')
    .replace(/[̀-ͯ]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

export { slugify };
