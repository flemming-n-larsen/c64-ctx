---
type: style
domain: root
source: c64ref
---

## writing-rules
- Files MUST start with useful routing data, facts, or lookup tables, not narrative introductions.
- Files MUST NOT include generic `Introduction`, `Conclusion`, or `Summary` sections.
- Files SHOULD use tables for lookup facts and bullets for constraints or caveats.
- Files MUST use inline code for addresses, symbols, registers, filenames, routine names, opcodes, and bit names.
- Files SHOULD keep paragraphs rare and short; dense reference data is preferred.
- Files MUST preserve source uncertainty rather than flatten conflicting references.
- Files MUST use RFC-style terms only when they express a real constraint or recommendation.

## naming
| item | rule | examples |
|---|---|---|
| Directories | MUST use lowercase kebab-case unless an existing machine identifier is clearer as content only | `memory`, `cpu`, `charset` |
| Markdown files | MUST use lowercase kebab-case | `memory-banking.md`, `jump-table.md` |
| C64 symbols in content | MAY preserve source uppercase | `ACPTR`, `CHRIN`, `D6510`, `VIC-II` |
| Addresses | MUST use `$`-prefixed hexadecimal | `$0001`, `$D000-$DFFF` |
| Internal links | MUST use relative Markdown links | `../memory/map.md` |
| Source citations | MUST cite the specific upstream article for directly derived pages | the upstream URL in `## sources` |

## front-matter
| page type | required fields | notes |
|---|---|---|
| Root contract/style | `type`, `domain`, `source` | `domain` is `root`. |
| Directory index | `type: index`, `domain`, `source` | `domain` MUST match its directory (`cpu/6502` for that nested domain). Indexes MUST NOT declare `summary` or `keywords`. |
| Factual reference | `type: reference`, `domain`, `granularity`, `summary`, `keywords` | `granularity` SHOULD be `atomic`, `chip`, `device`, or `recipe`. |

- `verified: vice`, `verified: source`, `verified: pages` or `verified: links` MAY be added to a factual reference, and only under the rules in `## verification`. A page without it is unverified.
- `source` MAY be omitted from factual references when the `## sources` section is the more accurate mixed-source authority.
- When present, `source` MUST use the canonical identifier already used by the repository: `c64ref`, `codebase64.net`, `commodore-manual`, `hvsc`, `6502.org`, `assembler-docs`, `tool-docs`, `cross-domain`, or `mixed`.
- `summary` MUST state what the page **answers**, not what it contains: `Six-step sprite setup: data alignment, pointer, position, color, enable last.`, not `Covers sprite display.` A summary that restates the heading list is dead weight; a summary that states the answer shape lets an agent reject the page from its first few lines.
- `summary` MUST be one line, at most 100 characters, and MUST NOT contain a Markdown link.
- `keywords` MUST use YAML flow style (`[a, b, c]`). A block list parses as empty, because the front-matter reader in `scripts/lib/markdown.ps1` works line by line.
- `keywords` MUST hold 2-8 entries of at most 30 characters, and SHOULD declare only terms a regex cannot recover from the page: jargon, synonyms, and alternative names (`tech-tech`, `twister`, `screen split`, `hard restart`). Addresses and `## lookup` symbols are extracted automatically and MUST NOT be repeated here.

## index-template
```md
---
type: index
domain: memory
source: c64ref
---

## routes
| need | read | notes |
|---|---|---|
| Zero page symbols | ./zero-page.md | Fast variable/register lookup |

## pages
<!-- GENERATED:routes -->
Regenerate with scripts/generate-routes.ps1; edits here are overwritten.
<!-- /GENERATED:routes -->

## related
| domain | read | why |
|---|---|---|
| I/O | ../io/INDEX.md | `$D000-$DFFF` hardware registers |
```

## reference-template
```md
---
type: reference
domain: kernal
granularity: atomic
summary: "Call ACPTR to read one byte from a device already set to talk."
keywords: [serial input, byte read, IEC receive]
---

## facts
- `ACPTR` MUST be called at `$FFA5`.
- Callers SHOULD prepare the serial device with `TALK` and `TKSA` when applicable.

## lookup
| symbol | address | category | inputs | outputs | clobbers |
|---|---:|---|---|---|---|

## constraints
- Code MUST preserve registers unless the routine contract says they are affected.

## links
- serial bus calls: [serial-bus.md](serial-bus.md)

## sources
- supporting page: [jump-table.md](jump-table.md)
- c64ref: [KERNAL category](https://github.com/mist64/c64ref/tree/master/src/kernal)
```

## allowed-sections
| section | use |
|---|---|
| `routes` | Curated directory `INDEX.md` navigation, including cross-domain routes. |
| `pages` | Generated complement in a directory `INDEX.md`: the domain's pages that `## routes` does not already reach. Never hand-edited. |
| `facts` | Short cited truths. |
| `lookup` | Compact tables for addresses, symbols, calls, opcodes, codes, or bits. |
| `constraints` | `MUST`, `SHOULD`, `MUST NOT`, `MAY` rules. |
| `sequence` | Ordered operational steps for calls or tasks. |
| `examples` | Short tested programs, or the most important lines of an example file and a link to it. |
| `links` | Where to read next. Related pages that do **not** support any fact on this page. |
| `sources` | Where the facts came from: the upstream citation, plus the local pages this page's facts rest on. |

- `links` and `sources` answer different questions and MUST stay separate. A target cited in `sources` MUST NOT be repeated in `links`; `scripts/audit.ps1` rejects the overlap.
- A page declaring a `source` identifier other than `cross-domain` or `mixed` MUST cite at least one upstream URL in `sources`. Attribution has to be checkable, not merely present.
- `sources` MUST NOT carry a bare pointer to [sources/INDEX.md](sources/INDEX.md). When to consult it is a consumption rule in [AGENTS.md](AGENTS.md), not per-page boilerplate.
- `source-coverage` is retired; it restated the sibling `routes` and `related` rows, and is rejected by the audit.

## verification
A page is verified when a test reproduces its claims, not when someone has read it. `scripts/test-code.ps1`, `scripts/test-vice.ps1`, `scripts/test-basic.ps1` and `scripts/test-sources.ps1` are run locally; they are not part of CI.

| item | rule |
|---|---|
| Example file `examples/**/*.asm` | A complete program of more than 50 lines, tested like a block on a page. See `## example-files`. |
| Code fence `kickass excerpt` | Lines copied from the example file that the page links to. `// ...` stands for lines left out. `scripts/audit.ps1` rejects an excerpt that differs from the file. |
| Code fence tag `kickass` | A complete Kick Assembler source. It MAY import `measure.asm`, and nothing else. `scripts/test-code.ps1` assembles it exactly as written. |
| `//!` directive | A measured claim inside a `kickass` block or an example file. `scripts/test-vice.ps1` runs the program in x64sc and fails unless the measurement equals the claim. |
| Code fence tags `basic` and `screen` | A BASIC example and the text that stands on the screen after it. `scripts/test-basic.ps1` types it into x64sc and compares. A table with the columns `typed` and `shown` is tested row by row. How to write them stands at the top of the script. |
| `verified: vice` | Front matter. The page MUST hold a `kickass` block with `//!` directives, link to an example file that has them, or hold a tested BASIC example, and a `## verification` section that starts with what the test covers (`- Covers: ...`). |
| `verified: source` | Front matter. `scripts/test-sources.ps1` MUST compare the page's tables with a primary source at a pinned version, `## sources` MUST link that version, and the page MUST have a `## verification` section. The source MUST be rated `primary` in [sources/INDEX.md](sources/INDEX.md) `## source-trust`. |
| `verified: pages` | Front matter of a page that only collects facts from other pages. Every table row MUST link to a page with `verified: vice` or `verified: source`; the audit checks it. |
| `verified: links` | Front matter of a list of programs or sites. Everything said about each one MUST be read on its own page, and `## verification` MUST start with `- Checked:`, what, and the date. It says nothing about how good a program is. |
| `## verification` | What was measured or compared, how to read the directives, tool versions, and any result the test does not repeat. |

- Directive syntax: `//! pal: line=102 cycle=3 hits>=1000` or `//! ntsc: ...` after a label, on the label's line or on comment lines below it. `line=` and `cycle=` are decimal and MAY be ranges (`cycle=9-15`), meaning the lowest and highest value seen. `cycle=` MAY be left out when only the line matters. `//! run: cycles=N` sets the run length, and `//! run: cycles=N sid=6581,8580` runs the block with each SID model.
- What is connected: `//! cartridge: 8`, `16` or `ultimax` starts the block as a cartridge. `//! port1: mouse` and `//! port2: paddles` put a device in a port. `//! midi: passport` adds a MIDI cartridge. `//! disk: empty` gives a new disk.
- `//! image: pal=<hash>[,<hash>...]` locks the picture. It stands under a label that runs once per frame, after the picture is drawn, and lists one hash per frame the picture alternates between. The picture MUST first be compared with an independent model, and `## verification` MUST say so; a hash alone only proves that nothing changed.
- Timing and cycle numbers on a verified page MUST be measured. A number that was calculated MUST NOT be stated.
- Two runs of a program do not start at the same cycle. When a test passes once and fails the next time, the program depends on its start: fix the program, for example where it waits for a line in `$D012`.
- A new test MUST be shown to fail: run it once against a deliberately broken copy (`scripts/test-vice.ps1 -Path <copy>`) and say so in `## verification`.
- Pages with routines that calculate something SHOULD test all inputs, or many random ones, and MUST measure cycles with [scripts/lib/measure.asm](scripts/lib/measure.asm). The block imports it with `#import "measure.asm"`; the scripts know where it is. The program reaches the label `passed:` only when every result and every cycle number is right.
- Test programs for interrupt timing MUST use irregular main-program load. A main loop of fixed length can lock to the frame and hide jitter; see [irq/stable-timing.md](irq/stable-timing.md).
- When a source itself is shown to be wrong, add the claim and the evidence to `## known-source-errors` in [sources/INDEX.md](sources/INDEX.md) and rate the site `unreliable`.
- A verified page MUST NOT have a `## unverified` section. Every part is confirmed, corrected or deleted before the marker is set.
- A page MUST NOT be deleted before its subject has a new home: a tested page that covers it, or a row in [TOPICS.md](TOPICS.md). Links to it MUST then point to the page that covers it.
- The corpus MUST be self-contained: everything important stands here, in our own words and with our own tested code. An outside link is a source or further reading, never the answer, because outside pages disappear. Pages in `tools/` link to the programs, but MUST say themselves what each one does and how to use its result.
- Public pages that a page builds on MUST be credited in `## sources` with name, author when known, link and license. Text and code MUST NOT be copied unless the license allows it.
- A fact MUST NOT be corrected from memory. A correction needs a test or a primary source; otherwise the statement is deleted once the check is done. Questions, guesses and notes about earlier errors MUST NOT be kept.

## example-files
Long programs are files, so a page stays short and the program can be built as it is.

- Pages hold short code only. Kick Assembler code on a page MUST be 50 lines or less, both a complete program and an excerpt; `scripts/audit.ps1` rejects more. A longer program MUST be a file in `examples/`.
- The path follows the page: the program of `math/trig.md` is `examples/math/trig.asm`. A second program of the same page gets an ending, such as `cost-bad-line.asm`.
- The first line names the page. The routines stand first; everything after `// ---- test ----` is only the test.
- The page MUST link to the file, and SHOULD show the lines that a reader needs to understand it, as a `kickass excerpt`. There is no separate folder for excerpts: the lines stand on the page, and the whole program stands once, in `examples/`. Facts, tables and limits stand on the page, not only in the file.
- Data such as pictures, character sets, sprites, tunes and levels are files beside the program, read with `.import binary`, `LoadPicture` or `LoadSid`. Tables that a formula makes stay in the code. Data MUST be our own work, or have a license that allows it, with credit in `## sources`.

## pictures
A picture shows what a mode or effect looks like; tables beside it show why.

- A tested page about something visible MUST have pictures. When a page without them is worked on, they SHOULD be added. `scripts/audit.ps1` rejects tested pages without a picture in `effects`, `display-modes`, `graphics` and `sprites`.
- Pictures MUST come from the page's tested example, never from other people's work. `//! picture:`, `//! zoom:` and `//! blend:` name them, and `scripts/pictures.ps1 -Update -Path <page>` makes them. Without `-Update` the script checks them.
- A page about a display mode SHOULD show how the mode works: an enlarged part, and a table of the colors, registers or memory behind it. The color fields `images/color-0.png` to `images/color-f.png` can be used in tables.
- When the picture alternates between frames, show every frame side by side, and the mean of them.
- Pictures and RGB values MUST use the Colodore palette in [colors/palette.md](colors/palette.md). `scripts/pictures.ps1` and `scripts/test-vice.ps1` set VICE to it; VICE's own default colors are different.
- An RGB color code in a page MUST have its color field beside it: `` `#RRGGBB` ![color field](../images/rgb-rrggbb.png) ``, or the field first.
- Several colors in one table cell MUST be on separate lines (`<br>`), field first, so they can be compared: `` ![red](../images/rgb-813338.png) `#813338`<br>![blue](../images/rgb-2e2c9b.png) `#2E2C9B` ``. `scripts/pictures.ps1 -Update -Path <page>` makes the field from the code, and `scripts/audit.ps1` rejects a code without one.
- The text MUST be complete without the pictures, because not every reader can see them. Alt text MUST say what is seen.
- Pictures are kept in `images/`, in the original size of 384 × 272 or as an enlarged part.

## generated-artifacts
| artifact | contents |
|---|---|
| [ROUTE.md](ROUTE.md) | One row per reference page: path, `summary`, and terms. Grep target. |
| [SYMBOLS.md](SYMBOLS.md) | `$`-address and KERNAL/register symbol to its authoritative page. Grep target. |
| `*/INDEX.md` `## pages` | The domain's pages not already reached from its curated `## routes`, between `<!-- GENERATED:routes -->` markers. Guarantees every page is reachable without restating rows that already exist. |

- These are derived from leaf front matter by `scripts/generate-routes.ps1`. Editing them by hand MUST NOT happen; the change is overwritten on the next run and fails the audit's drift check in the meantime.
- Regenerate after adding, removing, or re-describing any page: `./scripts/generate-routes.ps1`.
- Neither grep target is meant to be read whole. `ROUTE.md` is larger than [INDEX.md](INDEX.md); the curated `## quick-route` table remains the whole-file entry point.

## section-naming
- The table above defines common base sections, not an exclusive vocabulary.
- A page MAY use a more specific domain heading such as `directives`, `flags`, `formulas`, or `registers` when it is clearer than a generic base name.
- Repeated sections SHOULD qualify a base with an em dash, for example `sequence — sprite repositioning` or `lookup — control codes`.
- Section names MUST remain compact, factual, and useful for retrieval.

## compactness
- Atomic files SHOULD fit one concept, address range, chip, API family, or table.
- Atomic files MUST omit empty sections.
- Atomic files SHOULD prefer source pointers over copied prose.
- A fact MUST stand in one place: on the page whose main subject it is. Other pages link to it. A page MAY repeat a number that its own example needs. Before a copy is removed, the main page MUST have the fact.
- Large source categories SHOULD be split by task, chip, address range, or API family.

## provenance
- Every non-index factual file MUST include `## sources`.
- A fact derived from multiple local pages SHOULD list all local pages that support or constrain it.
- When two source files disagree, the local page MUST include a compact conflict note and SHOULD not silently choose one source.
- Source sections MUST cite supporting local Markdown pages when the facts are already represented locally.
- Pages derived directly from an upstream article MAY also cite that specific upstream URL and MUST include [sources/INDEX.md](sources/INDEX.md) as the local provenance route.
