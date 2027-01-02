# PLAN: what we do next

Not corpus content. Topics nobody has started are in [TOPICS.md](TOPICS.md).

Goal: one place for what is known about programming the original C64, for people and for AI agents. It uses what others have found out and credits them, avoids the errors in existing articles, and adds what is missing; see [README.md](README.md) `## What this is for`. Every fact is tested by a program that runs in VICE, or compared with a primary source. VICE is not a C64: until a program has run on a real one, we say "tested in VICE", never "proven".

Order: first the pages (section 1), then the move (section 4), then the web site (section 2), and last the test on a real C64 (section 3) and telling the scene.

Topics before the move: games, sound and graphics (GoatTracker, 3D, gray dots), and disk and hardware (known loaders, drive as a second CPU, file formats, REU, large cartridges). They are done, except for the row in [TOPICS.md](TOPICS.md).

## 1. Content

**Self-contained:** everything important stands in the repository, with credit to the public pages behind it. Known gaps: the subjects in [TOPICS.md](TOPICS.md).
| step | status |
|---|---|
| Effects, interrupts, colors, VIC-II, sprites, optimization, display modes, math, tasks, game, algorithms, SID, music | done |
| Lookup domains: I/O, KERNAL, memory, CPU, assemblers, VICE, concepts | done |
| Compare every deleted or rewritten page with its old version on `main`; lost subjects are rows in [TOPICS.md](TOPICS.md) | done |
| Tested pages for those lost subjects: screen tricks, games and programs | done |
| BASIC | done |
| Tools, unofficial modes, scene sites | done: every content page is verified |
| Merge to `main`, tag `v2.0`, workflow `Documentation audit` on again | done |
| Large examples as files: 170 programs of more than 50 lines, see [STYLE.md](STYLE.md) `## example-files` | done |
| Every folder has a `README.md` with an introduction | done |
| Every page written for people too, with the `humanizer` skill, see [STYLE.md](STYLE.md) `## plain-text` | done |
| Front page with pictures, for people who see the repository for the first time | done |
| Disk drive: own code in the drive, fast transfer, own loader, fast `LOAD` | done |
| Packers compared on the same files | done |
| Parallax: in bands, inside characters, and with sprites | done |
| Line crunch, VSP and AGSP | done |
| Sound effects over music | done |
| Loading a picture while another part runs | done |
| A demo in several parts from one disk | done |
| Purpose on the front page, and everybody credited in [ATTRIBUTION.md](ATTRIBUTION.md); the audit checks it | done |
| The other subjects in [TOPICS.md](TOPICS.md), each with a tested page or section, written with the `humanizer` skill | done, except for three loaders |

## 2. Make it easy to find
Done: [CONTRIBUTING.md](CONTRIBUTING.md), three forms for issues, a checklist for pull requests, and topics on GitHub.

| step | why |
|---|---|
| Web site with GitHub Pages, built from the same Markdown files | People can browse and search engines can find it. No second copy of the text. |
| Links on the front page and on every page of the web site: "report an error", "suggest a change" | The way from finding an error to reporting it is short. |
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
| When? | When the pages are done, in one go, just before the web site, so its address never changes. |
