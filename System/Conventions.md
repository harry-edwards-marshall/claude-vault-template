# Conventions

## Mermaid Diagrams

When creating Mermaid diagrams, include a theme directive for proper contrast:

```mermaid
%%{init: {'theme': 'neutral'}}%%
flowchart LR
    A --> B
```

Use `neutral` theme — works in both light and dark modes.

## VS Code

For VS Code themes and extension configs: use JSON (no comments), and follow VS Code naming conventions for extension folders. Always validate JSON before writing.

## File Operations

Before searching for files, ask the user for the exact path if not obvious. Do not search multiple wrong locations.

## JTBD Citation Convention

When referencing customer research in any document (PRDs, writeups, status updates, research reports), cite by global J-XXX ID.

Format: `J-001 (Explainability, 10 customers)` or inline: `[J-001]`

Never paraphrase without an ID — it breaks traceability back to the source evidence.

- Quick reference: `08-Resources/Research/Interviews/JTBD_REFERENCE.md`
- Full evidence + quotes: `08-Resources/Research/Interviews/JTBD_Synthesis.md`
