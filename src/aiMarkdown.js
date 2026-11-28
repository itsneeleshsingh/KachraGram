// Some model responses collapse all Markdown table rows onto one line.
// Only repair lines with an unambiguous header and separator of equal width.
export function normalizeAiMarkdown(value) {
  return String(value ?? '').replace(/\r\n?/g, '\n').split('\n').map(line => {
    if (!/^\s*\|/.test(line) || /\\\||`/.test(line)) return line;
    const parts = line.trim().split(/\|\s+\|/);
    if (parts.length < 3) return line;
    const content = part => part.trim().replace(/^\|\s*/, '').replace(/\s*\|$/, '').trim();
    const cells = part => content(part).split('|').map(cell => cell.trim());
    const columns = cells(parts[0]).length;
    const separator = cells(parts[1]);
    if (columns < 2 || separator.length !== columns || !separator.every(cell => /^:?-{3,}:?$/.test(cell))) return line;
    if (!parts.slice(2).every(part => cells(part).length === columns)) return line;
    return parts.map(part => `| ${content(part)} |`).join('\n');
  }).join('\n');
}
