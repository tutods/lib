'use client';

import { useNav, usePreferences } from '@payloadcms/ui';
import { usePathname } from 'next/navigation';
import { PREFERENCE_KEYS } from 'payload/shared';
import { type JSX, type RefCallback, useCallback } from 'react';

type NavOpenSyncProps = {
  /**
   * The saved `nav` preference: whether the user last left the sidebar open.
   */
  preferredOpen: boolean;
};

const INLINE_QUERY = '(min-width: 1024px)';
const PAYLOAD_SAVES_QUERY = '(min-width: 1441px)';
const TOGGLER_SELECTOR = '.template-default__nav-toggler, .app-header__mobile-nav-toggler';
const INSIDE_SELECTOR = `aside.nav, [role="menu"], ${TOGGLER_SELECTOR}`;

let userChoice: boolean | null = null;
let lastPathname: string | null = null;

function isInline(): boolean {
  return window.matchMedia(INLINE_QUERY).matches;
}

function focusVisibleToggler(): void {
  const togglers = Array.from(document.querySelectorAll<HTMLElement>(TOGGLER_SELECTOR));
  togglers.find(toggler => toggler.offsetParent !== null)?.focus();
}

/**
 * Drives the sidebar's open state around Payload's breakpoints, for a custom `Nav` that uses the drawer rules
 * in `base.css`. Render it once inside the custom `Nav`.
 *
 * From 1024px up the sidebar is an inline column: reopened when the saved preference, or the toggle the user
 * last clicked, says open. Payload only honours that preference above 1440px, so between 1024 and 1440px
 * this component saves the toggle itself. Below 1024px the sidebar is a drawer over the page: closed by
 * default, closed on navigation, on a pointer press outside it and on Escape, with focus returned to the
 * toggler. A drawer toggle is never saved.
 *
 * @example
 * ```tsx
 * <NavOpenSync preferredOpen={navPreferences?.open ?? true} />
 * ```
 */
function NavOpenSync({ preferredOpen }: Readonly<NavOpenSyncProps>): JSX.Element {
  const { navOpen, setNavOpen } = useNav();
  const { setPreference } = usePreferences();
  const pathname = usePathname();

  const syncRef = useCallback<RefCallback<HTMLSpanElement>>(() => {
    const navigated = lastPathname !== null && lastPathname !== pathname;
    lastPathname = pathname;

    if (isInline()) {
      if (!navOpen && (userChoice ?? preferredOpen)) {
        setNavOpen(true);
      }
    } else if (navOpen && navigated) {
      setNavOpen(false);
    }

    function rememberToggle(event: MouseEvent): void {
      if (!(event.target instanceof Element && event.target.closest(TOGGLER_SELECTOR) && isInline())) {
        return;
      }

      userChoice = !navOpen;

      if (!window.matchMedia(PAYLOAD_SAVES_QUERY).matches) {
        void setPreference(PREFERENCE_KEYS.NAV, { open: userChoice }, true);
      }
    }

    function closeOnOutsidePointer(event: PointerEvent): void {
      if (navOpen && !isInline() && event.target instanceof Element && !event.target.closest(INSIDE_SELECTOR)) {
        setNavOpen(false);
      }
    }

    function closeOnEscape(event: KeyboardEvent): void {
      if (event.key !== 'Escape' || !navOpen || isInline() || document.activeElement?.closest('[role="menu"]')) {
        return;
      }

      setNavOpen(false);
      focusVisibleToggler();
    }

    document.addEventListener('click', rememberToggle, true);
    document.addEventListener('pointerdown', closeOnOutsidePointer);
    document.addEventListener('keydown', closeOnEscape);

    return () => {
      document.removeEventListener('click', rememberToggle, true);
      document.removeEventListener('pointerdown', closeOnOutsidePointer);
      document.removeEventListener('keydown', closeOnEscape);
    };
  }, [navOpen, pathname, preferredOpen, setNavOpen, setPreference]);

  return <span ref={syncRef} hidden />;
}

export type { NavOpenSyncProps };
export { NavOpenSync };
