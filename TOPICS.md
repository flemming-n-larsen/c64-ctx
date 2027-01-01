# TOPICS — candidates we do not cover yet

Not corpus content and not facts: a list to choose from. Agents MUST NOT answer from this file. When a topic gets its tested page, delete its row. Add a row when work on something else turns up a topic without a page.

Scope: the original C64 with a disk drive. Out of scope: special features of the Commodore 64 Ultimate (it is only used for testing), and C compilers.

## Disk drive
| topic | what a tested page would show | where to start |
|---|---|---|
| Drive memory map and its two 6522 chips | registers read back from the drive | 1541 ROM listings |
| The first `LOAD` that never returns | in about 1 of 100 runs in VICE the KERNAL waits for ever when the drive is used right after the start; where it waits, and if a real C64 does it too | — |
| Own code in the drive | upload, run, get a result | [Cadaver: IRQ-loader dissected](https://cadaver.github.io/rants/irqload.html) |
| Drive as a second CPU | the drive calculates while the C64 shows an effect | — |
| Two bits at a time | measured speed against the KERNAL | [pagetable: 256-byte fast loader](https://www.pagetable.com/?p=568) |
| GCR decoding while the disk turns | decoding that keeps up with the disk | [lft: GCR decoding on the fly](https://www.linusakesson.net/programming/gcr-decoding) |
| Own IRQ loader | loading while music and an effect run | Cadaver, above |
| Known loaders in Kick Assembler | Spindle, Krill, Sparkle and Bitfire on the same data | [Spindle manual](https://www.linusakesson.net/software/spindle/v3manual.pdf) |
| Loading a picture while another part runs | a packed Koala or FLI picture loaded behind the effect, unpacked, and shown on one frame; seconds from start to picture, with the KERNAL and with a fast loader | Cadaver, above |
| How loaders send a byte | one bit or two at a time, with or without the ATN line, at a fixed speed or step by step: speed, and what each one needs, such as one drive on the bus or no sprites | [C64-Wiki: Comparison of IRQ loaders](https://www.c64-wiki.com/wiki/Comparison_of_IRQ_loaders) |
| Packers compared | the same picture, code and tune through ZX0, Exomizer, ByteBoozer, TSCrunch, LZSA and RLE: size, cycles to unpack, bytes of unpacker | [tools/crunchers.md](tools/crunchers.md) |
| Unpacking while loading | time from start to picture when the data is unpacked as it arrives | — |
| Multi-part demos | hiding the load between parts, memory plan, disk change | — |

## Screen tricks
| topic | what a tested page would show | where to start |
|---|---|---|
| Line crunch | text rows squeezed to one line, scrolling a bitmap upwards | [VIC article](https://cebix.net/VIC-Article.txt) |
| VSP / DMA delay | the whole picture moved sideways, and the crash on some machines | VIC article |
| AGSP | any-direction bitmap scrolling from the two above | — |
| Music together with full-screen sprite effects | cycles a player takes per frame, and what fits: the player in the free lines; a tune written for a call every 2nd, 3rd or 4th frame; the player split over several frames; SID registers recorded in advance and only copied | [sprites/full-screen.md](sprites/full-screen.md) |
| TRIFLI, MRFLI, ASSLACE, Megatext, MUCSU, MUCSUH, MUCSUFLI, AH, PRS | what these graphics modes do: only the names were found. George Taylor describes TRI-FLI in 1996 as an idea, not as a finished mode ([disC=overy 1](http://www.devili.iki.fi/pub/Commodore/docs/magazines/discovery/issue1.txt)) | a program that shows them, taken apart |
| Several 3D objects at once | sides sorted from back to front and filled one by one; objects made of sprites; pictures per second | [effects/filled-3d.md](effects/filled-3d.md) |
| Big FLI, 400 lines | two FLI pictures, scrolled | RECOIL, `DecodeBfli` |
| FLI bug area covered with sprites | a full 320 pixel wide multicolor FLI picture | [display-modes/nufli.md](display-modes/nufli.md) does it for hires |
| Logo formats made for sprites or characters | MLE, ILE and similar | RECOIL |
| Letters of 2 × 2 characters | a font 16 × 16 pixels from the character ROM, and a scroller two rows high | [effects/scrolltext.md](effects/scrolltext.md) |
| FPP on every second line | `$D018` and `$D011` changed only on every second line: one whole line is free for calculation or sprites; twisters with a shadow, waving carpets, a bar that turns around the other axis | [effects/twister.md](effects/twister.md), [effects/fpp.md](effects/fpp.md) |
| FLI logo that bends | bitmap and colors together, each part stored in three versions: up, straight, down | [effects/bent-picture.md](effects/bent-picture.md) |
| Julia set that moves | c changed a little for each picture, in low resolution, calculated over several frames | [effects/fractals.md](effects/fractals.md) |
| One character set that turns into another | remove the old pixels and add the new ones, in scattered order | [effects/blending.md](effects/blending.md), [algorithms/shuffle.md](algorithms/shuffle.md) |
| ECM with more than four backgrounds | `$D021`–`$D024` changed in every second frame, or from row to row | [display-modes/ecm.md](display-modes/ecm.md) |
| Sprites in the open border on NTSC | the frame has 263 lines: which Y comes twice, and what is left of a sprite at the bottom; first and last line that can be seen on real screens | [effects/open-borders.md](effects/open-borders.md) |
| 3D turned around three axes | nine numbers for each frame, then nine multiplications for each point; objects that move through the room | [algorithms/3d-math.md](algorithms/3d-math.md) |

## Scrolling
| topic | what a tested page would show | where to start |
|---|---|---|
| Levels larger than memory | only the new row or column drawn from the tiles; speeds over 2 pixels per frame; NTSC | [game/scrolling.md](game/scrolling.md) |
| Free colors while scrolling | a color of its own for every place in the level, copied in time | [game/scrolling.md](game/scrolling.md) |
| One color for each tile | with tiles 4 characters wide, a step to the side changes only one column of colors in four; cycles saved | [game/scrolling.md](game/scrolling.md) |
| Scrolling in all directions, one character at a time | scroll values that rest in the middle, 3 or 4, so a turn leaves time; the work spread over the steps; on NTSC the colors written in two halves | [game/scrolling.md](game/scrolling.md) |
| Parallax by lines | bands with their own speed: a new `$D016` for each band | [effects/scrolltext.md](effects/scrolltext.md) |
| Parallax inside characters | a background that moves inside the character set while the screen scrolls the other way | — |
| Layers with sprites | sprites in front of or behind a scrolling screen, at another speed | [sprites/layers.md](sprites/layers.md) |

## Sound
| topic | what a tested page would show | where to start |
|---|---|---|
| Samples with 8 bits | more than 16 levels, measured on both SID models | [sid/digi-samples.md](sid/digi-samples.md) |
| Sound effects over music | one voice borrowed from the tune and given back | [music/player.md](music/player.md) |
| Song formats of music editors | how a tune is stored in the editor's own file, for a converter | [tools/music-editors.md](tools/music-editors.md) |
| How the noise of the SID works | its shift register of 23 bits: when it repeats, and how TEST starts it again | [sid/waveforms.md](sid/waveforms.md) |

## Hardware
| topic | what a tested page would show | where to start |
|---|---|---|
| REU | copying with DMA, measured; VICE emulates it | — |
| Cartridges larger than 16 KB | bank switching, for example Magic Desk | — |
| MIDI cartridges of other makes | addresses and control values of DATEL, Namesoft and Maplin, tested in VICE; messages where the status byte is left out | [io/midi.md](io/midi.md) |
| KoalaPad | the drawing tablet: read like paddles | [io/mouse-1351.md](io/mouse-1351.md) |
| PAL-M, the C64 of Brazil | lines, cycles and frame rate, from a primary source | [vic/variants.md](vic/variants.md) |

## Tools
| topic | what a tested page would show | where to start |
|---|---|---|
| Image converters | the same picture through png2prg, Mufflon and others, checked with RECOIL | [tools/graphics-converters.md](tools/graphics-converters.md) |
| Comparing two routines | same result for all inputs, with cycles and bytes | — |
| Snapshots and video from VICE | save the state of the machine, go on from it, and record a demo | [toolchains/vice.md](toolchains/vice.md) |

## Games and programs
| topic | what a tested page would show | where to start |
|---|---|---|
| Noise from the audio input of the SID | what `$D417` does about it, heard on a real machine | [sid/registers.md](sid/registers.md) |
| Codes of different length | a tree of small tables, as in Huffman codes: short codes for what comes often | [tasks/bitstream.md](tasks/bitstream.md) |
| Faster jumps through a table | all routines on one page, or each at the start of its own page: only one byte of the `JMP` changes; the table in the stack | [tasks/dispatch.md](tasks/dispatch.md) |
| Hexadecimal text to a number | both cases of A–F | [algorithms/number-conversion.md](algorithms/number-conversion.md) |
| Threads switched by an NMI | the IRQ stays free for the screen | [irq/cooperative-threads.md](irq/cooperative-threads.md) |
| Programs in MADS or Buddy Assembler | how to know them, and their directives in Kick Assembler | [asm/rosetta.md](asm/rosetta.md) |
