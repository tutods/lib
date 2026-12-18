import { describe, expect, it } from 'vitest';

import { getInitials } from '~/get-initials';

describe('# getInitials', () => {
  it('should return the uppercase initials of the first two words', () => {
    expect(getInitials('ada lovelace')).toBe('AL');
    expect(getInitials('  Grace   Brewster Hopper ')).toBe('GB');
  });

  it('should return one initial for a single word', () => {
    expect(getInitials('Émile')).toBe('É');
  });

  it('should keep a character outside the basic plane whole', () => {
    expect(getInitials('😀 smile')).toBe('😀S');
  });

  it('should return an empty string for a blank name', () => {
    expect(getInitials('   ')).toBe('');
  });
});
