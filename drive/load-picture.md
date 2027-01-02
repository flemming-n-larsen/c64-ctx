---
type: reference
domain: drive
granularity: recipe
verified: vice
summary: "Load a packed Koala picture behind a running effect and show it on one frame, with times."
keywords: [load picture, Koala, trackmo, packed picture, interleave, color RAM, picture change, ZX0]
---

# Load a picture while another part runs
Eight balls move over a text and a tune plays. Behind them a packed Koala picture comes from disk, is unpacked, and appears from one frame to the next. Balls and music do not notice. Use this page when a part of your demo has to fetch the next picture without a pause.

## facts
- The main program loads and unpacks. Everything that moves or sounds is in one raster interrupt below the picture, so it goes on in every frame.
- The picture is unpacked into VIC bank 1, where nobody sees it. The text stays in bank 0 until the change.
- There is only one color memory, and the running part uses it. The 1,000 colors of the picture wait in normal memory and are copied during the change.
- The copy takes more than half a frame, so the main program does it behind the beam. It starts at line 115 of the last old frame, when the beam has drawn the upper rows, and each row is ready long before the beam comes back to it. The interrupt then only changes the registers, below the picture.
- The parts of a Koala file are not where the VIC-II needs them. Put them in the right order before you pack, and the unpacker leaves each part in its place.
- How far apart the sectors of the file lie on the disk decides the loading time. The right distance depends on how much time your effect takes.

## lookup
### Time from start to picture, PAL
The effect takes 1,100 cycles per frame. On NTSC the packed picture took 1.52 s to load and 0.59 s to unpack.

| file | bytes | load | unpack | picture after |
|---|---:|---:|---:|---:|
| this picture, packed, sectors 13 apart | 2,150 | 1.55 s | 0.59 s | 2.2 s |
| the same from a disk image, when the drive has been at rest | 2,150 | 2.07 s | 0.59 s | 2.7 s |
| a picture with more detail, packed, sectors 12 apart | 5,730 | 3.24 s | 1.00 s | 4.3 s |
| not packed, sectors 12 apart | 10,048 | 5.11 s | | |

### The same with `LOAD` of the KERNAL
| file | bytes | load |
|---|---:|---:|
| this picture, packed | 2,150 | 6.1 s |
| a picture with more detail, packed | 5,730 | 15.4 s |
| not packed | 10,048 | 26.8 s |

The KERNAL was measured without sprites. With the eight balls on the screen, `LOAD` never came back in five of five runs, also when the interrupt was off. Without them the effect stutters: of 307 frames, 58 had no interrupt, and 244 of the other 249 came late.

### Seconds to load 2,150 bytes
| distance between sectors | effect 1,100 cycles | 3,700 cycles | 6,200 cycles | 10,400 cycles |
|---:|---:|---:|---:|---:|
| 10, as the DOS saves | 2.91 | 2.92 | 2.92 | 2.93 |
| 11 | 1.42 | 1.82 | 3.03 | 3.04 |
| 12 | 1.46 | 1.46 | 3.07 | 3.08 |
| 13 | 1.55 | 1.55 | 1.56 | 3.17 |
| 14 | 1.60 | 1.60 | 1.61 | 3.23 |
| 16 | 1.75 | 1.75 | 1.76 | 2.38 |
| 17 | 1.82 | 1.82 | 1.83 | 1.84 |
| 18 | 1.90 | 1.90 | 1.90 | 1.92 |

If the next sector passes the head before the C64 has fetched the last one, the disk must turn once more. That doubles the time. Two steps too many cost much less than one too few.

### Seconds to unpack this picture
| effect, cycles per frame | 1,100 | 3,700 | 6,200 | 10,400 |
|---|---:|---:|---:|---:|
| with the short unpacker of [packers.md](../algorithms/packers.md) | 0.59 | 0.70 | 0.86 | 1.26 |

### Memory
| address | what |
|---|---|
| `$0810`–`$1298` | program, loader, unpacker and test |
| `$4340` | the ball once more, for VIC bank 1 |
| `$5800` | 1,000 colors for `$D800`, then the background color |
| `$5C00` | screen of the picture, sprite pointers at `$5FF8` |
| `$6000` | bitmap |
| `$8000` | the packed file |

## pictures
| while it loads | after the change |
|---|---|
| ![Eight colored balls on a wave over the words LOADING A PICTURE](../images/load-picture-1.png) | ![The same balls over a sunset with a palm tree by the sea](../images/load-picture-2.png) |

## examples
| file | what |
|---|---|
| [load-picture.asm](../examples/drive/load-picture.asm) | the whole program |
| [loader.asm](../examples/drive/loader.asm) | the loader, explained in [irq-loader.md](irq-loader.md) |
| [unzx0.asm](../examples/algorithms/unzx0.asm) | the unpacker, explained in [packers.md](../algorithms/packers.md) |
| [koala-to-block.asm](../examples/drive/koala-to-block.asm) | puts a Koala picture in order for the packer |
| [picture-disk.asm](../examples/drive/picture-disk.asm) | makes a disk image with the packed picture |

Use your own picture in three steps. Put its parts in order, pack them, and make the disk:

```
java -jar KickAss.jar koala-to-block.asm -binfile -o picture.bin
zx0 picture.bin picture.zx0
java -jar KickAss.jar picture-disk.asm
```

The order is the same as in memory:

```kickass excerpt
.const kla = LoadBinary("picture.kla", BF_KOALA)

* = $5800
    .fill 1000, kla.getColorRam(i)
    .byte kla.getBackgroundColor()
    .fill 23, 0
* = $5c00
    .fill 1000, kla.getScreenRam(i)
    .fill 24, 0                 // the last 8 of these are the sprite pointers
* = $6000
    .fill 8000, kla.getBitmap(i)
```

Kick Assembler writes the disk, with the distance you choose:

```kickass excerpt
.disk [filename="picture.d64", name="PICTURES", id="01", interleave=13] {
    [name="PICTURE", type="prg", segments="Picture"]
}
.segment Picture [start=$8000]  // the address where the loader puts it
    .import binary "picture.zx0"
```

The interrupt calls `show`, and the main program calls `copy_colors` when the picture is unpacked:

```kickass excerpt
show: {                         // bank and registers, in the first lines below the picture
// ...
    lda BACK
    sta $d021
    lda #%00111101              // VIC bank 1
    sta $dd02
    lda #$78                    // screen at $5C00, bitmap at $6000
    sta $d018
    lda #$18                    // multicolor
    sta $d016
    lda #$3b                    // bitmap
    sta $d011
    inc part
    lda #0
    sta ready
    rts
}
// There is only one color memory, so it is copied behind the beam: each row after the beam has drawn it for the
// last time in the old picture, and before the beam comes back to it in the new one. The interrupt goes on meanwhile
copy_colors: {
!:  lda $d012
    sec
    sbc #START
    cmp #16                     // a few lines later will do: a long interrupt can hide the first ones
    bcs !-
    inc ready                   // the interrupt on line 251 shows the picture
    .for (var block = 0; block < 5; block++) {
        ldx #39
!:      .for (var row = 0; row < 5; row++) {
            lda COLORS + (block*5 + row)*40,x
            sta $d800 + (block*5 + row)*40,x
        }
        dex
        bpl !-
// ...
    }
    rts
}
```

## constraints
- The interrupt MUST call `show` before it does anything else, so that the registers are written between the last line of the picture, 250, and line 48.
- The interrupt MUST be over by line 130, or `copy_colors` never finds its start. An effect that took 11,400 cycles below the picture worked on PAL, and one of 7,500 on PAL and NTSC.
- The rows that are copied in the old frame MUST be drawn by then. Start the copy later if you make it faster.
- The program and the effect MUST NOT use `$5800`–`$7FFF` or the place of the packed file while the picture is loaded.
- Sprites need their data and pointers in the new bank too.
- Measure the distance again when your effect changes, and take one that is a step or two above the limit in the table. Each step costs less than a tenth of a second.

## verification
- Covers: PAL and NTSC in VICE with a 1541. Real hardware has not been run, and a real drive at another speed has not been tested.
- The program saves the packed picture on an empty disk, loads it, unpacks it, and shows it. Then it compares two sums for each page of memory and all 1,000 colors with the original. It also demands at most 82 frames to load and 32 to unpack (98 and 38 on NTSC), and that the registers change in lines 251 to 254.
- A timer counts frames, and the interrupt counts too. Both must agree, so no frame was lost.
- In a copy without sprites, the last frame before the change and the first five after it were compared with the Koala file, on PAL and NTSC. The first has the text only. In each of the others all 64,000 pixels are right, also with the longer effects above.
- In a copy that starts at line 60, colors of the picture can be seen in the old text on the last frame. A copy with a distance of 10 fails the test, as it should.
- The times come from the cycle counter of VICE. The disk image was made with [picture-disk.asm](../examples/drive/picture-disk.asm), and the program loaded from it. The picture with more detail is the one in [packers.md](../algorithms/packers.md).
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when all this is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.

## links
- unpack while it loads: [load-unpack.md](load-unpack.md)
- other picture formats: [../display-modes/file-formats.md](../display-modes/file-formats.md)
- a whole demo that loads its parts this way: [../effects/multi-part.md](../effects/multi-part.md)
- parts, fades and a script: [../effects/demo.md](../effects/demo.md)
- colors behind the beam while scrolling: [../game/scrolling.md](../game/scrolling.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- packer: [ZX0](https://github.com/einar-saukas/ZX0) by Einar Saukas, version 2.2
- loader and unpacker: [irq-loader.md](irq-loader.md), [../algorithms/packers.md](../algorithms/packers.md)
- The code and the picture are this repository's own.
