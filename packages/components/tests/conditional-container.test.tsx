import type { ReactNode } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';

import { ConditionalContainer } from '../src';

function Badge({ children, tone }: { children?: ReactNode; tone: string }) {
  return <span data-tone={tone}>{children}</span>;
}

describe('ConditionalContainer', () => {
  it('wraps children in the render element when the condition is true', () => {
    expect(
      renderToStaticMarkup(
        <ConditionalContainer
          fallback={{ element: 'div' }}
          render={{ element: 'a', props: { href: '/home' } }}
          when={true}
        >
          text
        </ConditionalContainer>,
      ),
    ).toBe('<a href="/home">text</a>');
  });

  it('wraps children in the fallback element when the condition is false', () => {
    expect(
      renderToStaticMarkup(
        <ConditionalContainer
          fallback={{ element: 'button', props: { type: 'button' } }}
          render={{ element: 'a' }}
          when={false}
        >
          text
        </ConditionalContainer>,
      ),
    ).toBe('<button type="button">text</button>');
  });

  it('renders bare children when the condition is false and there is no fallback', () => {
    expect(
      renderToStaticMarkup(
        <ConditionalContainer render={{ element: 'a' }} when={false}>
          text
        </ConditionalContainer>,
      ),
    ).toBe('text');
  });

  it('accepts a component as the element', () => {
    expect(
      renderToStaticMarkup(
        <ConditionalContainer render={{ element: Badge, props: { tone: 'info' } }} when={true}>
          text
        </ConditionalContainer>,
      ),
    ).toBe('<span data-tone="info">text</span>');
  });

  it('renders the element without children', () => {
    expect(renderToStaticMarkup(<ConditionalContainer render={{ element: 'hr' }} when={true} />)).toBe('<hr/>');
  });
});
