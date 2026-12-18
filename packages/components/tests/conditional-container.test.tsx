import type { ReactNode } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';

import { ConditionalContainer } from '~/components/conditional-contianer';

function Badge({ children, tone }: { children?: ReactNode; tone: string }) {
  return <span data-tone={tone}>{children}</span>;
}

describe('# ConditionalContainer', () => {
  describe('## when the condition is true', () => {
    it('should wrap children in the render element', () => {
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

    it('should accept a component as the element', () => {
      expect(
        renderToStaticMarkup(
          <ConditionalContainer render={{ element: Badge, props: { tone: 'info' } }} when={true}>
            text
          </ConditionalContainer>,
        ),
      ).toBe('<span data-tone="info">text</span>');
    });

    it('should render the element without children', () => {
      expect(renderToStaticMarkup(<ConditionalContainer render={{ element: 'hr' }} when={true} />)).toBe('<hr/>');
    });
  });

  describe('## when the condition is false', () => {
    it('should wrap children in the fallback element', () => {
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

    it('should render bare children without a fallback', () => {
      expect(
        renderToStaticMarkup(
          <ConditionalContainer render={{ element: 'a' }} when={false}>
            text
          </ConditionalContainer>,
        ),
      ).toBe('text');
    });
  });
});
