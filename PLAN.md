# PLAN — what we do next

Not corpus content. Work is on branch `verified-code`. Topics nobody has started are in [TOPICS.md](TOPICS.md).

Goal: a reference for the original C64 where every fact is tested by a program that runs in VICE, or taken from a primary source. VICE is not a C64: until a program has run on a real one, we say "tested in VICE", never "proven".

## 1. Content
| step | status |
|---|---|
| Effects, interrupts, colors, VIC-II, sprites, optimization | done |
| Display modes: FLI, AFLI, IFLI, ECI, HCB, interlace, ECM, hires mixing, RGBX | done |
| Display modes with sprites: SH, SHFLI, UFLI, NUFLI, MUFLI, XFLI | now |
| The remaining display modes, and a table of picture file formats | next |
| Disk drive: own code in the drive, loaders | after that |
| Math, tasks, SID, music | later |
| Lookup domains, then game and BASIC | later |
| Pages with code that does not assemble | later |

## 2. Make it easy to find
Do this when the display modes are done, so visitors do not meet untested pages about them.

| step | why |
|---|---|
| Merge `verified-code` into `main` | Visitors see `main`, which lacks all the tested work. |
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
