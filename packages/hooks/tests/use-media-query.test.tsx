import { act, renderHook } from '@testing-library/react';
import { renderToString } from 'react-dom/server';
import { afterEach, describe, expect, it, vi } from 'vitest';

import { useMediaQuery } from '~/use-media-query';

function stubMatchMedia(initial: Record<string, boolean>) {
  const state = { ...initial };
  const listeners = new Map<string, Set<() => void>>();

  vi.stubGlobal(
    'matchMedia',
    vi.fn((query: string) => ({
      get matches() {
        return state[query] ?? false;
      },
      addEventListener: (_type: string, listener: () => void) => {
        listeners.set(query, (listeners.get(query) ?? new Set()).add(listener));
      },
      removeEventListener: (_type: string, listener: () => void) => {
        listeners.get(query)?.delete(listener);
      },
    })),
  );

  return {
    set(query: string, matches: boolean) {
      state[query] = matches;
      for (const listener of listeners.get(query) ?? []) {
        listener();
      }
    },
    listenerCount: (query: string) => listeners.get(query)?.size ?? 0,
  };
}

const MOBILE = '(max-width: 767px)';

function Probe() {
  return <span>{String(useMediaQuery(MOBILE))}</span>;
}

describe('# useMediaQuery', () => {
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('should return whether the query matches', () => {
    stubMatchMedia({ [MOBILE]: true });

    expect(renderHook(() => useMediaQuery(MOBILE)).result.current).toBe(true);
    expect(renderHook(() => useMediaQuery('(min-width: 1024px)')).result.current).toBe(false);
  });

  it('should update when the match changes', () => {
    const media = stubMatchMedia({ [MOBILE]: false });
    const { result } = renderHook(() => useMediaQuery(MOBILE));

    act(() => media.set(MOBILE, true));

    expect(result.current).toBe(true);
  });

  it('should stop listening on unmount', () => {
    const media = stubMatchMedia({ [MOBILE]: false });
    const { unmount } = renderHook(() => useMediaQuery(MOBILE));
    expect(media.listenerCount(MOBILE)).toBe(1);

    unmount();

    expect(media.listenerCount(MOBILE)).toBe(0);
  });

  it('should return false when rendered on the server', () => {
    stubMatchMedia({ [MOBILE]: true });

    expect(renderToString(<Probe />)).toContain('false');
  });
});
