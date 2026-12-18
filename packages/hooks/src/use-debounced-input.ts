import { useEffect, useState } from 'react';

const DEFAULT_DELAY_MS = 400;

type UseDebouncedInputOptions = {
  /**
   * The committed value the field mirrors, such as a URL search param.
   */
  value: string;

  /**
   * Called once typing has been still for `delay`, or immediately from `commitNow`. Free to
   * normalise what it receives (trim it, drop an empty string): the hook never compares its
   * result back against the draft.
   */
  onCommit: (value: string) => void;

  /**
   * Pause in milliseconds before a keystroke is committed.
   * @default 400
   */
  delay?: number;
};

type UseDebouncedInputResult = {
  /**
   * The text currently shown in the field.
   */
  draft: string;

  /**
   * Updates the draft and restarts the debounce timer.
   */
  changeDraft: (next: string) => void;

  /**
   * Commits the current draft immediately and cancels any pending debounce.
   */
  commitNow: () => void;
};

/**
 * A text field that buffers typing locally and commits it once, after a pause. For a field whose
 * committed value lives somewhere that can change underneath it, such as a URL search param.
 *
 * Doing this inline takes two effects that fight each other: one mirroring the external value
 * back into local state, one debouncing local state outwards. Here the external value is applied
 * during render and the debounce owns the only effect, so a pending keystroke is cancelled by
 * that effect's own cleanup the moment the value changes from outside.
 *
 * @example
 * ```tsx
 * const { draft, changeDraft, commitNow } = useDebouncedInput({ value: search, onCommit: setSearch });
 *
 * return <input value={draft} onChange={event => changeDraft(event.target.value)} onBlur={commitNow} />;
 * ```
 */
function useDebouncedInput({
  value,
  onCommit,
  delay = DEFAULT_DELAY_MS,
}: Readonly<UseDebouncedInputOptions>): UseDebouncedInputResult {
  const [draft, setDraft] = useState(value);
  const [syncedValue, setSyncedValue] = useState(value);

  // Holds the onCommit that was current at the keystroke, and is never compared with `value`: onCommit may normalise, and a comparison would re-arm the timer forever.
  const [pending, setPending] = useState<{ draft: string; commit: (value: string) => void } | null>(null);

  // Adjusting state during render, so an external change never paints a frame of the abandoned draft.
  if (value !== syncedValue) {
    setSyncedValue(value);
    setDraft(value);
    setPending(null);
  }

  useEffect(() => {
    if (pending === null) {
      return;
    }
    const timeout = setTimeout(() => {
      setPending(null);
      pending.commit(pending.draft);
    }, delay);
    return () => clearTimeout(timeout);
  }, [pending, delay]);

  function changeDraft(next: string) {
    setDraft(next);
    setPending({ draft: next, commit: onCommit });
  }

  function commitNow() {
    setPending(null);
    onCommit(draft);
  }

  return { draft, changeDraft, commitNow };
}

export type { UseDebouncedInputOptions, UseDebouncedInputResult };
export { useDebouncedInput };
