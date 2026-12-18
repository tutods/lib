import { describe, expect, it } from 'vitest';

import { formatFileSize } from '~/format-file-size';

describe('# formatFileSize', () => {
  it('should show bytes below one kilobyte', () => {
    expect(formatFileSize(999)).toBe('999 B');
  });

  it('should round kilobytes to a whole number', () => {
    expect(formatFileSize(1500)).toBe('2 KB');
  });

  it('should show megabytes with one decimal', () => {
    expect(formatFileSize(1_240_000)).toBe('1.2 MB');
  });
});
