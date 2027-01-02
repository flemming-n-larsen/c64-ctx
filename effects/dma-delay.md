---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "VSP: move a whole bitmap sideways with one write to $D011, and why some C64s crash."
keywords: [VSP, DMA delay, variable screen position, horizontal scroll, VSP crash, VSP bug, bitmap scroll]
---

# DMA delay (VSP): move the whole picture sideways
One write to `$D011` at the right cycle moves the whole screen up to 39 characters to the side. Nothing is copied, so a full bitmap in color can scroll smoothly. Some C64s crash from it: read the warning below before you use it.

## facts
- The trick makes a bad line that starts late. The VIC-II then reads and counts fewer than 40 cells on that line, and everything after it is moved by the cells it did count.
- Each cycle later gives one cell less. The VIC-II counts from the cell where the line starts to the end of the line.
- The line with the trick shows garbage. Put it on line 50: that line is hidden under the border, and the picture of 200 lines is complete.
- The next line must be a normal bad line. It reads the row again from the new place, so the picture is clean from its first line.
- `$D016` moves the picture the last 0–7 pixels. Use 38 columns to hide the edges.
- The cells that leave on one side come in on the other side, one row higher or lower, because the rows lie one after the other in memory.
- The trick takes lines 47–53, and the rest of the frame is free.
- VSP stands for Variable Screen Position.

## lookup
| `STA $D011` starts in cycle of line 50 | first cell of the picture |
|---:|---:|
| 49 | 1 |
| 48 | 2 |
| 25 | 25 |
| 12 | 38 |
| 11 | 39 |

The first cell is 50 minus the cycle, as the VICE monitor shows it. For cell 0, write a value that gives no bad line.

## the crash on some machines
**On some C64s this trick damages memory, and the program crashes.** It depends on the temperature, the version of the VIC-II and the board, and on how the machine happened to start: switching it off and on sometimes helps. Linus Åkesson found the cause: the VIC-II changes its address at a bad moment, and the memory chips mix up some of their rows.

- Only addresses that end in `7` or `F` can change. Each bit can become the same bit of another such address in the same page.
- Bytes that are equal cannot be damaged by this. Make the 32 bytes at `7` and `F` in a page the same, for example `NOP` in code, or an empty last line in each character of a font.
- You can also leave these bytes unused, or write graphics again from a copy.
- VICE does not crash by default. Start it with `-VICIIvspbug` to test your program.

Eight runs of the example with `-VICIIvspbug`, each like another machine:

| | result |
|---|---|
| machines that crashed | 4 of 8, all in the first 36 frames |
| machines without damage | 4 of 8, in more than 110 frames |
| addresses changed in 12 KB of test data, in two of the runs | 465 and 527, all ending in `7` or `F` |
| changed in 4 KB where the bytes at `7` and `F` are equal | 0 |

## lookup — a program that survives
[dma-delay-safe.asm](../examples/effects/dma-delay-safe.asm) is a whole program, with music and a moving picture, made so that the crash cannot reach it:

| part | what keeps it safe |
|---|---|
| code | `NOP` at every address that ends in `7` or `F`; a macro puts them in |
| the slide for the exact cycle | a page of its own, where these bytes are `$C9` like the rest of the slide |
| tables | only the even addresses are used |
| zero page | no variable at `$07`, `$0F`, `$17` and so on |
| stack | it starts at `$01FE`, and the 6 bytes on it during the trick are `$01FE`–`$01F9` |
| interrupt vector | its high byte is at `$FFFF`. The 32 bytes of that page get the same value, and all interrupts start in one page, so only the low byte changes |
| matrix | one value everywhere. The colors come from `$D021`, changed for each row, and from color RAM, which is a chip of its own |
| bitmap, 20 pages | the 32 bytes are the same already: plain sky or plain mountain |
| bitmap, 12 pages | 384 bytes are written again in each frame, before the beam gets there |

Eight runs with `-VICIIvspbug`, each like another machine and for thousands of frames:

| | result |
|---|---|
| runs where memory that the program no longer needs was damaged | 5 of 8 |
| wrong bytes in code, tables, matrix and bitmap when a new frame starts, in 96 looks | 0 |
| pictures that differ from those of a run without the crash, in 96 looks | 0 |
| the same when the bitmap is not repaired, in 2 runs | about 1,900 wrong bytes, all 10 pictures different |

## pictures
| 116 pixels to the side | 270 pixels |
|---|---|
| ![Mountains against a sky in bands of color, mirrored in a lake](../images/dma-delay-1.png) | ![The same picture moved to the left, with the left part coming in on the right](../images/dma-delay-2.png) |

![The safe program: black and blue mountains, and the sun in front of a sky in bands of color](../images/dma-delay-safe.png)

## examples
The whole program: [../examples/effects/dma-delay.asm](../examples/effects/dma-delay.asm). It moves a bitmap 312 pixels to the side and back, one pixel per frame.

The most important lines:

```kickass excerpt
stable:
    ldx #10
!:  dex
    bne !-
    lda fine
    sta $d016
    lda yscroll                 // 2: line 50 becomes a bad line. 3: it does not
    jmp (into)                  // each byte further in is one cycle less
slide:
    .fill 38, $c9
    .byte $c5, $ea
write:
    sta $d011                   // the VIC starts to read here
    lda #$3b
    sta $d011                   // the next line is a normal bad line: the picture starts
// ...
prepare:
    lda position
    eor #$ff
    clc
    adc #1
    and #7                      // 38 columns
    sta fine
    lda position
    clc
    adc #7
    tax
    lda position+1
    adc #0
    lsr
    txa
    ror
    lsr
    lsr                         // cells = (position + 7) / 8, 0-39
    tax
    bne !+
    lda #$3b                    // no cells: no bad line on line 50
    sta yscroll
    lda #<slide
    bne set
!:  lda #$3a
    sta yscroll
    txa
    clc
    adc #<slide-1
set:
    sta into
    lda #>slide
    sta into+1
```

The macro of the safe program, and some of its code. The number is the size of the instructions in bytes:

```kickass excerpt
.macro ROOM(n) {
    .if (mod(*, 8) + n > 7) .fill 8 - mod(*, 8), NOP
}
// ...
play:
    ROOM(4)
    dec wait
    beq !+
    ROOM(3)
    jmp arpeggio
!:  ROOM(4)
    lda #7
    sta wait
```

## constraints
- The write must come at an exact cycle. Use a [stable raster](../irq/stable-timing.md), and no sprites on these lines.
- The VIC-II must be between two rows when you write: on a line where no row is being shown.
- The example goes to 312 pixels. From there the next step is a whole row: take one row away with [line crunch](line-crunch.md) and start again at cell 0.
- In the safe program the gaps take time too: each `NOP` is 2 cycles, and a loop can get slower when it moves. Set exact delays after the code has its place.
- To leave a graphics page without repair, all its 32 bytes at `7` and `F` must be the same. In a bitmap they are the last lines of 32 cells.
- The slide of `$C9` bytes must stay in one page, because only its low byte is calculated.
- When the picture is wider than the screen, you must draw the new column before it comes into sight. See [agsp.md](agsp.md).

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run. An NTSC line has 65 cycles, so the delays must be changed.
- `scripts/test-vice.ps1` assembles and runs both programs, and checks the line and cycle of the write. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- At ten places from 0 to 312 pixels the picture was compared with a separate model, which takes each pixel from the bitmap in memory: 0 wrong pixels of 60,800 in all of them. The test does not repeat this.
- The crash was run with VICE's own model of it. It shows which addresses are in danger. It does not tell how many real machines crash, or how often. The test does not repeat this.
- The safe program compares the 32 bytes of each page at its start, and stops with a red border when they differ. Its notes were followed for 33 steps and were the ones in its tables. The runs with the crash are not part of the test, and no real machine has run it.
- A copy where the write comes 5 cycles later fails the test, as it should.

## links
- up and down: [line-crunch.md](line-crunch.md) and [fld.md](fld.md)
- scrolling with characters, which is safe on all machines: [../game/scrolling.md](../game/scrolling.md)
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- the options of VICE: [../toolchains/vice.md](../toolchains/vice.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code and the picture are this repository's own.
- technique: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.14.6, "DMA delay / VSP"
- the crash and how to avoid it: Linus Åkesson, [Safe VSP](https://www.linusakesson.net/scene/safevsp/index.php), 2013
- how VICE models the crash: [vicii-cycle.c](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/viciisc/vicii-cycle.c)
