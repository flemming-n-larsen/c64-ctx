---
type: index
domain: root
source: c64ref
---

# Quick route
One table that leads from a question to the page that answers it. It is made for agents that cannot search text, and works for people too. The [front page](README.md) has a shorter list to start from.

## entry-points
- Agents with text search SHOULD search [ROUTE.md](ROUTE.md) for a topic or term, or [SYMBOLS.md](SYMBOLS.md) for a `$`-address or KERNAL symbol, then read the matched page. Both are grep targets and MUST NOT be read whole.
- Without text search, use `## quick-route` below, then read the matched page.

## quick-route
| need | read first | then read | notes |
|---|---|---|---|
| C64 address map, ROM/RAM areas | [memory/map.md](memory/map.md) | [tasks/bank-switch-rom-ram.md](tasks/bank-switch-rom-ram.md) | Mirrors, free places and start values too. |
| Zero page usage and free bytes | [memory/zero-page.md](memory/zero-page.md) | [memory/map.md](memory/map.md) | KERNAL/BASIC ownership decides what is safe to use. |
| Hidden RAM beneath `$00`/`$01` | [memory/hidden-ram.md](memory/hidden-ram.md) | [io/processor-port.md](io/processor-port.md) | A sprite reads it; the byte the VIC reads is written. |
| KERNAL calls: inputs, outputs, changed registers | [kernal/registers.md](kernal/registers.md) | [kernal/jump-table.md](kernal/jump-table.md) | Measured for all 39 calls. |
| Load or save a file from machine code | [tasks/load-save-file.md](tasks/load-save-file.md) | [kernal/file-io.md](kernal/file-io.md) | `SETLFS`/`SETNAM`/`LOAD`/`SAVE` sequence. |
| CPU registers, flags, opcodes | [cpu/6502/instruction-set.md](cpu/6502/instruction-set.md) | [cpu/6502/registers-flags.md](cpu/6502/registers-flags.md) | `6502` data is CPU-family scoped, not C64-only. |
| Undocumented / illegal opcodes | [cpu/6502/illegal-opcodes.md](cpu/6502/illegal-opcodes.md) | [optimization/secret-opcodes.md](optimization/secret-opcodes.md) | NMOS-only; unstable on 65C02/65816. |
| Common 6502 coding pitfalls | [cpu/pitfalls.md](cpu/pitfalls.md) | — | Missing `#`, carry, loops, signed numbers: wrong and right code. |
| VIC-II registers and bit fields | [io/vic-ii.md](io/vic-ii.md) | [vic/README.md](vic/README.md) | Account for banking at `$D000-$DFFF`. |
| VIC-II bank select, screen/charset placement | [vic/memory-and-banking.md](vic/memory-and-banking.md) | [io/cia2.md](io/cia2.md) | Bank via `$DD00`; layout via `$D018`. |
| Raster timing, cycles per line, bad lines | [vic/timing.md](vic/timing.md) | [concepts/vic-bad-lines.md](concepts/vic-bad-lines.md) | VIC takes the bus for 40 cycles; CPU delay can be 40–43 cycles. |
| VIC-II chip variant (NTSC vs PAL, 6567/6569/8562/8565) | [vic/variants.md](vic/variants.md) | [vic/timing.md](vic/timing.md) | Raster counts, cycles/line, fps, brightness of the first PAL chip. |
| Interrupts, IRQ/NMI vectors | [irq/overview.md](irq/overview.md) | [irq/raster-interrupt.md](irq/raster-interrupt.md) | Canonical route for interrupt-generic guidance. |
| Install a raster interrupt | [irq/raster-interrupt.md](irq/raster-interrupt.md) | [irq/stable-timing.md](irq/stable-timing.md) | Setup, acknowledge rules, KERNAL coexistence. |
| Stable raster / remove jitter | [irq/stable-timing.md](irq/stable-timing.md) | [irq/raster-interrupt.md](irq/raster-interrupt.md) | Double-IRQ sync and cycle-budget constraints. |
| Sprite setup, positioning, color | [sprites/display.md](sprites/display.md) | [io/vic-ii.md](io/vic-ii.md) | 9-bit X; data MUST be 64-byte aligned. |
| No bad lines, sprites still seen | [effects/no-bad-lines.md](effects/no-bad-lines.md) | [concepts/vic-bad-lines.md](concepts/vic-bad-lines.md) | Display off only in line 48. |
| Short facts that save cycles | [concepts/good-to-know.md](concepts/good-to-know.md) | [vic/timing.md](vic/timing.md) | Demo and game pitfalls. |
| More than 8 sprites (multiplexer) | [effects/sprite-multiplexer.md](effects/sprite-multiplexer.md) | [sprites/README.md](sprites/README.md) | Reuse sprite slots down the raster. |
| CIA timers, keyboard scan, joystick | [io/cia1.md](io/cia1.md) | [io/joystick.md](io/joystick.md) | CIA1 IRQ; CIA2 NMI and VIC bank. |
| Read the keyboard | [tasks/read-keyboard.md](tasks/read-keyboard.md) | [charset/keyboard-matrix.md](charset/keyboard-matrix.md) | KERNAL `GETIN` vs direct matrix scan. |
| Keyboard and joysticks in one game, extra buttons | [io/keyboard-with-joysticks.md](io/keyboard-with-joysticks.md) | [io/joystick.md](io/joystick.md) | Port 1 disturbs the keyboard; nine keys are safe. |
| Mouse, paddles | [io/mouse-1351.md](io/mouse-1351.md) | [io/joystick.md](io/joystick.md) | Counter from 0 to 63 in the SID registers. |
| D64/D71/D81 disk image format | [io/disk-formats.md](io/disk-formats.md) | [kernal/file-io.md](kernal/file-io.md) | Track/sector layout, BAM, directory. |
| Serial bus, drive commands | [kernal/serial-bus.md](kernal/serial-bus.md) | [drive/own-code.md](drive/own-code.md) | KERNAL calls, and your own program in the drive. |
| Make the normal `LOAD` fast | [drive/fast-load.md](drive/fast-load.md) | [drive/fast-transfer.md](drive/fast-transfer.md) | Through the vector at `$0330`. |
| Ask for another disk | [effects/two-disks.md](effects/two-disks.md) | [drive/irq-loader.md](drive/irq-loader.md) | The demo notices the new disk by itself. |
| Start a demo from the BASIC screen | [effects/basic-start.md](effects/basic-start.md) | [effects/multi-part.md](effects/multi-part.md) | The letters fall, black closes over screen and border. |
| Letters or objects that burst like fireworks | [effects/fireworks.md](effects/fireworks.md) | [effects/basic-start.md](effects/basic-start.md) | Sprites with the pixels of the letters. |
| A demo in several parts from disk | [effects/multi-part.md](effects/multi-part.md) | [drive/load-picture.md](drive/load-picture.md) | Parts loaded while the one before runs; makes the disk. |
| Load a picture while another part runs | [drive/load-picture.md](drive/load-picture.md) | [algorithms/packers.md](algorithms/packers.md) | Packed Koala picture, shown on one frame. |
| Unpack while loading; is packing worth it? | [drive/load-unpack.md](drive/load-unpack.md) | [algorithms/packers.md](algorithms/packers.md) | Frames, disk blocks and RAM for three ways to load. |
| Load by track and sector | [drive/direct-load.md](drive/direct-load.md) | [drive/irq-loader.md](drive/irq-loader.md) | The table is made with the disk; frames saved for each file. |
| PETSCII art in the directory | [drive/directory-art.md](drive/directory-art.md) | [drive/direct-load.md](drive/direct-load.md) | A drawing on each disk, with a mark like [2/3]. |
| Load while music and an effect run | [drive/irq-loader.md](drive/irq-loader.md) | [tools/irq-loaders.md](tools/irq-loaders.md) | A small loader with source, and the finished ones. |
| SID registers, waveforms, envelope | [sid/registers.md](sid/registers.md) | [sid/envelope.md](sid/envelope.md) | Waveforms: [sid/waveforms.md](sid/waveforms.md). |
| Play a note / build a frequency table | [sid/play-note.md](sid/play-note.md) | [sid/frequency-table.md](sid/frequency-table.md) | PAL and NTSC tables differ. |
| Play samples | [sid/digi-samples.md](sid/digi-samples.md) | [sid/samples-8bit.md](sid/samples-8bit.md) | 4 bits through the volume, or 8 bits on one voice. |
| Music player integration, hard restart | [music/irq-music-player.md](music/irq-music-player.md) | [music/hard-restart.md](music/hard-restart.md) | IRQ players, banking and load-address concerns. |
| Music when there is little time | [music/tight-time.md](music/tight-time.md) | [toolchains/raster-time.md](toolchains/raster-time.md) | A queue of finished frames, or recorded registers. |
| Sound effects over music | [music/sound-effects.md](music/sound-effects.md) | [music/hard-restart.md](music/hard-restart.md) | Works with finished tunes too. |
| ROM routines outside the jump table | [optimization/sizecoding.md](optimization/sizecoding.md) | [basic/routines.md](basic/routines.md) | Tested calls into BASIC and KERNAL. |
| BASIC V2 keywords, functions, tokens | [basic/keywords.md](basic/keywords.md) | [basic/tokens.md](basic/tokens.md) | Distinguish token bytes from PETSCII. |
| Call machine code from BASIC (`SYS`) | [basic/machine-code-bridge.md](basic/machine-code-bridge.md) | [tasks/program-entrypoints.md](tasks/program-entrypoints.md) | Load address, `SYS` stub, parameter passing. |
| PETSCII, screen codes, control codes | [charset/petscii.md](charset/petscii.md) | [charset/screen-codes.md](charset/screen-codes.md) | PETSCII and screen codes are different code spaces. |
| Custom character set | [tasks/custom-charset.md](tasks/custom-charset.md) | [charset/README.md](charset/README.md) | Charset base via `$D018`; avoid the ROM holes. |
| C64 color numbers and palette | [colors/palette.md](colors/palette.md) | [colors/luma-clusters.md](colors/luma-clusters.md) | The 9 brightness levels decide gradients, contrast and mixing. Palettes: [colors/palettes.md](colors/palettes.md). |
| VIC-II screen modes, enable bits, color sources | [graphics/screen-modes.md](graphics/screen-modes.md) | [io/vic-ii.md](io/vic-ii.md) | All 8 ECM/BMM/MCM combinations. |
| Unofficial picture mode spec (FLI, IFLI, NUFLI, ECI…) | [display-modes/README.md](display-modes/README.md) | [graphics/unofficial-modes.md](graphics/unofficial-modes.md) | Per-mode specs for unofficial picture formats. |
| Demo/game effect technique | [effects/README.md](effects/README.md) | [tasks/README.md](tasks/README.md) | Named effect patterns built on task and I/O facts. |
| Open the borders | [effects/open-borders.md](effects/open-borders.md) | [irq/stable-timing.md](irq/stable-timing.md) | Top/bottom and side border removal. |
| Scroll a whole bitmap: VSP, line crunch, AGSP | [effects/agsp.md](effects/agsp.md) | [effects/dma-delay.md](effects/dma-delay.md) | VSP crashes some C64s; the second page says how to avoid it. |
| Scrolling text and character scrollers | [effects/scrolltext.md](effects/scrolltext.md) | [effects/dycp.md](effects/dycp.md) | Smooth scroll via `$D016`/`$D011`. |
| Large letters, 2 × 2 characters | [effects/big-letters.md](effects/big-letters.md) | [effects/sprite-wave.md](effects/sprite-wave.md) | The font is made from the character ROM. |
| Game loop, tile maps, scrolling, score | [game/README.md](game/README.md) | [tasks/game-loop.md](tasks/game-loop.md) | Routes to game/, effects/, sprites/, tasks/. |
| 6502 math: multiply, divide, trig, fixed-point | [math/multiply.md](math/multiply.md) | [math/README.md](math/README.md) | No native multiply/divide on 6502. |
| Parallax: layers at different speeds | [effects/parallax.md](effects/parallax.md) | [effects/parallax-chars.md](effects/parallax-chars.md) | Bands, characters or sprites, with the cost of each. |
| Choose a packer, unpack ZX0 | [algorithms/packers.md](algorithms/packers.md) | [tools/crunchers.md](tools/crunchers.md) | Sizes and cycles measured on the same files. |
| Algorithms: sort, RNG, conversion, compression, lines, 3D | [algorithms/README.md](algorithms/README.md) | Matching algorithm page | PRNG, sorting, hex/decimal, LZ/RLE, 3D math. |
| Speed optimization, cycle counting, unrolling | [optimization/speed.md](optimization/speed.md) | [optimization/advanced.md](optimization/advanced.md) | KERNAL avoidance, cycle table, speedcode. |
| Self-modifying code | [optimization/self-modifying-code.md](optimization/self-modifying-code.md) | [optimization/speedcode.md](optimization/speedcode.md) | Change number, address, opcode or jump. |
| Size optimization / sizecoding | [optimization/sizecoding.md](optimization/sizecoding.md) | [optimization/speedcode.md](optimization/speedcode.md) | ROM routine reuse and byte-saving tricks. |
| Kick Assembler: every directive | [asm/kickassembler.md](asm/kickassembler.md) | [asm/rosetta.md](asm/rosetta.md) | The second page is for source written for ACME, 64tass or ca65. |
| Change a program while it runs in VICE | [toolchains/remote.md](toolchains/remote.md) | [toolchains/vice.md](toolchains/vice.md) | A Python tool: build on save, swap graphics, read memory, take pictures. |
| Build, run, find errors, time code | [toolchains/vice.md](toolchains/vice.md) | [asm/kickassembler.md](asm/kickassembler.md) | Options of VICE and commands of its monitor. |
| Test a routine, green or red border | [toolchains/self-testing.md](toolchains/self-testing.md) | [toolchains/vice.md](toolchains/vice.md) | Also exit codes for scripts. |
| How much time is left in a frame | [toolchains/raster-time.md](toolchains/raster-time.md) | [vic/timing.md](vic/timing.md) | Colors in the border, or numbers when an effect needs the border. |
| Tools: editors, converters, debuggers, compilers, emulators, transfer | [tools/README.md](tools/README.md) | Matching tool page | PC and native C64 development tools. |
| Draw graphics or make music | [tools/graphics-editors.md](tools/graphics-editors.md) | [tools/music-editors.md](tools/music-editors.md) | Editors on PC and on the C64, with file formats. |
| Load from disk during a demo; pack data | [tools/irq-loaders.md](tools/irq-loaders.md) | [tools/crunchers.md](tools/crunchers.md) | Sparkle, Spindle, Bitfire, Krill; Exomizer, TSCrunch, Dali. |
| Complete runnable program examples | [examples/README.md](examples/README.md) | Matching `basic/`, `asm/`, `toolchains/` pages | BASIC listings plus per-assembler buildable `.prg`. |
| Cartridge modes and `$8000`/`$A000` mapping | [concepts/cartridge-modes.md](concepts/cartridge-modes.md) | [tasks/bank-switch-rom-ram.md](tasks/bank-switch-rom-ram.md) | `EXROM`/`GAME` lines select the memory config. |

## rules
- Agents MUST start here when no narrower entry point is supplied.
- Agents MUST prefer the smallest topical file that answers the question before reading broad indexes or original source files.
- Agents MUST NOT assume undocumented behavior without a cited source.
- Agents MUST distinguish `facts`, `constraints`, `aliases`, and unresolved source differences.
- Agents SHOULD consult [sources/README.md](sources/README.md) only when provenance, exact upstream wording, or a conflict between local pages is at stake.
- A directory `README.md` is the fallback when no row above matches, or when a question spans a whole domain.

## links
- agent rules: [AGENTS.md](AGENTS.md)
- style rules: [STYLE.md](STYLE.md)
- domain list: [README.md](README.md)
- source coverage: [sources/README.md](sources/README.md)
- demoscene and game-making sites, forums, video and radio: [sources/scene-sites.md](sources/scene-sites.md)
