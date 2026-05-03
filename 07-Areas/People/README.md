# People

Everyone you work with—colleagues, customers, partners, stakeholders.

## Subfolders

- **Internal/** — Colleagues, teammates, managers, cross-functional partners
- **External/** — Customers, prospects, partners, vendors, community

## What Goes Here

Each person page tracks:
- Name, role, and company
- Meeting history (auto-linked from `00-Inbox/Meetings/`)
- Key context (what they care about, relationship notes)
- Action items involving them
- Ongoing threads and topics
- Working-style docs (User Manual, How to Work With Me — when available)

## Finding Working-Style Documents

Many colleagues publish "user manual", "working with me", or "how to work with me" guides on Confluence. To find them:

1. **Person page first:** Check `05-Areas/People/Internal/` and `External/`. Sections may be titled `## User Manual`, `## User Manual / Working With Me`, or `## How to Work With Me` — treat as equivalent.
2. **If not on person page:** Search Glean Confluence for `"user manual" OR "working with me" OR "how to work with me" OR "way of working"` + person name. For experimental roles, try `"way of working"` or `"product builder"` + name.
3. **Meeting/call prep:** `/meeting-prep` and `/call-prep` surface this content when available.

## Naming Convention

`Firstname_Lastname.md`

## Why Person Pages?

Person pages aggregate everything related to someone in one place. Instead of searching through meeting notes, you have a single page with:
- Full relationship history
- What you've discussed
- What you owe them / they owe you
- Context for your next interaction

## Person Reference Rules

When you reference a person by name (in conversation, meeting prep, documents, etc.):

1. **Check first:** Search `05-Areas/People/Internal/` and `05-Areas/People/External/` for a matching person page (by `Firstname_Lastname.md` convention). Check both full name and common nicknames (e.g. "Alex" vs "Alexander_Johnson").
2. **If found:** Use the existing page for context.
3. **If not found:**
   - Use Glean MCP (`search` with `app: "people"` for potential Mews colleagues, or general `search`/`chat` for broader context) to gather: role, team/company, location, relationship context.
   - Determine Internal vs External: if found in Glean `people` app or clearly Mews context → `05-Areas/People/Internal/`; otherwise → `05-Areas/People/External/`.
   - Create `Firstname_Lastname.md` in the appropriate subfolder, following the existing formats (see `05-Areas/People/Internal/` and `05-Areas/People/External/README.md`).
   - Use placeholder or minimal content for sections where Glean returns no data (e.g. empty `## Action Items` with `- `).
4. **Glean unavailable:** If Glean MCP fails or returns nothing, do **not** create a person file unless there is enough information in local files (vault) to create something valuable. If local context is sufficient, create the page from that; otherwise skip creation and optionally suggest creating one after the next interaction.
5. **Ambiguous names:** If multiple people match, ask the user to clarify before creating.
6. **User Manual / Working With Me:** When creating or updating person pages, search for "user manual", "working with me", "how to work with me", or "way of working" guides. Sources: **Confluence** via Glean — search those terms + person name.
   If found, add a section using any of these headings (`## User Manual`, `## How to Work With Me`, or `## User Manual / Working With Me`) with: (a) a link to the original document, and (b) a concise summary of key working-style points (communication preferences, productivity patterns, feedback style, what helps/drains them, etc.).

## Workflow

1. **Auto-creation** — Claude OS creates/updates person pages when processing meetings (via `/process-meetings`)
2. **Prep** — Before meetings, check their page for context (via `/meeting-prep`)
3. **Manual updates** — Add context as you learn more about them

## Pro Tip

Always check `05-Areas/People/` FIRST when looking for context. Person pages are often the fastest path to relevant information because they aggregate meeting history and context over time.

## Integration

- Meeting notes auto-link to person pages
- Tasks reference people involved
- `/meeting-prep` pulls from person pages
- Action items surface on relevant person pages
