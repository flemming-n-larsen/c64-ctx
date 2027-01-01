# TOPICS — candidates we do not cover yet

Not corpus content and not facts: a list to choose from. Agents MUST NOT answer from this file. When a topic gets its tested page, delete its row. Add a row when work on something else turns up a topic without a page.

Scope: the original C64 with a disk drive. Out of scope: special features of the Commodore 64 Ultimate (it is only used for testing), and C compilers.

## Disk drive
| topic | what a tested page would show | where to start |
|---|---|---|
| Drive memory map and its two 6522 chips | registers read back from the drive | 1541 ROM listings |
| Own code in the drive | upload, run, get a result | [Cadaver: IRQ-loader dissected](https://cadaver.github.io/rants/irqload.html) |
| Drive as a second CPU | the drive calculates while the C64 shows an effect | — |
| Two bits at a time | measured speed against the KERNAL | [pagetable: 256-byte fast loader](https://www.pagetable.com/?p=568) |
| GCR decoding while the disk turns | decoding that keeps up with the disk | [lft: GCR decoding on the fly](https://www.linusakesson.net/programming/gcr-decoding) |
| Own IRQ loader | loading while music and an effect run | Cadaver, above |
| Known loaders in Kick Assembler | Spindle, Krill, Sparkle and Bitfire on the same data | [Spindle manual](https://www.linusakesson.net/software/spindle/v3manual.pdf) |
| Loading a picture while another part runs | a packed Koala or FLI picture loaded behind the effect, unpacked, and shown on one frame; seconds from start to picture, with the KERNAL and with a fast loader | Cadaver, above |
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
| FPP, also called stretcher | any line of a picture shown on any raster line: stretch, swing, rotate; cycles left per line | [codebase64.net](https://codebase64.net/) |
| 3D dots | a field of dots that flies towards you, plotted with generated code; dots per frame | [algorithms/3d-math.md](algorithms/3d-math.md) |
| Fractals | Mandelbrot and Julia sets with table multiplication; time per picture | [math/multiply.md](math/multiply.md) |
| Twister, and FLI on every second line | a column that turns, built from line pieces; cycles left on the lines between | [display-modes/fli.md](display-modes/fli.md) |
| Picture that bends up, down and sideways | a logo moved by two waves at once, in characters and in a bitmap | [effects/swing.md](effects/swing.md), [effects/dycp.md](effects/dycp.md) |
| Filled 3D objects | sides filled line by line, sorted from back to front; also objects made of sprites; pictures per second | [algorithms/3d-math.md](algorithms/3d-math.md) |
| Flashing text and animation without redrawing | the colors of ECM changed per frame, and character sets changed with `$D018` | [display-modes/ecm.md](display-modes/ecm.md) |
| Picture above, text below | bitmap and text on one screen, with the exact cycle to change `$D011`, `$D016` and `$D018` | [irq/raster-interrupt.md](irq/raster-interrupt.md) |
| Multicolor sprites behind ordinary text or a bitmap | more colors without FLI, and the cycles it costs | [display-modes/rgbx.md](display-modes/rgbx.md) |
| Two multicolor text screens in turn | mixed colors with little memory | [display-modes/interlace.md](display-modes/interlace.md) |
| Plasma with FLI | a plasma where each block is 4 × 2 pixels or smaller; pictures per second | [effects/plasma.md](effects/plasma.md), [display-modes/fli.md](display-modes/fli.md) |
| Stars made of sprites or of pixels in a bitmap | stars at any place and speed; how many fit in a frame | [effects/starfield.md](effects/starfield.md) |
| Letters as sprites on a wave | a scroller of sprites, with more than 8 letters | [effects/sprite-multiplexer.md](effects/sprite-multiplexer.md) |
| Big FLI, 400 lines | two FLI pictures, scrolled | RECOIL, `DecodeBfli` |
| FLI bug area covered with sprites | a full 320 pixel wide multicolor FLI picture | [display-modes/nufli.md](display-modes/nufli.md) does it for hires |
| Logo formats made for sprites or characters | MLE, ILE and similar | RECOIL |

## Scrolling
| topic | what a tested page would show | where to start |
|---|---|---|
| Levels larger than memory | only the new row or column drawn from the tiles; speeds over 2 pixels per frame; NTSC | [game/scrolling.md](game/scrolling.md) |
| Free colors while scrolling | a color of its own for every place in the level, copied in time | [game/scrolling.md](game/scrolling.md) |
| Parallax by lines | bands with their own speed: a new `$D016` for each band | [effects/scrolltext.md](effects/scrolltext.md) |
| Parallax inside characters | a background that moves inside the character set while the screen scrolls the other way | — |
| Layers with sprites | sprites in front of or behind a scrolling screen, at another speed | [sprites/layers.md](sprites/layers.md) |
| Text that scrolls up | credits with `$D011`, and the bad line that moves with them; PAL and NTSC | [effects/scrolltext.md](effects/scrolltext.md) |

## Sound
| topic | what a tested page would show | where to start |
|---|---|---|
| Samples with 8 bits | more than 16 levels, measured on both SID models | [sid/digi-samples.md](sid/digi-samples.md) |
| Sound effects over music | one voice borrowed from the tune and given back | [music/player.md](music/player.md) |
| Song formats of music editors | how a tune is stored in the editor's own file, for a converter | [tools/music-editors.md](tools/music-editors.md) |

## Hardware
| topic | what a tested page would show | where to start |
|---|---|---|
| REU | copying with DMA, measured; VICE emulates it | — |
| Cartridges larger than 16 KB | bank switching, for example Magic Desk | — |
| MIDI cartridges of other makes | addresses and control values of DATEL, Namesoft and Maplin, tested in VICE; messages where the status byte is left out | [io/midi.md](io/midi.md) |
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
| Game logic in every second frame | objects moved halfway in the frames between, so the picture still runs at 50 per second; cycles saved | [tasks/game-loop.md](tasks/game-loop.md), Cadaver rant 9 |
| An interrupt inside an interrupt | long work that a raster interrupt can break into, with a guard against running twice | [irq/overview.md](irq/overview.md) |
| A demo from start to end | the parts of one screen: start, interrupts, music, effect, the change to the next part | [irq/raster-interrupt.md](irq/raster-interrupt.md) |
| Whole powers, x^n | by squaring, with cycles | [math/multiply.md](math/multiply.md) |
| Names in the high score table | the player picks letters with joystick or keyboard; the table kept on disk, and what to do the first time | [game/hiscore.md](game/hiscore.md) |
| Positions as tile number and place inside the tile | the high byte is the column in the map, so the collision test is one lookup; cycles against pixel positions | [game/tilemaps.md](game/tilemaps.md) |
| Sorting 16-bit numbers | with cycles for 16 to 255 numbers | [algorithms/sort.md](algorithms/sort.md) |
| Random numbers with a very long row | a shift register of 32 bits, with cycles | [algorithms/rng.md](algorithms/rng.md) |
| 32-bit numbers as digits | ten digits, with cycles | [algorithms/number-conversion.md](algorithms/number-conversion.md) |
| More than 128 handlers | the two halves of a table of 256 addresses, with cycles | [tasks/dispatch.md](tasks/dispatch.md) |
| Noise from the audio input of the SID | what `$D417` does about it, heard on a real machine | [sid/registers.md](sid/registers.md) |
