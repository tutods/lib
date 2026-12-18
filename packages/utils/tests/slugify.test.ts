import { describe, expect, it } from 'vitest';

import { slugify } from '~/slugify';

describe('# slugify', () => {
  it('should lowercase, strip accents and join words with hyphens', () => {
    expect(slugify('Promoções de Verão!')).toBe('promocoes-de-verao');
  });

  it('should collapse separators and trim them from both ends', () => {
    expect(slugify('  --Hello__World--  ')).toBe('hello-world');
  });

  it('should return an empty string when nothing is left', () => {
    expect(slugify('!!!')).toBe('');
  });
});
