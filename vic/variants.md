---
type: reference
domain: vic
granularity: atomic
verified: vice
summary: "What PAL and NTSC are, what differs between the machines, and how to find out which one it is."
keywords: [PAL, NTSC, PAL-N, 6567, 6569, 8565, chip variants, PAL NTSC detection]
---

# PAL, NTSC and the other VIC-II versions
The VIC-II comes in versions with different numbers of lines and cycles. This page explains what PAL and NTSC are, lists the versions, shows what to change in a PAL program to run it on NTSC, and has a routine that finds out which version the machine has.

## facts
- PAL and NTSC are two standards for color television. A C64 was built for the television sets of the country where it was sold, and the VIC-II and the clock of the machine follow the standard.
- PAL was used in most of Europe (not in France), Africa, Asia, Australasia and South America. NTSC was used in North America, Japan and some countries in South America.
- A PAL machine shows about 50 pictures per second, and an NTSC machine about 60. NTSC has fewer lines in each picture and more cycles in each line.
- A program that does its work once per frame runs 19 % faster on NTSC than on PAL. An NTSC program runs 16 % slower on PAL.
- A program that only prints text or calculates runs on both. Trouble comes from code that counts cycles per line, needs the long time below the PAL picture, or waits for a line that NTSC does not have. Such a wait never ends.
- Changing a program so it works on the other system is called fixing.

## facts — one system or both
- A demo with effects that count cycles is simplest to write for one system. Say which one on the disk or in the text about it. The examples in this repository are written for PAL unless the page says something else.
- A game that only uses raster splits and moves things once per frame can run on both. Find out the system at the start, then choose the speed of the music and the movement. Plan the work of a frame for NTSC, which has 17,095 cycles and PAL 19,656.
- A program for one system can use the routine below to show a message on the other one.

## lookup
| | chips | lines | cycles per line | cycles per frame | CPU clock | frames per second |
|---|---|---:|---:|---:|---:|---:|
| PAL | 6569, 8565 | 312 | 63 | 19,656 | 985,248 Hz | 50.12 |
| NTSC | 6567R8, 8562 | 263 | 65 | 17,095 | 1,022,730 Hz | 59.83 |
| old NTSC | 6567R56A | 262 | 64 | 16,768 | 1,022,730 Hz | 60.99 |
| PAL-N (Drean) | 6572 | 312 | 65 | 20,280 | 1,023,440 Hz | 50.47 |

- Lines are numbered from 0. NTSC has no line above 262, and old NTSC has none above 261. If you set an interrupt there, it never comes.
- 6569R1, the first PAL chip, has 5 brightness levels instead of 9; see [../colors/luma-clusters.md](../colors/luma-clusters.md).

## lookup — what to change for NTSC
| part | PAL | NTSC |
|---|---|---|
| music called once per frame | 50 calls per second | 60: too fast; skip every sixth call |
| movement once per frame | 50 steps per second | 60 |
| code with an exact number of cycles per line | 63 | 65: other delays |
| time outside the screen, lines 251–50 | 112 lines, 7,056 cycles | 63 lines, 4,095 cycles |

## examples
A timer counts the cycles of one frame. The high byte alone tells the four versions apart: `$4C`, `$42`, `$41` or `$4F`. The program prints the name in the top left corner.

The whole program: [../examples/vic/variants.asm](../examples/vic/variants.asm)

The most important lines:

```kickass excerpt
start:
    sei
    lda #$7f                    // no interrupts from CIA 1
    sta $dc0d
    lda $dc0d
again:
    lda #$0b                    // screen off: no bad lines while counting
    sta $d011
    lda #$ff                    // count down from $FFFF
    sta $dc04
    sta $dc05
    jsr top
    lda #$11                    // load and start timer A
    sta $dc0e
    jsr top
    lda #0                      // stop
    sta $dc0e
    lda #$1b
    sta $d011
    lda $dc05
    eor #$ff                    // high byte of the number of cycles
    ldx #3
!:  cmp high,x
    beq found
    dex
    bne !-
found:                          // X = 0 also when no other matches
    stx model                   // 0 PAL, 1 NTSC, 2 old NTSC, 3 PAL-N
    txa
    asl
    asl
    asl
    tax
// ...
model:  .byte 0
high:   .byte >(312*63), >(263*65), >(262*64), >(312*65)
        .encoding "screencode_upper"
names:  .text "PAL     NTSC    OLD NTSCPAL-N   "
```

## constraints
- The display MUST be off or the interrupts disabled while the program counts. The example does both.
- The highest line number alone cannot tell PAL from PAL-N.

## verification
- Covers: PAL and NTSC in the test. Old NTSC and PAL-N were run once with the VICE models `oldntsc` and `drean`, and were recognized. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy with a wrong number for NTSC fails the test, as it should.
- The 19 % and 16 % are calculated from the frames per second in the table.
- Measured cycles per frame: 19,657, 17,095, 16,773 and 20,280. The waiting loop is exact to 7 cycles.
- The clock rates are those in the source code of VICE. Frames per second is the clock divided by cycles per frame.

## links
- a difference you can see between the 6569 and the 8565: [gray-dots.md](gray-dots.md)
- cycles the CPU gets: [timing.md](timing.md)
- stable raster on both: [../irq/stable-timing.md](../irq/stable-timing.md)
- music speed: [../music/pal-ntsc-playback.md](../music/pal-ntsc-playback.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- where PAL and NTSC were used: c64-wiki.com, [PAL](https://www.c64-wiki.com/wiki/PAL) and [NTSC](https://www.c64-wiki.com/wiki/NTSC) — GFDL
- what goes wrong on the other system, and the word fixing: Decomp/Style, [NTSC/PAL differences](https://codebase64.net/doku.php?id=base:ntsc_pal_differences), from the magazine Domination #13 — CC BY-NC-SA 4.0
- background: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf)
