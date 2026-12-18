import { useEffect, useState } from 'react';

type UseScrollRevealOptions = {
  /**
   * How much of the element must be visible, from 0 to 1.
   * @default 0.1
   */
  threshold?: number;

  /**
   * Margin around the viewport, in CSS margin syntax. A negative bottom margin reveals later.
   * @default '0px'
   */
  rootMargin?: string;

  /**
   * Stop observing after the first reveal, so the element stays visible.
   * @default true
   */
  once?: boolean;

  /**
   * Visibility before the element has been observed.
   * @default false
   */
  initialVisible?: boolean;
};

type UseScrollRevealResult = {
  /**
   * Callback ref for the element to observe.
   */
  ref: (element: Element | null) => void;

  /**
   * Whether the element has entered the viewport.
   */
  isVisible: boolean;
};

/**
 * Reports when an element scrolls into view, through an `IntersectionObserver`.
 *
 * @example
 * ```tsx
 * const { ref, isVisible } = useScrollReveal({ rootMargin: '0px 0px -60px 0px' });
 *
 * return <section ref={ref} data-visible={isVisible} />;
 * ```
 */
function useScrollReveal({
  threshold = 0.1,
  rootMargin = '0px',
  once = true,
  initialVisible = false,
}: UseScrollRevealOptions = {}): UseScrollRevealResult {
  const [target, setTarget] = useState<Element | null>(null);
  const [isVisible, setIsVisible] = useState(initialVisible);
  const isDone = once && isVisible;

  useEffect(() => {
    if (!target || isDone) {
      return;
    }

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (!entry) {
          return;
        }
        if (entry.isIntersecting) {
          setIsVisible(true);
          return;
        }
        if (!once) {
          setIsVisible(false);
        }
      },
      { threshold, rootMargin },
    );
    observer.observe(target);

    return () => observer.disconnect();
  }, [target, isDone, threshold, rootMargin, once]);

  return { ref: setTarget, isVisible };
}

export type { UseScrollRevealOptions, UseScrollRevealResult };
export { useScrollReveal };
