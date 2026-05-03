---
name: create-customer-journey-map
description: Generates a customer journey map given a number of analysed customer calls
---

---
name: journey-map
description: Create a production-grade HTML user journey map from one or more processed customer interview transcripts or call notes. Use this skill whenever the user provides customer research, interview transcripts, call summaries, or discovery notes and wants to visualise a user journey, workflow map, experience map, or pain/opportunity analysis as a deliverable. Also trigger when the user says "journey map", "experience map", "workflow map", or "user journey" in the context of research synthesis. The output is a standalone dark-themed HTML file with a scrollable phase grid, emotion curve, and structured pains and opportunities rows — suitable for stakeholder presentations.
---

# Journey Map Skill

Synthesise one or more customer interview transcripts or call notes into a production-grade, standalone HTML user journey map. The output should be immediately presentable to product stakeholders.

---

## Step 1 — Extract persona and workflow from transcripts

Read all provided transcripts carefully before writing any code. Extract:

**Persona**
- Name / role / company or portfolio type
- Tech stack / tools in use
- Who they report to and how often
- Reporting cadence and stakeholder types

**Workflow phases** (aim for 4–7 phases)
- What discrete stages does their workflow have?
- What time does each phase happen, or what triggers it?
- What is the goal of each phase?

**For each phase extract:**
- **Tools used** — every piece of software, spreadsheet, or manual process touched
- **Actions** — 2–4 concrete steps they take (not aspirations, actual behaviours observed in the transcript)
- **Inner monologue** — one verbatim or near-verbatim quote that captures what they're thinking. Favour quotes that reveal anxiety, confusion, or a decision under pressure. If no direct quote exists, reconstruct a plausible first-person thought from the evidence.
- **Emotional state** — one word that best describes their emotion (Routine, Engaged, Focused, Stressed, Deciding, Relieved, Frustrated, etc.)
- **Pains** — problems, blockers, and friction points. Classify each as Critical (hard blocker, makes a tool "worthless", forces a workaround system to exist) or Friction (repetitive, fragile, or manual but not a complete blocker)
- **Opportunities** — product interventions that would eliminate or reduce each pain. Classify each as High Impact (eliminates a Critical pain or a manual workaround system) or Quick Win (reduces friction without deep platform work)

**Cross-transcript synthesis**: If multiple transcripts are provided, look for patterns — pains that appear across multiple users carry higher weight. Note if a pain is universal or unique to one participant.

---

## Step 2 — Map emotional arc

Plot the emotional arc across all phases on a scale from High (positive, energised) to Low (stressed, frustrated). The arc should be a natural curve, not flat. Stressed / decision phases should dip; resolution / output phases should rise. Use this arc to drive SVG node placement in the emotion curve row.

Assign each phase an emotion label and a semantic colour:
- **Purple** `#9b7dff` — routine, engaged, positive, productive, or any primary product touchpoint
- **Rose** `#d96060` — stressed, frustrated, or critical blocker
- **Amber** `#c4915a` — friction, manual dependency, decision under pressure, worn down

---

## Step 3 — Generate the HTML file

Build a single self-contained `.html` file. Save it to `/mnt/user-data/outputs/[persona-name]-journey-map.html`.

### Design system — use exactly these values

```css
:root {
  --bg:        #09090d;
  --bg-mid:    #0b0b0f;
  --bg-card:   #111116;
  --bg-label:  #0d0d12;
  --bg-stripe: #0a0a0e;

  --bd:        rgba(255,255,255,0.055);
  --bd-mid:    rgba(255,255,255,0.09);
  --bd-bright: rgba(255,255,255,0.12);

  --pu:     #9b7dff;  --pu-hi: #b89fff;
  --pu-bg:  rgba(155,125,255,0.07);
  --pu-dim: rgba(155,125,255,0.11);
  --pu-bd:  rgba(155,125,255,0.24);

  --ro:     #d96060;
  --ro-bg:  rgba(217,96,96,0.08);
  --ro-dim: rgba(217,96,96,0.11);
  --ro-bd:  rgba(217,96,96,0.22);

  --am:     #c4915a;  --am-hi: #d9a870;
  --am-bg:  rgba(196,145,90,0.08);
  --am-dim: rgba(196,145,90,0.11);
  --am-bd:  rgba(196,145,90,0.22);

  --tx:     #d8d8e8;
  --tx-mid: #6e6e90;
  --tx-dim: #383850;

  --lw: 116px;   /* label column width */
  --cw: 268px;   /* phase column width */
}
```

**Fonts** — load from Google Fonts:
- `Plus Jakarta Sans` (800, 700, 600, 500, 400) — headings, phase titles, persona avatar
- `DM Mono` (500, 400) — labels, chips, badges, SVG annotations
- Body copy — `Plus Jakarta Sans` 400

**Phase column tints** — assign based on dominant emotion:
- Purple-tinted phase → `rgba(155,125,255, 0.032)`
- Rose-tinted phase → `rgba(217,96,96, 0.042)`
- Amber-tinted phase → `rgba(196,145,90, 0.032)`
- Neutral phase → `rgba(255,255,255, 0.010)` to `0.022` — vary adjacent neutral phases slightly so they read as distinct columns

---

### Grid structure

```
grid-template-columns: var(--lw) repeat(N, var(--cw))
```

Where N = number of phases (4–7). The grid has these rows in order:
1. Stage headers
2. Tools
3. Actions
4. Mindset
5. Emotion curve (SVG, spans all phase columns)
6. Pains
7. Opportunities

**Label column** is `position: sticky; left: 0; z-index: 20` so it stays visible when the user scrolls.

---

### Component CSS patterns

#### Row labels
Plain text with a coloured left-rule accent. No icons.
```css
.rl {
  padding: 16px 12px;
  background: var(--bg-label);
  border-right: 1px solid var(--bd-bright);
  position: sticky; left: 0; z-index: 20;
}
.rl-label {
  font-family: 'DM Mono', monospace;
  font-size: 9.5px; font-weight: 500;
  text-transform: uppercase; letter-spacing: 0.1em;
  color: var(--tx-mid);
  border-left: 2px solid var(--tx-dim); /* override per row with semantic colour */
  padding-left: 8px;
}
```

#### Phase headers
2px coloured top bar (gradient to transparent) + number + title + time/trigger badge.
```css
.ph { padding: 18px 20px 16px; background: var(--bg-label); position: relative; }
.ph-bar { position: absolute; top: 0; left: 0; right: 0; height: 2px; }
.ph-num { font-family: 'DM Mono', monospace; font-size: 9px; color: var(--tx-dim); letter-spacing: 0.2em; }
.ph-title { font-size: 14px; font-weight: 700; color: #fff; line-height: 1.3; }
.ph-meta { font-family: 'DM Mono', monospace; font-size: 8.5px; padding: 2px 8px; border-radius: 3px; }
```

For the last phase header (resolution/reporting): use the header bar at `rgba(155,125,255,0.28)` — slightly dimmer than an opening purple phase — so it reads as resolution, not a repeat of the opening.

#### Cards
All cards share a base structure with title on its own line at weight 600, body below at weight 400.
```css
.card { border-radius: 6px; padding: 10px 12px; border: 1px solid var(--bd-mid); background: rgba(255,255,255,0.025); color: rgba(208,208,228,0.62); }
.card-title { display: block; font-size: 12px; font-weight: 600; margin-bottom: 4px; }
.card-body  { display: block; font-size: 12px; font-weight: 400; line-height: 1.55; }

/* Pain — critical */
.pain-crit { background: var(--ro-bg); border: 1px solid var(--ro-bd); border-left: 2px solid var(--ro); border-radius: 0 6px 6px 0; color: rgba(228,188,188,0.68); }
.pain-crit .card-title { color: var(--ro); }

/* Pain — friction */
.pain-warn { background: var(--am-bg); border: 1px solid var(--am-bd); border-left: 2px solid var(--am); border-radius: 0 6px 6px 0; color: rgba(225,202,172,0.65); }
.pain-warn .card-title { color: var(--am-hi); }

/* Opportunity — high impact */
.opp-high { background: var(--pu-bg); border: 1px solid var(--pu-bd); border-left: 2px solid var(--pu); border-radius: 0 6px 6px 0; color: rgba(198,188,238,0.68); }
.opp-high .card-title { color: var(--pu-hi); }

/* Opportunity — quick win */
.opp-quick { background: rgba(155,125,255,0.04); border: 1px solid rgba(155,125,255,0.14); border-left: 2px solid rgba(155,125,255,0.42); border-radius: 0 6px 6px 0; color: rgba(190,182,232,0.58); }
.opp-quick .card-title { color: rgba(184,159,255,0.72); }
```

#### Tool chips
```css
.chip { display: inline-flex; align-items: center; gap: 5px; font-family: 'DM Mono', monospace; font-size: 9px; text-transform: uppercase; letter-spacing: 0.06em; padding: 3px 8px; border-radius: 4px; border: 1px solid transparent; white-space: nowrap; }
.chip-dot { width: 4px; height: 4px; border-radius: 50%; }

/* Colour by tool type */
.ch-product { background: var(--pu-bg); color: var(--pu-hi); border-color: var(--pu-bd); }   /* primary product touchpoint */
.ch-manual  { background: var(--am-bg); color: var(--am-hi); border-color: var(--am-bd); }   /* manual workaround (e.g. Excel) */
.ch-partner { background: var(--pu-dim); color: #c0a8ff; border-color: var(--pu-bd); }       /* partner/integrated tool */
.ch-ext     { background: rgba(255,255,255,0.04); color: var(--tx-mid); border-color: var(--bd-mid); } /* external/benchmark */
.ch-pain    { background: var(--ro-bg); color: var(--ro); border-color: var(--ro-bd); }       /* tool = explicit pain signal */
```

Below the chips, add a small tool note in DM Mono 8px if the tool represents a dependency or gap:
```css
.tool-note    { font-family: 'DM Mono', monospace; font-size: 8px; font-weight: 500; text-transform: uppercase; letter-spacing: 0.08em; color: var(--am); opacity: 0.58; }
.tool-note-ro { color: var(--ro); }
```

#### Mindset block
Thought + feeling combined in one block. Quote on top (italic, with contextual `"` mark), emotion tags below.
```css
.mindset-block { padding: 10px 12px; border-radius: 6px; background: rgba(255,255,255,0.022); border: 1px solid var(--bd-mid); }
/* Override border-color on stressed/friction phases: border-color: var(--ro-bd) or var(--am-bd) */

.mindset-quote { font-size: 12px; font-style: italic; color: rgba(205,205,230,0.52); line-height: 1.55; margin-bottom: 9px; padding-bottom: 9px; border-bottom: 1px solid var(--bd); padding-left: 18px; position: relative; }
.mindset-quote::before { content: '"'; position: absolute; left: 0; top: -2px; font-size: 20px; color: var(--pu); opacity: 0.4; font-family: Georgia, serif; }

/* Apply .mq-ro or .mq-am to quote element on stressed/friction phases */
.mindset-quote.mq-ro::before { color: var(--ro); }
.mindset-quote.mq-am::before { color: var(--am); }

.mtag { font-family: 'DM Mono', monospace; font-size: 9px; font-weight: 500; text-transform: uppercase; letter-spacing: 0.07em; padding: 2px 8px; border-radius: 3px; }
.mtag-pos  { background: var(--pu-dim); color: var(--pu-hi); }   /* positive emotion */
.mtag-neg  { background: var(--ro-dim); color: var(--ro); }       /* stressed / frustrated */
.mtag-warn { background: var(--am-dim); color: var(--am-hi); }    /* friction / uncertain / worn down */
.mtag-neu  { background: rgba(255,255,255,0.05); color: rgba(200,200,220,0.4); } /* neutral */
```

Emotion tag rules:
- A phase cannot have both a `.mtag-pos` (purple) tag AND an amber border — they contradict. If the border is amber, use `.mtag-neu` or `.mtag-warn` only.
- "Decisive" is better than "Confident" when the emotion is acting-under-uncertainty, not ease.

#### Pains and Opportunities row prominence
Use border framing on these rows — not background override — so column tints are preserved:
```css
.row-prominent-ro { border-top: 1px solid rgba(217,96,96,0.18) !important; border-bottom: 1px solid rgba(217,96,96,0.18) !important; }
.row-prominent-pu { border-top: 1px solid rgba(155,125,255,0.16) !important; border-bottom: 1px solid rgba(155,125,255,0.16) !important; }
```
Apply `.row-prominent-ro` to every content cell in the Pains row, and `.row-prominent-pu` to every cell in the Opportunities row.

#### Action list items
```css
.aitem { font-size: 12px; line-height: 1.55; font-weight: 400; color: rgba(208,208,228,0.62); padding-left: 14px; position: relative; }
.aitem::before { content: ''; position: absolute; left: 0; top: 9px; width: 4px; height: 4px; border-radius: 50%; background: var(--tx-dim); }
.aitem b { font-weight: 600; color: rgba(218,218,238,0.82); }
```

---

### Emotion curve SVG

The SVG spans all phase columns (`grid-column: 2 / -1`), width = N × 268px, height = 158px.

**Node placement rules:**
- Each node sits at x = `(phase_index - 1) × 268 + 134` (true phase centre — do not round)
- High emotion → y ≈ 46–80
- Neutral → y ≈ 80–96
- Low/stressed → y ≈ 120–150

**Curve**: smooth bezier through all nodes. Use `stroke="url(#cg)"` with a horizontal linear gradient matching semantic colours.

**Area fill**: Use a horizontal gradient `ag` (x1=0 x2=1) — NOT a vertical one — so the fill colour under each node matches the curve semantics (purple under engaged phases, rose under stressed nadir, amber under decision phase). This ensures the fill and stroke never contradict each other.

**Stressed node**: Give it a larger radius (r=17–18), a 2px stroke, and a soft glow halo (`r=24`, `fill="rgba(217,96,96,0.07)"`) to signal it as the emotional low point.

**Label pills**: Pill rect at `cx - 32, cy - 30` (width 64–72, height 15, rx=7.5) + DM Mono 7px text centred on cx, cy - 22.

**Phase divider lines** at x = 268, 536, 804... in `rgba(255,255,255,0.04)`.

**Neutral baseline** dashed line at y=94 in `rgba(255,255,255,0.04)`, annotated HIGH / NEUTRAL / LOW in 7px DM Mono.

**Stressed zone tint**: `<rect>` behind the stressed phase column in `rgba(217,96,96,0.038)`.

---

### Header section

```html
<div style="padding: 44px 52px 32px; border-bottom: 1px solid var(--bd-bright);">
  <!-- Left: eyebrow + H1 + subtitle with inline colour spans -->
  <!-- Right: persona card with avatar initial, name, role, and 3-row metadata grid -->
  <!-- Below: colour key — 3 items, inline, DM Mono 8.5px -->
</div>
```

**Persona card** — compact card, `border-radius: 10px`. Avatar is a circle with the persona's initial in purple.

**Colour key** — three entries only:
- Purple swatch → "Primary product · High-impact opportunity"
- Rose swatch → "Critical pain / hard blocker"
- Amber swatch → "Workflow friction · Manual dependency · Decision"

Each swatch is `10px × 2.5px`, `border-radius: 2px`.

---

### Scroll hint

Between the header and the grid, add:
```html
<div style="padding: 14px 52px 0; display:flex; align-items:center; gap:10px;">
  <span style="font-family:'DM Mono',monospace; font-size:8.5px; text-transform:uppercase; letter-spacing:0.16em; color:var(--tx-dim);">Scroll to view all N phases</span>
  <span style="display:flex; gap:3px; align-items:center;">
    <!-- 3 dots: opacity 0.5, 0.3, 0.15 in purple -->
  </span>
</div>
```

---

### Footer

```html
<div style="padding:16px 52px; border-top:1px solid var(--bd); display:flex; justify-content:space-between;">
  <span>[Persona name] · [Portfolio/Company] </span>
  <span>[Product/Research context] · [Year]</span>
</div>
```

Both spans: DM Mono 9px, uppercase, `letter-spacing: 0.14em`, `color: var(--tx-dim)`.

---

## Design integrity rules

These rules were hard-won through iterative review. Do not break them.

1. **Three semantic colours only** — purple, rose, amber. No additional accent colours. Violet, steel, slate are not part of this system.

2. **Column tints must be distinct** — no two adjacent neutral-tinted phases should use the same `rgba` value. Vary by at least `0.010` opacity.

3. **Phase bar intensity follows the arc** — the opening phase (purple, full intensity) sets the maximum. The closing phase should be noticeably dimmer (`0.28` vs `0.5`) so it reads as resolution, not a repeat.

4. **Row label text is always plain** — no emoji, no icon, no symbol prefix. Label text + 2px coloured left rule only.

5. **Card title and body are visually distinct** — title: 12px weight 600. Body: 12px weight 400. They must not look the same.

6. **Pains and Opportunities are the primary deliverable** — they get border-framing prominence. Every other row is context.

7. **Mindset quote mark colour matches phase emotion** — purple for positive/neutral phases, rose for stressed, amber for friction/decision. Never mix the quote mark colour with a contradicting border colour.

8. **An amber-bordered mindset block cannot contain purple positive tags** — if the border is amber, all tags should be `.mtag-neu` or `.mtag-warn`.

9. **SVG nodes are at exact phase centres** — x = `(index - 1) × column_width + (column_width / 2)`. Integer arithmetic only. No approximation.

10. **Area fill is a horizontal gradient** — never vertical. It must track the same colour logic as the curve stroke.

11. **`!important` background overrides on prominent rows break column tints** — use border framing instead.

12. **No dead CSS** — if a class is defined, it must be used. Remove it if not.

---

## Multi-transcript synthesis

When 2+ transcripts are provided:

- **Merge pains** — if the same pain appears in multiple transcripts, note the count ("3 of 4 participants"). Pains that are universal get `.pain-crit` regardless of severity — shared suffering is always a blocker at product scale.
- **Divergent pains** — if only one participant mentions a pain, add it as `.pain-warn` and note it as isolated. Do not discard it.
- **Opportunities weighted by pain universality** — an opportunity that addresses a universal pain is always `.opp-high`.
- **Phases should reflect the composite workflow** — if participants do things in different orders, use the most common or logical sequence and note variations in the actions row.
- **Mindset quotes** — prefer verbatim quotes. If synthesising across multiple participants, pick the quote that best represents the composite experience for that phase.

---

## Output checklist

Before saving, verify:

- [ ] Persona card has name, role, and at least 3 metadata rows
- [ ] All phases have: header bar in semantic colour, phase number, title, time or trigger badge
- [ ] Tools row: every tool has correct chip class; manual workarounds are `.ch-manual` (amber)
- [ ] Actions row: 2–4 bullets per phase, bold on the key action noun
- [ ] Mindset row: one quote per phase, 2 emotion tags, quote mark colour matches phase
- [ ] Emotion curve: nodes at exact phase centres, area fill is horizontal gradient, stressed node has halo
- [ ] Pains row: all cells have `row-prominent-ro` class; each card has a distinct title
- [ ] Opportunities row: all cells have `row-prominent-pu` class; High Impact opps directly address Critical pains
- [ ] Colour key is correct and complete in the header
- [ ] Scroll hint is present
- [ ] No dead CSS classes defined but unused
- [ ] Adjacent neutral phases have different tint values
- [ ] Phase 1 header bar is at full intensity; last phase header bar is visibly dimmer
- [ ] File is a single self-contained `.html` file with no external dependencies except Google Fonts