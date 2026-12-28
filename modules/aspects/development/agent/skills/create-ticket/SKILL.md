---
name: create-ticket
description: >
  Write tickets that read the same way every time. Sentence-case titles, fixed body sections
  (Today / What to build / Acceptance / Out of scope / References), and dependencies expressed
  as tracker relations instead of prose. Use when creating, rewriting or styling an issue, or
  when auditing how a set of tickets relate.
---

Write tickets so a reader can answer four questions in order: what happens today, what changes, how you know it landed, and what it deliberately excludes. Then link the rest.

## Template

```markdown
**Today.** One paragraph. Current behaviour, plus the risk or constraint that forces the work.

**What to build.**

* Observable behaviour, one per bullet.
* Each bullet states what a user or the system does, not which file changes.

**Acceptance.** One paragraph, semicolon-separated clauses, each independently checkable. No bullets, no procedure.

**Out of scope.** One paragraph, comma-separated, with inline links for anything already ticketed elsewhere.

**Blocked by.** Only a non-issue blocker (assets, an external sign-off). Issue blockers are relations, not prose.

**References.** Spec section, design doc, chat thread, design file. Image attachments live here, not above the prose.
```

Section order is fixed. `**Blocked by.**`, `**Assumptions.**` and `**Open question.**` are the only extra sections, and they sit after `**Out of scope.**`, before `**References.**`. Omit `**References.**` when there is nothing to point at; never write "None".

## Title

Sentence case, imperative, no trailing period. Imperative means "Add X", "Make Y selectable", "Raise Z", not "X was added".

Capitalize only:

- Product names, when the product has one.
- UI labels that appear verbatim in the interface (`Move`, `Pin`, `Export`).
- Acronyms (`API`, `PDF`, `CSV`, `URL`).

Everything else is lowercase, including words that look important: "report header", "settings page", "saved view". A parenthetical qualifier is fine when it disambiguates (`Import records (CSV or JSON)`) but must not carry the requirement.

## Rules

**Today is state, not history.** Describe what the product does now. If the ticket exists because a prior attempt exists, say so in one clause and move on.

**What to build is behaviour.** "The saved view keeps its filters" — not "add a `persistFilters` flag". Code paths belong in the implementing ticket or the change itself.

**Acceptance is observable and complete.** Every clause must be checkable without reading the code: what a user sees, what survives reload, what must not happen. Cover the negative case the change could break (the record that must keep its previous value, the account with nothing configured).

**Out of scope is a boundary, not a wish list.** Name the adjacent work and link the ticket that owns it. If no ticket owns it, say so plainly — do not imply coverage.

**No duplicated relations.** A hand-written `**Blocks:**` / `**Blocked by:**` list of tickets is a defect: the tracker already renders the relation. Drop the line and fix the relation.

**Do not invent requirements.** If the body is empty or holds only a chat link, write only what the title states, and flag the gap to the user. A plausible-sounding acceptance criterion nobody agreed to is worse than an empty section.

**Vocabulary must match the current design.** When a ticket deletes a UI surface (a dialog, a tooltip), re-point the tickets that named it at the replacement (the panel, the badge). Stale nouns hide real conflicts.

## Dependencies

Express dependencies as tracker relations; the body only explains a *why* the relation cannot carry.

| Situation | Relation |
|---|---|
| B cannot start until A ships | B is blocked by A |
| B is only easier or cleaner after A | related |
| B does nothing until A exists (no entry point, no data) | blocked by, not related |
| A is abandoned in favour of B | B duplicate of A, or A duplicate of B — pick one, never both |
| B is the same work for another object type | related, and say which concept is being copied |

Directional test for `blocked by` vs `related`: if B could be demoed, merged or shown to a customer before A lands, it is `related`. Otherwise it is `blocked by`.

Audit checklist before publishing a set of tickets:

- Every body `**Blocked by.**`/`**Blocks:**` line has a matching relation.
- Every prerequisite named in prose ("only reachable from the toolbar", "depends on the data split") has a relation.
- Every ticket with zero relations gets a second look — most product tickets have at least one.
- Duplicate clusters point one way only.
- A canceled parent with live duplicate children is dead weight; do not build on it.

## Example

```markdown
Title: Make the saved view keep its filters

**Today.** Filters reset whenever a saved view is reopened, because the view stores its columns but not its filter expression.

**What to build.**

* A saved view stores its filters alongside its columns.
* Reopening the view restores them without reapplying the default set.
* Views saved before this change still open.

**Acceptance.** Reopening a saved view restores the filters it was saved with; a view saved with no filters opens unfiltered; clearing filters and saving updates the stored set; all of it survives reload.

**Out of scope.** Sharing views between users, filter presets (ABC-123).

**References.** Spec §3.2; design file — Saved views.
```

## Anti-patterns

| Written | Why it is wrong |
|---|---|
| `**Current state:** Not built.` + `**Context.**` | Two sections for one paragraph; splits state from the reason it matters |
| `**Scope.**` / `**Acceptance for <initiative>.**` | Renamed headings for the same content; the initiative name adds nothing |
| `**Test Plan:**` + bullets | A procedure, not an outcome; collapses into the Acceptance paragraph |
| Acceptance written as bullets | Four sections of bullets read as a checklist with no priority |
| `**Blocks:** ABC-1, ABC-2` | Duplicates the relation graph and drifts from it |
| Title: `Update the Report Header in Preview` | Title case; "report header" is not a proper noun |
| Body: two lines plus `*Drafted by an assistant…*` | No acceptance, no boundary, no reader |
| `**Open question.**` between What to build and Acceptance | Breaks the fixed order; extras go after Out of scope |

## Mechanics

- Bodies are Markdown. Once a ticket references another ticket or embeds an image, the body holds tracker-owned markup for it: carry that markup through a rewrite untouched, and never retype a URL from memory, or the reference stops rendering.
- Re-attaching an image on rewrite is the tracker's job, not a URL edit; keep the original attachment reference and verify it still renders after the write.
- Keep chat channel and thread identifiers out of a body when a plain link will do.
- A write API that takes an internal id will not accept the human key (`PROJ-123`); resolve the key first.
