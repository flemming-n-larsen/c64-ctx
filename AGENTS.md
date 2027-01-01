---
type: agent-contract
domain: root
source: c64ref
---

# Rules for AI agents
How to find an answer here, how to use it, and how to change a page. What the repository is for stands in [README.md](README.md) `## What this is for`.

## consumption-rules
Resolve a question in one hop, then read the page. There are two entry paths.

- Agents with text search MUST search [ROUTE.md](ROUTE.md) for a topic or jargon term, or [SYMBOLS.md](SYMBOLS.md) for a `$`-address or KERNAL symbol, then read the matched page. Both files are grep targets and MUST NOT be read whole.
- Agents without text search MUST read [QUICK-ROUTE.md](QUICK-ROUTE.md) `## quick-route`, then read the matched page.
- Agents MUST use a directory `README.md` only when neither entry path resolves, or when the question spans a whole domain.
- Agents MUST read a page's front-matter `summary` before loading its body when more than one candidate matched.
- Agents SHOULD answer from compact local Markdown files when they contain a cited fact.
- Pages about something visible SHOULD have pictures made from their tested example. Agents SHOULD add them when they are missing; see [STYLE.md](STYLE.md) `## pictures`.
- **Mind the color palette.** RGB values and pictures MUST use the Colodore column of [colors/palette.md](colors/palette.md). The older pepto palette from 2001 MUST only be used to read older pictures. A screenshot from VICE has wrong colors by default, and also with a palette file, until its color settings are neutral. Agents MUST take pictures with `scripts/pictures.ps1`, or with the VICE options in [colors/palettes.md](colors/palettes.md), and MUST NOT read RGB values from other screenshots.
- Agents MUST treat a page as unverified unless its front matter has `verified`. Unverified pages MAY be used as a starting point, but agents MUST say the content is unverified and MUST test it, or check it against a primary source, before it ends up in code.
- Information from a source rated `check` or `unreliable` in [sources/README.md](sources/README.md) `## source-trust` MUST be tested or compared with a primary source before it is added to a page as fact. This includes everything from wikis.
- This repository is a lookup index and MUST hold facts only. After a page has been read and checked, wrong content MUST be deleted, or replaced by tested content, without a note on the page that it was wrong. An error in an outside source is listed in [sources/README.md](sources/README.md) `## known-source-errors`, with the evidence. A page MUST NOT be deleted only because nobody has checked it yet.
- **The answer is in this repository.** The goal is to have all relevant C64 information in one place, so an agent never depends on an outside page that can move or vanish. Agents MUST answer from local pages. Links in `## sources` give credit and show where a fact came from; they MUST NOT be given as the answer.
- When no local page covers a question, agents MUST say so. They MUST NOT fill the gap with a link alone. [TOPICS.md](TOPICS.md) lists known gaps and holds no facts.
- Agents MUST NOT read [sources/README.md](sources/README.md) to answer a question. It is a provenance and maintenance artifact; consult it only when a user asks where a fact came from, when two local pages conflict, or when exact upstream wording is required.
- Agents MUST look up how a graphics mode or picture file is built in the RECOIL source before describing it, and MUST NOT guess it from its name; see [tools/graphics-converters.md](tools/graphics-converters.md).
- Agents MUST NOT invent C64 addresses, symbols, register bits, KERNAL entry points, or opcode behavior without a citation.
- A page with a long program shows its most important lines (at most 50) and links to the whole program in `examples/`. Agents MUST read that file before they copy or change the program; the lines on the page do not run alone.
- Agents MAY combine task recipes with domain pages when a user asks for code sequences or practical workflows.

## normative-language
| term | agent interpretation |
|---|---|
| `MUST` | Required for correctness, safe routing, or source-faithful behavior. |
| `SHOULD` | Recommended default; exceptions need context or source support. |
| `MUST NOT` | Forbidden, unsupported, or likely incorrect. |
| `MAY` | Optional or context-dependent. |

## answer-rules
- Answers MUST cite local files when using derived facts from this repository.
- Answers SHOULD cite the upstream URL in a page's `## sources` when local pages intentionally summarize, defer, or expose ambiguity, and MAY cite [sources/README.md](sources/README.md) when the question is about provenance itself.
- Answers MUST state uncertainty when local files intentionally summarize or defer to sources.
- Answers SHOULD use C64 notation from the index: `$`-prefixed hexadecimal addresses, uppercase hardware symbols, and inline code formatting.
- Answers MUST NOT conflate `PETSCII`, screen codes, keyboard scan positions, and character ROM glyph bytes.

## maintenance-rules
- **Written for people and agents.** Every text a person reads MUST go through the `humanizer` skill before it is committed: new pages, changed text on old pages, every `README.md`, and comments on GitHub. If the skill is not installed, get it from [blader/humanizer](https://github.com/blader/humanizer), or follow [STYLE.md](STYLE.md) `## plain-text`, which holds the rules that matter here.
- A rewrite MUST NOT lose information. Agents MUST compare the new text with the old: every address, number, limit, link, table row and line of code is still there, and no sentence says more than the old one did.
- **Every folder has a `README.md`** that is both its index and an introduction. It says in plain words what the folder and the folders below it are about and where a beginner can start, and then lists every page. When a page is added, moved or deleted, its folder's `README.md` MUST be changed in the same commit. The form: [STYLE.md](STYLE.md) `## index-template`.
- New factual pages MUST include front-matter `summary` and `keywords`, and a `## sources` section.
- **Short code on pages, programs in files.** Code on a page MUST be a short snippet of 50 lines or less. A longer program MUST be an `.asm` file in `examples/`, with the same path as its page, and the page MUST link to it and show only the lines that explain the subject, as a `kickass excerpt` copied from the file. Pictures, character sets, sprites, tunes, levels and other data MUST be files beside the program, not long lists of bytes on a page. `scripts/audit.ps1` rejects longer code, excerpts that differ from the file, and files no page uses. How to write them: [STYLE.md](STYLE.md) `## example-files`.
- **Test only what is new or changed.** Agents MUST run tests only for the code and pages they added or changed, and MUST NOT run all tests unless the owner asks. After changes to text only, `scripts/audit.ps1` is enough. Which test belongs to which change: [STYLE.md](STYLE.md) `## verification`.
- New pages SHOULD be atomic enough for agent context use.
- Pages MUST be self-contained: the facts, numbers, tables and code a reader needs are written on the page or on another local page it links to. "See this site" is not content.
- Public pages, manuals and people a page builds on MUST be credited in `## sources`, with the name of the author when it is known, and in [ATTRIBUTION.md](ATTRIBUTION.md). Text and code MUST NOT be copied unless the license allows it. Parts that follow somebody else's code, data or drawings closely MUST NOT be called our own; see [STYLE.md](STYLE.md) `## verification`.
- Before a page is deleted or rewritten, it MUST be compared with its old version. Every subject in the old version MUST keep a home: a tested page, or a row in [TOPICS.md](TOPICS.md) until such a page exists.
- Links between pages MUST point to pages that exist. When a page is moved or deleted, all links to it MUST be changed in the same commit.
- New links MUST be relative Markdown links when pointing inside this repo.
- New factual pages MUST cite supporting local Markdown pages when the facts are already represented locally.
- Pages derived directly from an upstream article MUST cite that specific upstream URL in `## sources`.
- Long prose copied from sources MUST NOT be added when compact tables or bullets are sufficient.
- A topic without a page that turns up during other work SHOULD be added to [TOPICS.md](TOPICS.md). That file is a list of candidates, never a source of facts.
- After adding, removing, or re-describing a page, run `scripts/generate-routes.ps1`. [ROUTE.md](ROUTE.md), [SYMBOLS.md](SYMBOLS.md), and the `## more pages` block in a folder's `README.md` are generated; editing them by hand is overwritten and fails the audit. `## more pages` only stands there while a page is missing from the hand-written tables: move its row up, then run the script again.
