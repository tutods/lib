import { describe, expect, it } from 'vitest';

import { clipDescription } from '~/clip-description';

describe('# clipDescription', () => {
  it('should return the text unchanged when it fits', () => {
    expect(clipDescription('Short text.', 30)).toBe('Short text.');
  });

  it('should cut at the last sentence end, with no ellipsis', () => {
    expect(clipDescription('First sentence. Second sentence that runs long.', 30)).toBe('First sentence.');
  });

  it('should cut at a clause break and append an ellipsis', () => {
    expect(clipDescription('alpha beta, gamma delta epsilon', 20)).toBe('alpha beta…');
  });

  it('should cut at a word boundary when there is no sentence or clause break', () => {
    expect(clipDescription('one two three four five six seven', 20)).toBe('one two three four…');
  });

  it('should never return more than the limit', () => {
    expect(clipDescription('a'.repeat(50), 20)).toHaveLength(20);
  });
});
