---
type: reference
domain: irq
granularity: recipe
verified: vice
summary: "Install raster interrupts with and without the KERNAL; two tested programs and the usual mistakes."
keywords: [raster interrupt, raster IRQ, acknowledge, screen split, KERNAL coexistence]
---

# Raster interrupts
A raster interrupt runs your code when the picture reaches a line that you choose. Here are the steps to install one, two complete programs, with and without the KERNAL, and the usual mistakes.

## sequence
1. Use `SEI`, so that no IRQ comes during the setup.
2. Switch the CIA interrupts off: `$7F` to `$DC0D` (and `$DD0D`), then read the register.
3. Set the vector: `$0314` with the KERNAL on, `$FFFE` with it off.
4. Write the line to `$D012`, and bit 8 of the line to bit 7 of `$D011`.
5. Write 1 to `$D01A`, acknowledge with `ASL $D019`, then `CLI`.
6. In the handler: do the work, set the next line and vector, acknowledge, restore the registers, and end with `RTI`.

## lookup — which way
| | KERNAL on, `$0314` | KERNAL off, `$FFFE` |
|---|---|---|
| cycles before the handler starts | 29 more | — |
| `A`, `X`, `Y` | saved by the KERNAL | saved by the handler |
| end of the handler | `JMP $EA81` or `JMP $EA31` | `RTI` |
| BASIC and KERNAL routines | work | not there |
| RAM at `$A000`-`$BFFF` and `$E000`-`$FFFF` | hidden by ROM | free to use |
| RESTORE key | handled by the KERNAL | needs a handler at `$FFFA` |

## pictures
![The BASIC start screen; the part between two lines is red, the rest is blue, border included](../images/raster-interrupt.png)

| lines | color | set by |
|---|---|---|
| 0–100 | ![blue](../images/color-6.png) 6 | `bottom`, in the frame before |
| 100–200 | ![red](../images/color-2.png) 2 | `top` |
| 200–311 | ![blue](../images/color-6.png) 6 | `bottom` |

The color changes in the middle of a line. For a clean edge, see [stable-timing.md](stable-timing.md).

## examples
This program keeps the KERNAL. BASIC is still running, and `TI` counts one per frame, 50 per second on PAL instead of 60.

The whole program: [../examples/irq/raster-interrupt-kernal.asm](../examples/irq/raster-interrupt-kernal.asm)

The most important lines:

```kickass excerpt
.const TOP    = 100             // first interrupt line
.const BOTTOM = 200             // second interrupt line
// ...
start:
    sei                         // no interrupt while the setup is half done
    lda #$7f                    // CIA 1 timer interrupt off
    sta $dc0d
    lda $dc0d                   // reading clears one that is waiting
    lda #<top
    sta $0314
    lda #>top
    sta $0315
    lda #TOP
    sta $d012
    lda $d011                   // bit 7 is bit 8 of the line
    and #$7f
    sta $d011
    lda #1                      // raster interrupt on
    sta $d01a
    asl $d019                   // clear one that is waiting
    cli
    rts                         // back to BASIC

top:
    lda #2                      // red
    sta $d020
    sta $d021
    lda #<bottom
    ldx #>bottom
    ldy #BOTTOM
    sta $0314
    stx $0315
    sty $d012
    asl $d019                   // acknowledge
    jmp $ea81                   // short end: restore A, X, Y and return

bottom:
    lda #6                      // blue
    sta $d020
    sta $d021
    lda #<top
    ldx #>top
    ldy #TOP
    sta $0314
    stx $0315
    sty $d012
    asl $d019
    jmp $ea31                   // long end: clock, cursor and keyboard, once per frame
```

This program works without the KERNAL.

The whole program: [../examples/irq/raster-interrupt.asm](../examples/irq/raster-interrupt.asm)

The most important lines:

```kickass excerpt
.const TOP    = 100
.const BOTTOM = 200
// ...
top:
    pha                         // the CPU saves only the flags and the address
    txa
    pha
    tya
    pha
    lda #2
    sta $d020
    sta $d021
    lda #<bottom
    ldx #>bottom
    ldy #BOTTOM
    jmp next

bottom:
    pha
    txa
    pha
    tya
    pha
    lda #6
    sta $d020
    sta $d021
    lda #<top
    ldx #>top
    ldy #TOP
next:
    sta $fffe
    stx $ffff
    sty $d012
    asl $d019
    pla
    tay
    pla
    tax
    pla
nmi:
    rti
```

## lookup — ways to acknowledge
| code | works |
|---|:---:|
| `ASL $D019`, `LSR $D019`, `INC $D019`, `DEC $D019` | yes |
| `LDA #1`, `STA $D019` | yes |
| `LDA #$FF`, `STA $D019` | yes, clears all four sources |
| `LDA $D019`, `STA $D019` | yes |
| `LDA $D019` | no |
| `LDA #0`, `STA $D019` | no |

## constraints
- The handler MUST acknowledge the interrupt. Without this, the handlers ran 24,678 times instead of 451 in the same time.
- The CIA 1 timer MUST be off, unless the handler tests where the interrupt came from. With the timer on, the handlers also ran on other lines: 803 times instead of 451.
- Bit 7 of `$D011` MUST be 0 for lines 0–255. With the bit set, the example waited for line 356, which does not exist, and no interrupt came.
- When the next line is on the other side of 255, write `$D011` before `$D012`. With `$D012` first, the old bit 8 and the new number were line 286 for a moment, just where the beam was, and an interrupt came there: see [../effects/basic-start.md](../effects/basic-start.md).
- With `$0314`, use `JMP $EA31` in one handler per frame. The clock and keyboard then run once per frame.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs both examples in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The ways to acknowledge and the numbers in `## constraints` come from one run each of changed copies, 12,000,000 cycles. The test does not repeat them.
- Copies without the acknowledge fail the test, as they should.

## links
- a whole demo built on two interrupts: [../effects/demo.md](../effects/demo.md)
- long work that others can break into: [nested.md](nested.md)
- picture above, text below: [screen-split.md](screen-split.md)
- vectors and sources: [overview.md](overview.md)
- same cycle in every frame: [stable-timing.md](stable-timing.md)
- RESTORE key: [nmi.md](nmi.md)
- music in the interrupt: [../music/irq-music-player.md](../music/irq-music-player.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page.
- c64ref: [KERNAL disassembly](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt), addresses `$FF48`, `$EA31`, `$EA81` and `$FE43`.
