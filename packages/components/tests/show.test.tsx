import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';

import { Show } from '../src';

describe('Show', () => {
  it('renders children when the condition is truthy', () => {
    expect(renderToStaticMarkup(<Show when={true}>yes</Show>)).toBe('yes');
  });

  it('renders the fallback when the condition is falsy', () => {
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

  it('renders nothing when the condition is falsy and there is no fallback', () => {
    expect(renderToStaticMarkup(<Show when={false}>yes</Show>)).toBe('');
  });

  it('passes the value to render and prefers it over children', () => {
    expect(
      renderToStaticMarkup(
        <Show render={user => user.name} when={{ name: 'Ada' }}>
          ignored
        </Show>,
      ),
    ).toBe('Ada');
  });

  it('calls function children only when the condition is truthy', () => {
    const children = vi.fn(() => 'lazy');

    expect(renderToStaticMarkup(<Show when={false}>{children}</Show>)).toBe('');
    expect(children).not.toHaveBeenCalled();

    expect(renderToStaticMarkup(<Show when={true}>{children}</Show>)).toBe('lazy');
    expect(children).toHaveBeenCalledOnce();
  });
});
