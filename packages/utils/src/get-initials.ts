/**
 * Up to two uppercase initials from a name, taken from its first two words. For avatar fallbacks.
 *
 * @example
 * ```ts
 * getInitials('ada lovelace'); // 'AL'
 * getInitials('Émile'); // 'É'
 * ```
 */
function getInitials(name: string): string {
  return name
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 2)
    .map(part => (Array.from(part)[0] ?? '').toUpperCase())
    .join('');
}

export { getInitials };
