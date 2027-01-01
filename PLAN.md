# PLAN — what we do next

Not corpus content. Work is on branch `verified-code`. Topics nobody has started are in [TOPICS.md](TOPICS.md).

Goal: a reference for the original C64 where every fact is tested by a program that runs in VICE, or taken from a primary source. VICE is not a C64: until a program has run on a real one, we say "tested in VICE", never "proven".

## 1. Content

**Self-contained:** everything important stands in the repository, with credit to the public pages behind it. Known gaps: how fast loaders work (now only links in `tools/irq-loaders.md`; the `drive` domain fills it), crunchers and their unpackers, and the subjects in [TOPICS.md](TOPICS.md).
| step | status |
|---|---|
| Effects, interrupts, colors, VIC-II, sprites, optimization, display modes, math, tasks, game, algorithms, SID, music | done |
| Lookup domains: I/O, KERNAL, memory, CPU, assemblers, VICE, concepts | done |
| Compare every deleted or rewritten page with its old version on `main`; lost subjects are rows in [TOPICS.md](TOPICS.md) | done |
| Tested pages for those lost subjects: screen tricks, games and programs | done |
| BASIC | done |
| Tools, unofficial modes, scene sites | done: every content page is verified |
| Merge to `main`, see below | next |
| Large examples as files: move long programs from the pages to `.asm` files in `examples/`, with a link and the few important lines left on the page. Small routines stay. The test scripts must read the files too | right after the merge, before the subjects in [TOPICS.md](TOPICS.md) |
| Data files: pictures, character sets, sprites, tunes and levels as files beside the example, read with `.import binary`, `LoadPicture` or `LoadSid`. Only our own work, or work with a license that allows it. Tables that a formula makes stay in the code | together with the examples |
| Disk drive: own code in the drive, loaders; packers compared; parallax | after the merge |

## 2. Make it easy to find
Do this when every page is verified.

| step | why |
|---|---|
| Merge `verified-code` into `main` | Visitors see `main`, which lacks all the tested work. |
| Enable the workflow `Documentation audit` again, and run the link check once | GitHub disabled it because the repository was inactive. It is off for pushes too, and does not start again by itself. |
| New README: one picture, what is special here, three example pages | It is the first thing people read. |
| GitHub topics: `c64`, `commodore-64`, `demoscene`, `6502`, `vic-ii`, `kick-assembler` | The repository has none, so it does not show up in topic lists. |
| Web site with GitHub Pages, built from the same Markdown files | People can browse and search engines can find it. No second copy of the text. |
| Say on every page if it is tested | The front matter has it, but people do not see it. |
| Tell the scene: CSDb, Lemon64 | Last, when the site is up. |

## 3. Test on a real C64
| step | why |
|---|---|
| Add `verified: hardware`, with machine, chip versions and date | Shows what has run on a real machine and what has only run in VICE. |
| One disk with all tested programs and a menu | One evening at a real C64 checks many pages. |
| Ask the scene to run it | They have the machines, also NTSC and different VIC-II versions. |

A Commodore 64 Ultimate is a second opinion, not an original: it rebuilds the chips in an FPGA.

## 4. Decisions for the owner
| question | suggestion |
|---|---|
| New name? `c64-ctx` says little to people. | **Decided: C64 Atlas**, repository name `c64-atlas`. Not renamed yet. |
| Move it out of the personal account? | Yes, to a free GitHub organization with the same name. It looks like a project, and others can become maintainers. GitHub sends old links on to the new address. |
| When? | In one go, just before the web site, so its address never changes. |
