/**
 * One slot in a pagination control: a page number, or a collapsed run of pages.
 */
type PageRangeEntry = number | 'ellipsis';

function range(from: number, to: number): number[] {
  return Array.from({ length: Math.max(0, to - from + 1) }, (_, index) => from + index);
}

/**
 * The page numbers a pagination control should render, with `'ellipsis'` standing in for each
 * collapsed run. The first and last pages are always present.
 *
 * @param currentPage - The active page, 1-based. Clamped to the valid range.
 * @param totalPages - How many pages exist.
 * @param siblingCount - Pages shown either side of the current one before a run collapses.
 *
 * @example
 * ```ts
 * buildPageRange(5, 10); // [1, 'ellipsis', 4, 5, 6, 'ellipsis', 10]
 * ```
 */
function buildPageRange(currentPage: number, totalPages: number, siblingCount = 1): PageRangeEntry[] {
  const maxSlots = siblingCount * 2 + 5;
  if (totalPages <= maxSlots) {
    return range(1, totalPages);
  }

  const edgeBlockSize = siblingCount * 2 + 2;
  const page = Math.min(Math.max(currentPage, 1), totalPages);
  const hasLeftGap = page - siblingCount > 2;
  const hasRightGap = page + siblingCount < totalPages - 1;

  if (!hasLeftGap) {
    return [...range(1, edgeBlockSize), 'ellipsis', totalPages];
  }
  if (!hasRightGap) {
    return [1, 'ellipsis', ...range(totalPages - edgeBlockSize + 1, totalPages)];
  }
  return [1, 'ellipsis', ...range(page - siblingCount, page + siblingCount), 'ellipsis', totalPages];
}

export type { PageRangeEntry };
export { buildPageRange };
