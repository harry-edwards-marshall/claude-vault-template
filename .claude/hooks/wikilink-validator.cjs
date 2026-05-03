#!/usr/bin/env node
/**
 * PostToolUse hook: Warn on broken [[wikilinks]] after Write or Edit on .md files.
 *
 * Resolves each wikilink target against the vault file index.
 * Outputs a warning to Claude's context — does not block.
 *
 * Skips:
 * - Numeric links like [[1]], [[2]] (table artefacts)
 * - Jira IDs like [[PROJ-123]]
 * - Links shorter than 3 characters
 * - Links that look like URLs
 * - Links inside fenced code blocks
 * - Internal anchor-only links like [[#heading]]
 */
const fs = require('fs');
const path = require('path');

let input;
try {
  input = JSON.parse(fs.readFileSync(0, 'utf-8'));
} catch (e) {
  process.exit(0);
}

const filePath = input.tool_input?.file_path || '';
if (!filePath || !filePath.endsWith('.md')) process.exit(0);

const VAULT = process.env.CLAUDE_PROJECT_DIR || process.cwd();

// ── build vault index ─────────────────────────────────────────────────────────

function buildIndex(root) {
  const byRel  = new Set(); // normalised rel path without .md
  const byBase = new Set(); // lowercase basename without .md
  const SKIP   = new Set(['.git', '.claude', 'core']);

  function walk(dir) {
    let entries;
    try { entries = fs.readdirSync(dir, { withFileTypes: true }); } catch { return; }
    for (const e of entries) {
      if (SKIP.has(e.name)) continue;
      const full = path.join(dir, e.name);
      if (e.isDirectory()) {
        walk(full);
      } else if (e.name.endsWith('.md')) {
        const rel = path.relative(root, full).slice(0, -3); // strip .md
        byRel.add(rel.toLowerCase());
        byBase.add(path.basename(rel).toLowerCase());
      }
    }
  }

  walk(root);
  return { byRel, byBase };
}

// ── extract wikilinks from content ───────────────────────────────────────────

function extractLinks(content) {
  // Strip fenced code blocks so we don't validate code examples
  const stripped = content.replace(/```[\s\S]*?```/g, '').replace(/`[^`]+`/g, '');

  const links = [];
  const re = /\[\[([^\]]+)\]\]/g;
  let m;
  while ((m = re.exec(stripped)) !== null) {
    let target = m[1].split('|')[0].trim(); // strip display text
    target = target.split('#')[0].trim();   // strip heading anchor
    if (target) links.push(target);
  }
  return links;
}

function shouldSkip(target) {
  if (target.length < 3)                  return true; // [[1]], [[2]] table artefacts
  if (/^\d+$/.test(target))               return true; // purely numeric
  if (/^[A-Z]{2,5}-\d+/.test(target))     return true; // Jira ID: PROJ-123
  if (/^https?:\/\//.test(target))        return true; // URL
  return false;
}

function resolveLink(target, index) {
  const norm = target.toLowerCase().replace(/\.md$/, '');
  // 1. Exact relative path from vault root
  if (index.byRel.has(norm)) return true;
  // 2. Basename-only match (wikilink without path)
  const base = path.basename(norm);
  if (index.byBase.has(base)) return true;
  return false;
}

// ── main ──────────────────────────────────────────────────────────────────────

try {
  if (!fs.existsSync(filePath)) process.exit(0);
  const content = fs.readFileSync(filePath, 'utf-8');
  const links   = extractLinks(content).filter(l => !shouldSkip(l));

  if (links.length === 0) process.exit(0);

  const index  = buildIndex(VAULT);
  const broken = links.filter(l => !resolveLink(l, index));

  if (broken.length > 0) {
    const rel = path.relative(VAULT, filePath);
    const msg = [
      `Warning: ${broken.length} broken wikilink${broken.length > 1 ? 's' : ''} in ${rel}:`,
      ...broken.map(l => `  [[${l}]]`),
    ].join('\n');
    process.stdout.write(msg + '\n');
  }
} catch {
  // never block on failure
}

process.exit(0);
