import { describe, expect, it } from 'vitest';

import { foldText } from '~/fold-text';

describe('# foldText', () => {
  it('should strip diacritics, lowercase and trim', () => {
    expect(foldText('  Ação ')).toBe('acao');
  });

  it('should make an accented and a plain spelling compare equal', () => {
    expect(foldText('São João')).toBe(foldText('sao joao'));
  });
});
