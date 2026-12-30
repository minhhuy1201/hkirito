---
name: artifact-style
description: "House structure and look for work artifacts (claude.ai web pages). Use before writing or restyling a project board, a report or test result, an explainer, or a plan page."
---

# Artifact style

Every work page reads as one set: same skeleton, same type and colour, same blocks. The skeleton and all CSS live in [`template.html`](template.html).

**In scope:** boards, reports, test results, explainers, plans. **Out of scope:** Slides, Docs, Data, Design and Motion artifacts, games, UI mockups, personal pages.

This skill is the user's design system, so it replaces the artifact server's `design` topic and its style cards. The server's `pages` topic still sets the technical rules: read it before the first publish of a session. This skill does not authorise publishing.

An edit to a page that already has another look keeps that look. Move it to this style only when the user asks.

## 1. Pick the page type

| Type | Yellow opening band shows | Then, in order |
|---|---|---|
| **Board** (ongoing project, several readers) | Where the project stands, as steps | Conditions before release, work per role, help wanted. Other tabs: one per reader or question |
| **Report** (finding, comparison, test result) | The finding, with its one chart | What to do, evidence, open problems, how it was tested, limits |
| **Explainer** (how something works) | The mechanism in one picture | A worked example, each part, cases where it breaks, terms |
| **Plan** (work not started) | The goal and the order of work, as steps | Who does what, done conditions, risks, questions to settle |

Use tabs when the page serves three or more readers, or runs past about seven sections. Otherwise delete the `nav` and every `data-view`, and keep one scroll. The first tab is always the current state.

Done when you can name the type, the reader of each tab, and the one sentence the yellow band says.

## 2. Fill the template

Copy `template.html` to a working file and replace every `{{...}}`. Delete the blocks the page does not need. Build new content from the existing blocks before you write new CSS.

**Text**

- Write in Vietnamese unless the user names another language. Set `lang` to match.
- The header holds the `h1` and one small line: who the page is for, what must not be written in it, which numbers are made up, and the update date.
- Each `h2` states its point as a sentence a reader could repeat: "Code đã xong, nhưng chưa đưa cho người dùng thật được", not "Tổng quan".
- Explain a domain term in plain words where it first appears.
- State each fact once. Link to its section from everywhere else.
- Put a caveat beside the number it qualifies. Say who checked a claim: a person, an agent, or nobody yet.
- A report or a board with test results ends with what the test does not prove.
- Real client names and business figures stay off the page. Use invented values and say so in the header line.

**Colour carries meaning**

- Yellow: the opening band, the active tab, the chosen or recommended option, and one `.note` per section at most. Inside the yellow band the CSS turns the chosen bar and the SVG `.pick` shape black, and the `.note` white.
- Black: done. White with a solid border: partly done. Dashed border: not started.
- Red: an error, a failure or a blocker, never decoration.
- Bands alternate white and `.alt`. Each tab opens with at most one yellow band.

**Blocks**

| Need | Block |
|---|---|
| Progress or order of work | `.steps` |
| Pass, partial and fail counts | `.res` with `.key` |
| Compare amounts | `.bars` |
| Items with several attributes | `table.stack` inside `.scroll` |
| Work per role | `.four.roles` |
| Short points with a title | `.two` with `.row` |
| The one thing not to miss | `.note` |
| Long reference, history, full lists | `details.more` |
| Flow or architecture | `figure` with inline SVG inside `.scroll`; `.pick` and `.pick-text` mark the main part |

Show a fact as a block or as prose, not both. Votes, sign-ups and other shared state need the server's `describe_capabilities` first.

## 3. Check

- `grep -n '{{' <file>` prints nothing.
- Every `href="#..."` has a matching `id`, and each `id` is ASCII letters, digits and hyphens.
- `claude:search` describes this page, not the template.
- When a browser is at hand, look once at 1280px and once at 400px, in light and in dark: no sideways page scroll, no unreadable text.

On a later update, change the date in the header line, the opening band and every section the news makes untrue, in the same edit.
