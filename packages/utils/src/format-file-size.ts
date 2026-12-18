/**
 * Human-readable file size such as "1.2 MB".
 *
 * Uses 1000-based units (KB, MB, not KiB, MiB), matching how operating systems and browser
 * download lists show sizes.
 *
 * @example
 * ```ts
 * formatFileSize(1_240_000); // '1.2 MB'
 * ```
 */
function formatFileSize(bytes: number): string {
  if (bytes < 1000) {
    return `${bytes} B`;
  }
  if (bytes < 1_000_000) {
    return `${(bytes / 1000).toFixed(0)} KB`;
  }
  return `${(bytes / 1_000_000).toFixed(1)} MB`;
}

export { formatFileSize };
