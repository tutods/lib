function lastMatchEnd(text: string, pattern: RegExp): number {
  let end = -1;
  let match = pattern.exec(text);
  while (match) {
    end = match.index + match[0].length;
    match = pattern.exec(text);
  }
  return end;
}

/**
 * Clips text to `maxLength` characters, for a meta description, a title or a card excerpt.
 *
 * Cuts at the last sentence end inside the limit when that keeps at least a third of it, with no
 * ellipsis. Otherwise cuts at the last clause break or word boundary and appends "…".
 *
 * @example
 * ```ts
 * clipDescription('First sentence. Second sentence that runs long.', 30); // 'First sentence.'
 * ```
 */
function clipDescription(text: string, maxLength: number): string {
  if (text.length <= maxLength) {
    return text;
  }
  const window = text.slice(0, maxLength);
  const minCut = maxLength / 3;
  const sentenceEnd = lastMatchEnd(window, /[.!?](?=\s)/g);
  if (sentenceEnd >= minCut) {
    return window.slice(0, sentenceEnd);
  }
  const clauseEnd = lastMatchEnd(window, /[,;:](?=\s)/g);
  const wordEnd = window.lastIndexOf(' ');
  const wordCut = wordEnd > minCut ? wordEnd : maxLength - 1;
  const cut = clauseEnd >= minCut ? clauseEnd - 1 : wordCut;
  return `${window.slice(0, cut).replace(/[\s.,;:!?…—–\-'"«»()[\]]+$/, '')}…`;
}

export { clipDescription };
