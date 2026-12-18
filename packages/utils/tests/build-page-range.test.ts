import { describe, expect, it } from 'vitest';

import { buildPageRange } from '~/build-page-range';

describe('# buildPageRange', () => {
  describe('## when every page fits', () => {
    it('should list every page', () => {
      expect(buildPageRange(1, 5)).toEqual([1, 2, 3, 4, 5]);
      expect(buildPageRange(4, 7)).toEqual([1, 2, 3, 4, 5, 6, 7]);
    });

    it('should return an empty list for zero pages', () => {
      expect(buildPageRange(1, 0)).toEqual([]);
    });
  });

  describe('## when pages are collapsed', () => {
    it('should collapse the right side near the start', () => {
      expect(buildPageRange(1, 10)).toEqual([1, 2, 3, 4, 'ellipsis', 10]);
    });

    it('should collapse both sides in the middle', () => {
      expect(buildPageRange(5, 10)).toEqual([1, 'ellipsis', 4, 5, 6, 'ellipsis', 10]);
    });

    it('should collapse the left side near the end', () => {
      expect(buildPageRange(10, 10)).toEqual([1, 'ellipsis', 7, 8, 9, 10]);
    });

    it('should clamp a page outside the range', () => {
      expect(buildPageRange(99, 10)).toEqual(buildPageRange(10, 10));
      expect(buildPageRange(-3, 10)).toEqual(buildPageRange(1, 10));
    });

    it('should widen the window with a larger sibling count', () => {
      expect(buildPageRange(10, 20, 2)).toEqual([1, 'ellipsis', 8, 9, 10, 11, 12, 'ellipsis', 20]);
    });
  });
});
