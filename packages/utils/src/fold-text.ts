/**
 * Lowercases, trims and strips diacritics, so text compares equal regardless of accents and case.
 * Use it on both sides of a search match.
 *
 * @example
 * ```ts
 * foldText('  Ação ') === foldText('acao'); // true
 * ```
 */
function foldText(value: string): string {
  return value
    .normalize('NFD')
    .replace(/\p{Diacritic}/gu, '')
    .toLowerCase()
    .trim();
}

export { foldText };
