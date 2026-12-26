/**
 * Positions in a gts file and in the TypeScript that Glint makes from it.
 *
 * TypeScript 7 does this itself when it runs a content mapper.
 * Its wasm build cannot run one, so the same rules are here.
 */

/**
 * `[start, length, originalStart, originalLength, kind, features]`,
 * as in the content mapper protocol of TypeScript.
 */
export type Mapping = [number, number, number, number, number, number?];

/**
 * `[originalStart, originalLength, start, end, policy, messageIndex]`
 */
export type Directive = [number, number, number, number, number, number?];

export interface Transformed {
  text: string;
  /** Undefined when the text is the file itself. */
  mappings?: Mapping[];
  diagnostics?: { messageText: string; start: number; length: number }[];
  diagnosticDirectives?: {
    unusedExpectDirectiveDiagnostics: { code: number; messageText: string }[];
    directives: Directive[];
  };
}

export interface Range {
  from: number;
  to: number;
}

export interface FileDiagnostic extends Range {
  message: string;
  severity: 'error' | 'warning' | 'info';
}

const VERBATIM = 0;
const EXPECT = 1;

export const Feature = { Hover: 1 << 0, Completion: 1 << 2 };

function smallest(mappings: Mapping[], matches: (mapping: Mapping) => boolean) {
  let best: Mapping | undefined;

  for (const mapping of mappings) {
    if (matches(mapping) && (!best || mapping[1] < best[1])) best = mapping;
  }

  return best;
}

/**
 * Where a position of the file is in the generated TypeScript.
 */
export function toGenerated(
  { mappings }: Transformed,
  position: number,
  feature: number
): number | undefined {
  if (!mappings) return position;

  const mapping = smallest(
    mappings,
    ([, , start, length, kind, features]) =>
      kind === VERBATIM &&
      position >= start &&
      position <= start + length &&
      (features === undefined || Boolean(features & feature))
  );

  return mapping && mapping[0] + position - mapping[2];
}

/**
 * The part of the file that a range of the generated TypeScript comes from.
 */
export function toOriginal(
  { mappings }: Transformed,
  start: number,
  end: number
): Range | undefined {
  if (!mappings) return { from: start, to: end };

  const at = (position: number) =>
    smallest(mappings, ([from, length]) => position >= from && position < from + length);

  const first = at(start);
  const last = at(Math.max(start, end - 1));

  if (!first || !last) return;

  const from = first[4] === VERBATIM ? first[2] + start - first[0] : first[2];
  const to = last[4] === VERBATIM ? last[2] + end - last[0] : last[2] + last[3];

  return { from, to: Math.max(from, to) };
}

/**
 * The compiler's diagnostics, at their place in the file, with
 * `@glint-ignore` and `@glint-expect-error` applied.
 */
export function diagnosticsOf(
  transformed: Transformed,
  reported: { pos: number; end: number; message: string; severity: FileDiagnostic['severity'] }[]
): FileDiagnostic[] {
  const result: FileDiagnostic[] = [];
  const { directives = [], unusedExpectDirectiveDiagnostics: unused = [] } =
    transformed.diagnosticDirectives ?? {};
  const used = new Set<Directive>();

  for (const { messageText, start, length } of transformed.diagnostics ?? []) {
    result.push({ from: start, to: start + length, message: messageText, severity: 'error' });
  }

  for (const { pos, end, message, severity } of reported) {
    const covering = directives.filter(([, , start, stop]) => pos >= start && pos < stop);

    if (covering.length > 0) {
      // An error in ignored code does not count as the expected one.
      if (covering.every((directive) => directive[4] === EXPECT)) {
        for (const directive of covering) used.add(directive);
      }

      continue;
    }

    const range = toOriginal(transformed, pos, end);

    if (range) result.push({ ...range, message, severity });
  }

  for (const directive of directives) {
    const [start, length, , , policy, index = 0] = directive;
    const message = unused[index]?.messageText;

    if (policy !== EXPECT || used.has(directive) || !message) continue;

    result.push({ from: start, to: start + length, message, severity: 'error' });
  }

  return result;
}
