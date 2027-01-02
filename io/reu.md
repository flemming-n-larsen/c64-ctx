---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Use a REU: copy one byte per cycle, fill, swap, compare, find its size, and scroll with it."
keywords: [REU, RAM expansion unit, DMA, 1750, 1764, fast copy, memory expansion, $DF01]
---

# REU, the memory expansion
The REU is a cartridge with 128, 256 or 512 KB of extra memory and a chip that copies between that memory and the C64. It moves one byte in every cycle, several times faster than the CPU can. The registers are at `$DF00`–`$DF0A`.

A program can require a REU only if its users have one. Say so in the description of a demo or a game.

## facts
- The CPU stands still while a transfer runs. An interrupt also waits until the last byte is copied: 10000 bytes take about half a frame. Cut a large copy into pieces if a raster interrupt must be on time.
- The CPU cannot read the extra memory. Everything goes through a copy.
- The VIC-II has the first right to the bus, as it has with the CPU. A bad line stops the transfer for 43 cycles.
- After a transfer, both addresses are behind the last byte, and the length is 1. The next block can continue there, but the length must be written again.
- With bit 5 of the command (autoload), addresses and length are as they were written. The same transfer can then be started again with one store.
- The REU sees the same memory as the CPU. To reach the RAM below `$D000`, the I/O must be switched off, and then the registers of the REU are gone too. For this there is a second way to start: the command waits for a write to `$FF00`.

## lookup
| register | content |
|---|---|
| `$DF00` | status, read only. Bit 6: done. Bit 5: a difference was found. Reading clears them |
| `$DF01` | command, see below |
| `$DF02`, `$DF03` | address in the C64 |
| `$DF04`, `$DF05` | address in the REU |
| `$DF06` | bank of 64 KB in the REU. With up to 512 KB, bits 3–7 are always 1 when you read |
| `$DF07`, `$DF08` | length. 0 is 64 KB |
| `$DF09` | interrupts, of little use because the CPU stands still |
| `$DF0A` | bit 7: the address in the C64 stands still. Bit 6: the address in the REU stands still |

| command in `$DF01` | starts at once | waits for `$FF00` | once more with autoload |
|---|---:|---:|---:|
| C64 to REU | `$90` | `$80` | `$B0` |
| REU to C64 | `$91` | `$81` | `$B1` |
| swap both | `$92` | `$82` | `$B2` |
| compare | `$93` | `$83` | `$B3` |

### Time
| transfer | cycles |
|---|---:|
| copy or compare, per byte | 1 |
| swap, per byte | 2 |
| write all eight registers, with the values in the code | 48 |
| copy 8000 bytes, all included | 8048 |
| swap 8000 bytes | 16048 |
| start the same transfer again | 6, and the bytes |
| added by a picture with 25 bad lines | 1075 |
| added by 8 sprites side by side, 21 lines high | 398 |
| added by one sprite | 104 |

## pictures
![A large colored landscape of small shapes. Each character has its own color](../images/reu-scroll.png)

The second program. The world has 256×256 characters and a color of its own for each, 128 KB in all. The program copies the whole window from the REU in every frame.

## examples
### Copy, fill, swap and compare
The program contains a macro for one transfer, a routine that finds the size, a fill with one byte, and the start with `$FF00`.

The whole program: [../examples/io/reu.asm](../examples/io/reu.asm)

The most important lines:

```kickass excerpt
// To the RAM below $D000: wait for a write to $FF00, so that the I/O can be switched off first
under:
    Reu(%10000001, $d000, $012345, $1000)
    lda #$34
    sta $01
    lda $ff00
    sta $ff00                   // starts here
    lda #$35
    sta $01
    rts
```

`reusize` writes the number of each bank into the bank, from 255 down to 0, and then reads from 0 upwards. In a small REU, several numbers go to the same bank, and the lowest one is written last. The first wrong number is the number of banks. Bit 4 of `$DF00` is not enough: it is set on both the 1764 and the 1750.

### Scroll a world with free colors
With the CPU, moving all characters and colors takes more than the time outside the picture, so the usual program needs two screens and a trick for the colors. With a REU, 2000 bytes fit below the picture, and the step can be of any size. This program moves 5 pixels to the side and 3 up or down per frame.

The whole program: [../examples/io/reu-scroll.asm](../examples/io/reu-scroll.asm)

The most important lines:

```kickass excerpt
    ldx column
    ldy row
    .for (var i = 0; i < 25; i++) {
        stx $df04
        sty $df05
        lda #40
        sta $df07
        lda #FROM_REU
        sta $df01
        iny
    }
```

Each row of the world is a page in the REU, so the row number is the high byte of the address. The address in the C64 is right by itself, because the rows on the screen follow each other. Characters and colors together take 3160 cycles, which is 50 lines.

## constraints
- Interrupts MUST NOT change `$01` or the registers of the REU during the setup of a transfer. Use `SEI`, or do all transfers in the same interrupt.
- `$DF0A` MUST be set to 0 by a program that has not written it itself before.
- Autoload takes back the values that the CPU wrote last. Do not mix it with transfers that continue from the address of the one before.
- A compare stops with the address one behind the difference. With autoload that address is lost.
- Copying color RAM to the REU also copies the upper four bits, which are random. Use `AND #$0F` after reading them back.
- `$DF00`–`$DFFF` is also used by other cartridges. Test for a REU before you use it.

## verification
- Covers: 8000 random bytes to and from the REU, swap, compare with and without a difference, fill, `$FF00`, autoload, the registers afterwards, and the time of each, on PAL in VICE with 512 KB. Real hardware has not been run.
- The same program also passed with a REU of 128 KB, 256 KB and 16 MB. Without a REU, `reusize` gave 0.
- In the scrolling program, one row of the screen and its colors are calculated again and compared in each of 1000 frames. With a fault in the calculated address of the colors, the test stopped with a red border.
- The cycles of `before` and `after` are measured: from line 252 to line 302. `image:` locks the picture after 1000 frames.
- `scripts/test-vice.ps1` runs both programs. Measured with VICE 3.11 x64sc and Kick Assembler 5.25. `//! reu: 512` connects the REU, in VICE the options `-reu -reusize 512`.

## links
- the same scrolling without a REU: [../game/scroll-tiles.md](../game/scroll-tiles.md)
- cycles that the VIC-II takes: [../vic/timing.md](../vic/timing.md)
- what `$01` does: [processor-port.md](processor-port.md)
- color RAM: [color-ram.md](color-ram.md)
- fast copying with the CPU: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page.
- registers and their values after a transfer: codebase64.net, [REU registers](https://codebase64.net/doku.php?id=base:reu_registers) by Marko Mäkelä
- use, and bit 4 of the status: [Programming the REU](https://www.zimmers.net/anonftp/pub/cbm/documents/chipdata/programming.reu) by Richard Hable
- finding the size from the top bank down: codebase64.net, [REU detect](https://codebase64.net/doku.php?id=base:reu_detect)
