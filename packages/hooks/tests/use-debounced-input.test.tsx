import { act, renderHook } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { useDebouncedInput } from '~/use-debounced-input';

function setup(initialValue = '') {
  const onCommit = vi.fn();
  const hook = renderHook(({ value }) => useDebouncedInput({ value, onCommit, delay: 300 }), {
    initialProps: { value: initialValue },
  });
  return { onCommit, ...hook };
}

describe('# useDebouncedInput', () => {
  beforeEach(() => {
    vi.useFakeTimers();
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  describe('## when the visitor types', () => {
    it('should show the draft at once and commit nothing before the delay', () => {
      const { result, onCommit } = setup();

      act(() => result.current.changeDraft('abc'));
      act(() => vi.advanceTimersByTime(299));

      expect(result.current.draft).toBe('abc');
      expect(onCommit).not.toHaveBeenCalled();
    });

    it('should commit once after the delay, with the last draft', () => {
      const { result, onCommit } = setup();

      act(() => result.current.changeDraft('a'));
      act(() => vi.advanceTimersByTime(200));
      act(() => result.current.changeDraft('ab'));
      act(() => vi.advanceTimersByTime(300));

      expect(onCommit).toHaveBeenCalledOnce();
      expect(onCommit).toHaveBeenCalledWith('ab');
    });
  });

  describe('## when commitNow is called', () => {
    it('should commit the draft immediately and not again after the delay', () => {
      const { result, onCommit } = setup();

      act(() => result.current.changeDraft('abc'));
      act(() => result.current.commitNow());
      act(() => vi.advanceTimersByTime(300));

      expect(onCommit).toHaveBeenCalledOnce();
      expect(onCommit).toHaveBeenCalledWith('abc');
    });
  });

  describe('## when the value changes from outside', () => {
    it('should replace the draft and drop the pending commit', () => {
      const { result, onCommit, rerender } = setup('first');

      act(() => result.current.changeDraft('typing'));
      rerender({ value: 'second' });
      act(() => vi.advanceTimersByTime(300));

      expect(result.current.draft).toBe('second');
      expect(onCommit).not.toHaveBeenCalled();
    });
  });
});
