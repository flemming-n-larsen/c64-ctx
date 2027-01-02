---
type: reference
domain: tools
granularity: music-editors
verified: links
summary: "SID trackers and music tools, on PC and on the C64 itself."
keywords: [trackers, SID composer, GoatTracker, SID Factory II, SID-Wizard, defMON, JCH, DMC]
---

# Music editors
Programs for writing SID music, on a PC and on the C64 itself. There are also tools that show what a tune does, move it to another address or play it.

## facts
- Choose by the player, the code that plays the tune, as much as by the editor. The player's size, raster time and zero-page use end up in your demo. Measure them; this page does not state them.
- CheeseCutter is based on the JCH editor. SID Factory II was made with JCH and uses JCH's way of stacking sequences.

## lookup — PC
| tool | runs on | newest seen | notes |
|---|---|---|---|
| [SID Factory II](https://blog.chordian.net/sf2/) | Windows, macOS, Linux | build 20260314 | JCH, Laxity and others; open beta. Choice of players, and you can set the player's zero-page addresses. Converts NP20 and GoatTracker tunes. The page has downloads, [manual](https://chordian.net/files/sf2/SIDFactoryII_20260314_User_Manual.pdf) and a tutorial series; the song file is described in [sid-factory-2.md](../music/sid-factory-2.md); [source](https://github.com/Chordian/sidfactory2). CSDb [260181](https://csdb.dk/release/?id=260181). |
| [GoatTracker 2](https://sourceforge.net/projects/goattracker2/) | Windows, macOS, Linux | 2.77 | Cadaver. How to use its tunes: [../music/goattracker.md](../music/goattracker.md). Also on the [author's tools page](https://cadaver.github.io/tools.html). |
| [CheeseCutter](https://github.com/theyamo/CheeseCutter) | Cross-platform | SDL2 port, March 2026 | Abaddon. Includes the ACME assembler. |
| [Furnace](https://tildearrow.org/furnace/) | Windows, macOS, Linux | active | Tracker for many sound chips; [source](https://github.com/tildearrow/furnace). Check its SID export before use. |
| [Music Studio](https://martin-piper.itch.io/musicstudio) 2.2.0.9 | Windows | March 2024 | Martin Piper. Music and sound effects. The older 2.1.0.7 is CSDb [93693](https://csdb.dk/release/?id=93693). |

## lookup — on the C64
| tool | by | newest seen | CSDb |
|---|---|---|---|
| SID-Wizard 1.97 ([song file](../music/sid-wizard.md)) | Hermit | 2026-06-24 | [262561](https://csdb.dk/release/?id=262561) |
| [defMON](https://defmon.vandervecken.com/) V20201008 | Hack n' Trade | 2020-10-08 | [196474](https://csdb.dk/release/?id=196474) |
| [SDI (SID Duzz' It)](https://sourceforge.net/projects/sidduzzit/) V2.1.7 | SHAPE | 2014-10-12 | [133692](https://csdb.dk/release/?id=133692) |
| JCH Editor V3.04 | JCH / Vibrants | 1991 | [14037](https://csdb.dk/release/?id=14037) |
| DMC V4.0 | Graffity | — | [2596](https://csdb.dk/release/?id=2596) |
| DMC V5.0+ | Graffity, improved by CreaMD | — | [22938](https://csdb.dk/release/?id=22938) |
| Music-Assembler V1.0 | Dutch USA-Team | 1989 | [94388](https://csdb.dk/release/?id=94388) |
| Voicetracker V4.2 | Image | 1992 | [2665](https://csdb.dk/release/?id=2665) |
| Future Composer V4.0 | — | 1990 | [257511](https://csdb.dk/release/?id=257511) |
| Soundmonitor V1.0 | Chris Huelsbeck | 1986 | [59929](https://csdb.dk/release/?id=59929) |
| Rockmonitor 3 | Dutch USA-Team | 1987 | [33038](https://csdb.dk/release/?id=33038) |
| Hardtrack Composer V1.0 | Elysium | 1992 | [74928](https://csdb.dk/release/?id=74928) |
| ATMDS V3.2 | St0fF / Neoplasia | — | [7159](https://csdb.dk/release/?id=7159) |
| Polly Tracker V1.2 | Aleksi Eeben | 2005 | [18605](https://csdb.dk/release/?id=18605) |
| [NinjaTracker](https://cadaver.github.io/tools.html) | Cadaver | — | — |

## lookup — analysis and helpers
| tool | use |
|---|---|
| [siddump](https://github.com/cadaver/siddump) | Prints what a tune writes to the SID, frame by frame. |
| [Sidreloc](https://www.linusakesson.net/software/sidreloc/index.php) | Moves a tune to another address. |
| [DeepSID](https://deepsid.chordian.net/) | Plays the High Voltage SID Collection in a browser. |
| [HVSC](https://www.hvsc.c64.org/) | The High Voltage SID Collection itself. |

## constraints
- You MUST call the player at the rate the tune was written for. PAL and NTSC differ.
- You MUST check a tune's load address and zero-page use against your memory map.

## verification
- Checked: names, versions, dates, licenses and links, on the projects' own pages on 2027-01-01; CSDb numbers on 2026-12-30. Of the programs, only the packer of GoatTracker 2.77 has been run.

## links

- music integration: [../music/README.md](../music/README.md)
- SID registers and waveforms: [../sid/README.md](../sid/README.md)
- IRQ players: [../irq/README.md](../irq/README.md)

## sources

- project page: https://blog.chordian.net/sf2/
- project page: https://github.com/Chordian/sidfactory2
- project page: https://sourceforge.net/projects/goattracker2/
- project page: https://sourceforge.net/projects/sidduzzit/
- project page: https://martin-piper.itch.io/musicstudio
- project page: https://github.com/theyamo/CheeseCutter
- project page: https://github.com/tildearrow/furnace
- project page: https://github.com/cadaver/siddump
- project page: https://cadaver.github.io/tools.html
- project page: https://defmon.vandervecken.com/
- project page: https://www.linusakesson.net/software/sidreloc/index.php
- project page: https://deepsid.chordian.net/
- project page: https://www.hvsc.c64.org/
- release data: https://csdb.dk/
- codebase64.net tools page: https://codebase64.net/doku.php?id=tools:start (CC BY-NC-SA 4.0)
