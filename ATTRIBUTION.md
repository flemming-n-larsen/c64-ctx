# Attribution

This repository is licensed under **CC BY-NC-SA 4.0**
(Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International).
Full license text: https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode

Parts by others keep their own license. They are listed below.

C64 Atlas collects knowledge that other people found out and shared, checks it, and adds what is missing. This page credits them. Names are written as the people write them on their own pages.

How the work of others is used:

- **Facts and methods** are explained in our own words. The page names the source in `## sources`.
- **Programs and pictures** were made for this repository, except for the parts under [Code and drawings by others](#code-and-drawings-by-others).
- **Tables** of registers, addresses, opcodes and characters come mostly from mist64/c64ref, which allows it.
- **Tools** are described and linked. They are not included here.

Is a name missing or wrong, or do you not want your work used here? Open an issue in the repository, and it will be corrected or removed.

## Code and drawings by others

| what | by | license | used in |
|---|---|---|---|
| CPU detection | Ullrich von Bassewitz | CC BY-NC-SA 4.0, from codebase64.net | `cpu/detect-cpu.md` |
| The inner loop of the DYSP | Compyx | CC BY-NC-SA 4.0, from codebase64.net | `effects/dysp.md` |
| Random numbers, `rand8` | Wil, after an algorithm by EternityForest | CC BY-NC-SA 4.0, from codebase64.net | `effects/rng.md` |
| Random numbers, `xorshift` | Veikko Sariola, after George Marsaglia and John Metcalf | CC BY-NC-SA 4.0, from codebase64.net | `algorithms/rng.md` |
| SID model detection | SounDemon, after a tip from Dag Lem; put together by FTC | CC BY-NC-SA 4.0, from codebase64.net | `sid/model-detect.md` |
| The NMI for samples with 8 bits: method and order of the writes | SounDemon, in Vandalism News 50; the timer of 126 cycles and the jitter correction after Linus Åkesson | no license known; written again | `sid/samples-8bit.md` |
| The loop that decodes GCR: method, tables and order of the steps | Linus Åkesson (lft) | no license given; written again after his article | `drive/gcr.md` |
| The player in `goattracker-tune.bin` and `goattracker-tune-small.bin` | Cadaver (Lasse Öörni), from GoatTracker 2.77 | free for any purpose, says its source code | `music/goattracker.md` |
| The shape of the C= sign | Alien426, [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Commodore_C%3D_logo.svg) | CC BY-SA 4.0 | the balloon programs in `sprites/`, `display-modes/file-formats.md` |
| The small balloon sprite, 63 bytes | Commodore Business Machines, [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!" | Commodore's copyright; no free license known | `examples/kickassembler-sprite.md`, `effects/text-without-bad-lines.md`, and `collisions`, `cost`, `display`, `layers` and `masking` in `sprites/` |

The routines were written again for Kick Assembler, and some were changed to fit the example. The C= sign itself is a trademark of its owner.

## mist64/c64ref

- Repository: https://github.com/mist64/c64ref
- Author: Michael Steil
- License: BSD 2-Clause

The CPU reference, memory map, I/O register data, KERNAL API, BASIC/KERNAL ROM
disassembly routes, character set data, and color palette in this repository are
extracted or derived from mist64/c64ref.

CPU instruction timing (cycle counts), opcode bytes, and addressing-mode data in
`cpu/6502/instruction-set.md` and `cpu/6502/addressing-modes.md` are derived from
`src/6502` in this repository.

I/O register data for VIC-II (`io/vic-ii.md`), SID (`sid/registers.md`), CIA1 (`io/cia1.md`),
and CIA2 (`io/cia2.md`), including register addresses, bit fields, and timing notes,
is derived from `src/c64io` in this repository. The curated `vic/` and
`sprites/` pages use the same register names.

BASIC token byte values in `basic/tokens.md`, error messages in `basic/errors.md`, vectors in
`basic/vectors.md` and BASIC ROM addresses in `basic/routines.md`
are derived from `src/c64disasm` in this repository.

Charset facts in `charset/petscii.md`, `charset/screen-codes.md`,
`charset/control-codes.md`, and `charset/keyboard-matrix.md`, including PETSCII
byte ranges, control-code names, screen-code conversion rules, and 8×8 keyboard
matrix positions, are derived from `src/charset` in this repository.

Memory facts in `memory/map.md`, `memory/symbols.md`, and `memory/zero-page.md`,
including sub-region ranges, KERNAL/BASIC workspace symbols, page-3 indirect
vectors, and CPU hardware vectors at `$FFFA-$FFFF`, are derived from `src/c64mem`
in this repository.

Full license text (reproduced as required by BSD 2-Clause):

```
BSD 2-Clause License

Copyright (c) 2022, Michael Steil
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this
   list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
```

## Rebecca Bettencourt: charset interchange maps

- Files: `src/charset/C64IPRI.TXT`, `src/charset/C64IALT.TXT` (in mist64/c64ref)
- Author: Rebecca Bettencourt <support@kreativekorp.com>
- Dates: 2018-04-20 (primary), 2018-10-11 (alternate)

The Unicode name mappings used in `charset/chargen-primary.md` and
`charset/chargen-alternate.md` are derived from these files, distributed as
part of mist64/c64ref under the BSD 2-Clause license above.

## Illegal / undocumented opcode behavior

Opcode bytes and mnemonic assignments in `cpu/6502/illegal-opcodes.md` are
sourced from mist64/c64ref (see above). Stability classifications, behavioral
notes, and quirks are derived from the following community reference documents:

- **"NMOS 6510 Unintended Opcodes"**: No More Secrets (2010).
  The definitive community reference for undocumented 6510 opcode behavior,
  stability, and flag effects.
- **"64doc"**: John West and Marko Makela.
  Early community documentation of undocumented 6502/6510 opcodes; basis for
  the VICE mnemonic convention used by mist64/c64ref.

These documents are widely redistributed in the C64 community and carry no
formal license; they are referenced as established factual sources.

## Commodore 64 Programmer's Reference Guide

- Publisher: Commodore Business Machines, Inc.
- Year: 1982
- Copyright: Commodore Business Machines, Inc.

The `basic/` domain pages (`keywords.md`, `functions.md`, `errors.md`,
`program-structure.md`, `variables.md`, `io.md`, `graphics-sound.md`,
`machine-code-bridge.md`, `examples.md`) contain summaries in our own words,
derived from this manual, covering BASIC V2 language semantics, syntax, error
conditions, variable rules, file I/O concepts, and runnable program shapes.
No verbatim text is reproduced. The manual is out of print and widely
available as a public reference document in the C64 community.

## Commodore 64 User's Guide

- Publisher and copyright: Commodore Business Machines, Inc.
- Scan: [chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf)

The balloon of "Up, up, and away!" is used as the sprite in several examples,
see [Code and drawings by others](#code-and-drawings-by-others).

## Original hardware and format manuals

The following pages summarize factual interface contracts from original
manuals or maintained format specifications. No manual text or listings are
reproduced:

- **Commodore 1351 Mouse User's Manual**: Commodore Business Machines, Inc.,
  1986; used by `io/mouse-1351.md`.
- **Passport MIDI Interface User's Manual**: Passport Designs, Inc.; used by
  `io/midi.md` for the Passport/Syntech hardware map.
- **SID File Format Description**: HVSC format documentation by Michael
  Schwendt, Simon White, Dag Lem, Wilfred Bos, and LaLa; used by
  `music/sid-file-format.md`.

Exact archive locations and local consumers are listed in
`sources/README.md` under `primary-manuals`.

## Assembler documentation

The `asm/` domain pages cite each assembler's own documentation as their
upstream source. No code or text is copied from these projects; pages contain
syntax summaries in our own words. Respective upstream sources:

- **ACME**: Marco Baye; https://sourceforge.net/projects/acme-crossass/
- **KickAssembler**: Mads Nielsen; http://theweb.dk/KickAssembler/
- **CA65 / cc65**: cc65 contributors; https://cc65.github.io/ (zlib license)
- **64tass**: Soci/Singular; https://sourceforge.net/projects/tass64/

## Articles and sites

| who | what | where |
|---|---|---|
| Christian Bauer | "The MOS 6567/6569 video controller (VIC-II) and its application in the Commodore 64": bad lines, borders, sprites and the timing of the VIC-II | [pc.sux.org](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf) |
| Pasi Ojala | C= Hacking 4 to 7: FLI, sprite stretching, open borders, DYCP, tech-tech; the packer Pucrunch | [www.ffd2.com](http://www.ffd2.com/fridge/chacking/), [a1bert.kapsi.fi](https://a1bert.kapsi.fi/Dev/pucrunch/) |
| Marek Klampar | C= Hacking 7: FLD | [www.ffd2.com](http://www.ffd2.com/fridge/chacking/c=hacking7.txt) |
| Bruce Vrieling | C= Hacking 3: rasters | [www.ffd2.com](http://www.ffd2.com/fridge/chacking/c=hacking3.txt) |
| Philip Timmermann | The colors of the VIC-II: the pepto palette and Colodore | [www.pepto.de](https://www.pepto.de/projects/colorvic/), [www.colodore.com](https://www.colodore.com/) |
| Andrea Mazzoleni | Scale2x: larger pictures with round corners | [www.scale2x.it](https://www.scale2x.it/) |
| Ilkka Sjöstedt | Old VIC-II colors and color blending | [ilesj.wordpress.com](https://ilesj.wordpress.com/2016/03/30/old-vic-ii-colors-and-color-blending/) |
| Cadaver (Lasse Öörni) | The "Rants" about scrolling, game loops, IRQ loaders and music players; tools for music and disk | [cadaver.github.io](https://cadaver.github.io/) |
| Thomas Giesel (skoe) | The guide to EasyFlash | [skoe.de](https://skoe.de/easyflash/files/devdocs/EasyFlash-ProgRef.pdf) |
| The maker of sta.c64.org | Memory map of the 1541 | [sta.c64.org](https://sta.c64.org/cbm1541mem.html) |
| Tebe / Madteam | Manual of the assembler MADS, in English by Phaeron | [mads.atari8.info](https://mads.atari8.info/mads_eng.html) |
| Jeff Glatt | MIDI specification explained: running status | [midi.teragonaudio.com](http://midi.teragonaudio.com/tech/midispec/run.htm) |
| Peter Schepers | Collection of texts: the manual of the assembler PAL 64, drives and file formats, among them a map of the 1541 after Lothar Englisch and Norbert Szczepanowski | [ist.uwaterloo.ca](https://ist.uwaterloo.ca/~schepers/MJK/ascii/1541map.txt) |
| Richard Hable | How to program the REU | [www.zimmers.net](https://www.zimmers.net/anonftp/pub/cbm/documents/chipdata/programming.reu) |
| Linus Åkesson (lft) | Bit streams; the cause of the VSP crash, and how a program avoids it; the loader Spindle; Sidreloc; samples with 8 bits in *Platform Hopping*; a player of one raster line in *Air on a Rasterline* | [www.linusakesson.net](https://www.linusakesson.net/) |
| Pex "Mahoney" Tufvesson | Samples through all bits of `$D418`, from *Musik Run/Stop* | [livet.se/mahoney](https://livet.se/mahoney/c64-files/Musik_RunStop_Technical_Details_by_Pex_Mahoney_Tufvesson_v2.pdf) |
| SounDemon | Samples with 8 bits on one SID voice, from Vandalism News 50 | [forum.midibox.org](https://forum.midibox.org/t/combined-waveforms-with-noise-uses-for-waveform-fragments/13019) |
| Jon Woods (Kodiak) | Graphics that use luma; games in ECM | [kodiak64.co.uk](https://kodiak64.co.uk/) |
| Piotr Fusik | RECOIL: how more than 100 picture formats are stored (MIT) | [recoil.sourceforge.net](https://recoil.sourceforge.net/), [sourceforge.net](https://sourceforge.net/p/recoil/code/) |
| The writers of C64-Wiki | Graphics modes, PAL and NTSC, NUFLI, comparison of IRQ loaders (GFDL) | [www.c64-wiki.com](https://www.c64-wiki.com/) |
| The writers of the NESdev Wiki | Unofficial opcodes, and how to save cycles on a 6502 | [www.nesdev.org](https://www.nesdev.org/wiki/) |
| The VICE team | Test programs and notes from real machines; the source, for MIDI cartridges and the KoalaPad | [svn.code.sf.net](https://svn.code.sf.net/p/vice-emu/code/testprogs/), [VICE-Team/svn-mirror](https://github.com/VICE-Team/svn-mirror) |
| The High Voltage SID Collection | The tunes' home, and the description of the SID file | [www.hvsc.c64.org](https://www.hvsc.c64.org/) |
| CSDb and its users | Who made which release, and when | [csdb.dk](https://csdb.dk/) |
| Pouët and scene.org | Names, dates and the released programs | [www.pouet.net](https://www.pouet.net/), [files.scene.org](https://files.scene.org/) |
| DaCapo | The demo *RGBA*, run and measured for `display-modes/hires-color-mixing.md` | [www.pouet.net](https://www.pouet.net/prod.php?which=57524) |
| Lethargy | The demo *Colors*, studied for `display-modes/rgbx.md` | [csdb.dk](https://csdb.dk/release/?id=262141) |
| Michiel Boland | A capture of *Colors* from a real C64 | [www.youtube.com](https://www.youtube.com/watch?v=EDLYyN89HOo) |
| commodore.ca, vincenzoscarpa.it and the Asimov archive | Scans of the original manuals | [www.commodore.ca](https://www.commodore.ca/), [www.vincenzoscarpa.it](https://www.vincenzoscarpa.it/), [mirrors.apple2.org.za](https://mirrors.apple2.org.za/) |

## Tools

The pages in `tools/`, `toolchains/` and `algorithms/packers.md` describe these programs, from their makers' own pages.

| kind | programs and makers |
|---|---|
| Assemblers and compilers | [64tass copy](https://github.com/andrzejsliwa/64tass) kept by Andrzej Śliwa, with its [manual](https://tass64.sourceforge.net/); [ACME copy](https://github.com/meonwax/acme) kept by meonwax; [cc65](https://github.com/cc65/cc65); [oscar64](https://github.com/drmortalwombat/oscar64) by drmortalwombat; [llvm-mos](https://github.com/llvm-mos/llvm-mos-sdk); [Prog8](https://github.com/irmen/prog8) by Irmen de Jong, with its [manual](https://prog8.readthedocs.io/); [Millfork](https://github.com/KarolS/millfork) by Karol Stasiak |
| Work on the C64 itself | [Turbo Macro Pro, TMPx and TMPview](https://turbo.style64.org/) and [DirMaster](https://style64.org/dirmaster) from Style |
| Emulators | [Hoxs64](https://www.hoxs64.net/) by David Horrocks; [CCS64](http://www.ccs64.com/) by Per Håkan Sundell |
| Debuggers and disassemblers | [Retro Debugger](https://github.com/slajerek/RetroDebugger) by slajerek; [IceBro Lite](https://github.com/Sakrac/IceBroLite) by Carl-Henrik Skårstedt; [C64 Studio](https://github.com/GeorgRottensteiner/C64Studio) by Georg Rottensteiner ([site](https://www.georg-rottensteiner.de/en/index.html), [downloads](https://endurion.itch.io/c64studio)); [Regenerator 2000](https://github.com/ricardoquesada/regenerator2000) by Ricardo Quesada; [JC64dis](https://github.com/ice00/jc64) by ice00; [IDA](https://hex-rays.com/ida-pro) by Hex-Rays ([manual](https://docs.hex-rays.com/)) |
| Packers | [ZX0](https://github.com/einar-saukas/ZX0) by Einar Saukas; [LZSA](https://github.com/emmanuel-marty/lzsa) by Emmanuel Marty; [TSCrunch](https://github.com/tonysavon/TSCrunch) by Antonio Savona; [ByteBoozer 2](https://github.com/luigidifraia/ByteBoozer2) by David Malmborg (HCL), this version by Luigi Di Fraia; [Exomizer](https://bitbucket.org/magli143/exomizer) by Zagon |
| Loaders and disk images | [Bitfire and Dali](https://github.com/bboxy/bitfire) by Tobias Bindhammer (Bitbreaker) and others; [Sparkle](https://github.com/spartaomg/Sparkle2) by Sparta; Krill's Loader by Krill; [mkd64](https://github.com/Zirias/c64_tool_mkd64) by Felix Palmen; [cc1541](https://manpages.debian.org/unstable/cc1541/cc1541.1) by JackAsser, Krill, Claus and Björn Esser; [DART](https://commodore-news.com/news/item/13084/en) by Sparta |
| Graphics | [Pixcen](https://github.com/Hammarberg/pixcen) by Hammarberg; [Multipaint](https://multipaint.kameli.net/); [CharPad and SpritePad](https://subchristsoftware.itch.io/) by Subchrist Software; [Spritemate](https://github.com/Esshahn/spritemate) by Ingo Hinterding ([site](https://www.spritemate.com/)); [VChar64](https://github.com/ricardoquesada/vchar64) by Ricardo Quesada; [Petmate](https://github.com/nurpax/petmate) ([site](https://nurpax.github.io/petmate)) by Janne Hellsten; [Petmate 9](https://github.com/wbochar/petmate9) by wbochar; [NUFLIX Studio](https://github.com/cobbpg/nuflix-studio) by Patai Gergely; [png2prg](https://github.com/staD020/png2prg) by staD020; [Convertron3000](https://github.com/fieserWolF/convertron3000) by fieserWolF; [SPOT](https://github.com/spartaomg/SPOT) by Sparta; [retropixels](https://github.com/micheldebree/retropixels) by Michel de Bree |
| Music | [SID Factory II](https://github.com/Chordian/sidfactory2) by JCH (Jens-Christian Huus), Laxity and others ([site](https://blog.chordian.net/sf2/)); [DeepSID](https://deepsid.chordian.net/); [siddump](https://github.com/cadaver/siddump) and GoatTracker by Cadaver; [CheeseCutter](https://github.com/theyamo/CheeseCutter) by Abaddon; [Furnace](https://github.com/tildearrow/furnace) by tildearrow; [defMON](https://defmon.vandervecken.com/) by Hack n' Trade; [Music Studio](https://martin-piper.itch.io/musicstudio) by Martin Piper; [SID-Wizard](https://github.com/anarkiwi/sid-wizard/tree/60b50d9f31bd77de24402a89855b93c55901dc16/native) by Hermit, and [pysidwizard](https://github.com/anarkiwi/pysidwizard) by anarkiwi; SDI by SHAPE |
| The C64 Ultimate and other hardware | [Ultimate firmware](https://github.com/GideonZ/1541ultimate) and its [documentation](https://1541u-documentation.readthedocs.io/) by Gideon Zweijtzer; [SD2IEC copy](https://github.com/rkrajnc/sd2iec) kept by Rok Krajnc; [The Final Replay](https://www.oxyron.de/html/freplay.html) by Graham |

The makers of the older programs for the C64 are named in the tables in `tools/`.

## Codebase64 Wiki

- Site: https://codebase64.net/
- License: CC Attribution-NonCommercial-Share Alike 4.0 International
  (https://creativecommons.org/licenses/by-nc-sa/4.0/)
- Contributors: many. The authors named on the articles used here are Achim, Asger Alstrup,
  Bitbreaker, Cadaver, Compyx, Conrad, Cruzer, Decomp, EternityForest, FTC,
  Gordian, JackAsser, Johan Forslöf (doynax), Krill, lft, MagerValp, mixer,
  Monte Carlos, Ninja, Oswald, Richard Bayliss, Sokrates, SounDemon,
  Sven Goldt and Marko Mäkelä, Ullrich von Bassewitz, Veikko Sariola, Verz,
  White Flame and Wil.

Pages in this repository that extract or summarize content from Codebase64
carry the same CC BY-NC-SA 4.0 license as the source. Each such page notes
the origin in its `## sources` section. No verbatim text is reproduced, and
code only where it is listed under "Code and drawings by others";
content is distilled into compact tables and bullets per AGENTS.md rules.

## Toolchain documentation

The `toolchains/` domain pages cite each tool's own documentation as their
upstream source. No code or text is copied from these projects; pages contain
workflow summaries in our own words. Respective upstream sources:

- **VICE**: VICE team; https://vice-emu.sourceforge.io/ (GPL-2.0).
  Workflow and CLI conventions in `toolchains/vice.md` are derived from the
  VICE manual (`vice.pdf`) distributed with each release.
