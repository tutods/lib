import { act, renderHook } from '@testing-library/react';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import type { UseScrollRevealOptions } from '~/use-scroll-reveal';
import { useScrollReveal } from '~/use-scroll-reveal';

type Observer = {
  callback: IntersectionObserverCallback;
  options?: IntersectionObserverInit;
  disconnected: boolean;
};

let observers: Observer[] = [];

function setup(options?: UseScrollRevealOptions) {
  const hook = renderHook(() => useScrollReveal(options));
  act(() => hook.result.current.ref(document.createElement('div')));
  return hook;
}

function intersect(isIntersecting: boolean) {
  const observer = observers.at(-1);
  act(() => observer?.callback([{ isIntersecting } as IntersectionObserverEntry], {} as IntersectionObserver));
}

describe('# useScrollReveal', () => {
  beforeEach(() => {
    observers = [];
    vi.stubGlobal(
      'IntersectionObserver',
      class {
        private readonly record: Observer;

        constructor(callback: IntersectionObserverCallback, options?: IntersectionObserverInit) {
          this.record = { callback, options, disconnected: false };
          observers.push(this.record);
        }

        observe() {}

        disconnect() {
          this.record.disconnected = true;
        }
      },
    );
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('should start hidden and pass its options to the observer', () => {
    const { result } = setup({ threshold: 0.5, rootMargin: '0px 0px -60px 0px' });

    expect(result.current.isVisible).toBe(false);
    expect(observers.at(-1)?.options).toEqual({ threshold: 0.5, rootMargin: '0px 0px -60px 0px' });
  });

  describe('## when once is true', () => {
    it('should become visible, stop observing and stay visible', () => {
      const { result } = setup();

      intersect(true);

      expect(result.current.isVisible).toBe(true);
      expect(observers).toHaveLength(1);
      expect(observers[0]?.disconnected).toBe(true);
    });

    it('should not observe when it starts visible', () => {
      const { result } = setup({ initialVisible: true });

      expect(result.current.isVisible).toBe(true);
      expect(observers).toHaveLength(0);
    });
  });

  describe('## when once is false', () => {
    it('should follow the element in and out of view', () => {
      const { result } = setup({ once: false });

      intersect(true);
      expect(result.current.isVisible).toBe(true);

      intersect(false);
      expect(result.current.isVisible).toBe(false);
    });
  });

  it('should disconnect on unmount', () => {
    const { unmount } = setup({ once: false });

    unmount();

    expect(observers.at(-1)?.disconnected).toBe(true);
  });
});
