import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';

import { Show } from '~/components/show';

describe('# Show', () => {
  describe('## when the condition is truthy', () => {
    it('should render children', () => {
      expect(renderToStaticMarkup(<Show when={true}>yes</Show>)).toBe('yes');
    });

    it('should pass the value to render and prefer it over children', () => {
      expect(
        renderToStaticMarkup(
          <Show render={user => user.name} when={{ name: 'Ada' }}>
            ignored
          </Show>,
        ),
      ).toBe('Ada');
    });

    it('should call function children once', () => {
      const children = vi.fn(() => 'lazy');

      expect(renderToStaticMarkup(<Show when={true}>{children}</Show>)).toBe('lazy');
      expect(children).toHaveBeenCalledOnce();
    });
  });

  describe('## when the condition is falsy', () => {
    it('should render the fallback', () => {
      for (const when of [false, null, undefined, 0, '']) {
        expect(
          renderToStaticMarkup(
            <Show fallback="no" when={when}>
              yes
            </Show>,
          ),
        ).toBe('no');
      }
    });

    it('should render nothing without a fallback', () => {
      expect(renderToStaticMarkup(<Show when={false}>yes</Show>)).toBe('');
    });

    it('should not call function children', () => {
      const children = vi.fn(() => 'lazy');

      expect(renderToStaticMarkup(<Show when={false}>{children}</Show>)).toBe('');
      expect(children).not.toHaveBeenCalled();
    });
  });
});
