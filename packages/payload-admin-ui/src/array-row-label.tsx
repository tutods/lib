'use client';

import { useFormFields, useRowLabel } from '@payloadcms/ui';
import type { JSX } from 'react';

type ArrayRowLabelProps = {
  /**
   * Prefixes the label with the row's 1-based index, zero-padded to two digits (`01: Title`).
   * @default true
   */
  count?: boolean;

  /**
   * Label shown while none of the `fieldToUse` fields has a value.
   * @default "Item"
   */
  fallbackLabel?: string;

  /**
   * Field path, relative to the row, to read the label from. With an array, the first path holding a
   * non-empty string wins.
   */
  fieldToUse: string | string[];

  /**
   * Display text per stored value, for label fields that are selects.
   */
  valueLabels?: Record<string, string>;
};

/**
 * Row label for a Payload `array` field. Names each row after one of its own fields, so collapsed rows can
 * be told apart.
 *
 * @example
 * ```ts
 * // field config
 * {
 *   type: 'array',
 *   admin: {
 *     components: {
 *       RowLabel: {
 *         path: '@tutods/payload-admin-ui#ArrayRowLabel',
 *         clientProps: { fieldToUse: 'title', fallbackLabel: 'Step' },
 *       },
 *     },
 *   },
 * }
 * ```
 */
function ArrayRowLabel({
  count = true,
  fallbackLabel = 'Item',
  fieldToUse,
  valueLabels,
}: Readonly<ArrayRowLabelProps>): JSX.Element {
  const { path, rowNumber } = useRowLabel<Record<string, unknown>>();
  const label = useFormFields(([fields]) =>
    [fieldToUse]
      .flat()
      .map(fieldPath => fields[`${path}.${fieldPath}`]?.value)
      .find((value): value is string => typeof value === 'string' && value.trim().length > 0),
  );

  const trimmed = label?.trim();
  const base = (trimmed && (valueLabels?.[trimmed] ?? trimmed)) || fallbackLabel;

  if (!count || rowNumber === undefined) {
    return <span className="row-label">{base}</span>;
  }

  return <span className="row-label">{`${String(rowNumber + 1).padStart(2, '0')}: ${base}`}</span>;
}

export type { ArrayRowLabelProps };
export { ArrayRowLabel };
