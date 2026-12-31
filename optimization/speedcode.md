---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "A 91-byte generator writes 6,001 bytes of fast code that moves 1000 colors per frame; tested."
keywords: [speedcode, code generator, runtime code generation, unrolled code, color plasma, page crossing]
---

## facts
- Speedcode is a loop written out: only the useful instructions are left.
- It is large and regular, so a small program can write it when the part starts. It then takes no room in the file.
- The code can have a different address or number in every place. That replaces calculations in the frame.
- One register can still move everything. Here Y is added to all 1000 table addresses.

## lookup — this example
| | value |
|---|---:|
| generator | 91 bytes |
| code it writes | 6,001 bytes |
| time to write it | 209,308 cycles, 10.6 PAL frames |
| one cell: `LDA` table,Y and `STA` | 8 cycles |
| 1000 cells, without bad lines | 8,006 cycles |

## pictures
Every cell has its own place in the color table: one wave for the column plus one for the row. All 1000 cells get a new color in every frame:

![Bands of blue, purple, cyan and white in rounded shapes over the whole screen](../images/speedcode.png)

## examples
```kickass
// Speedcode: a short generator writes 1000 LDA/STA pairs, and they run in every frame.
BasicUpstart2(start)
//! run: cycles=5000000
//! run: cycles=5000000

.const SCREEN = $0400
.const CODE   = $4000           // 6001 bytes
.const PERIOD = 64              // the colors repeat after 64 steps
.const dst    = $fb             // where the next byte of code goes
.const row    = $fd
.const target = $fe

* = $0810
start:
    sei
    ldx #0
    stx $d020
    stx $d021
!:  lda #$a0                    // solid characters
    sta SCREEN,x
    sta SCREEN+$100,x
    sta SCREEN+$200,x
    sta SCREEN+$2e8,x
    inx
    bne !-
    jsr generate

    lda #0
    sta phase
frame:
!:  bit $d011                   // below the screen
    bpl !-
!:  bit $d011
    bmi !-
    inc phase
    lda phase
    and #PERIOD-1
    tay                         // Y moves the whole pattern
    jsr CODE
    lda #200
!:  cmp $d012
    bne !-
finished:                       //! pal: line=200 hits>=50
                                //! picture: images/speedcode.png
    nop
    jmp frame

phase: .byte 0

generate:
    lda #<CODE
    sta dst
    lda #>CODE
    sta dst+1
    lda #<$d800
    sta target
    lda #>$d800
    sta target+1
    lda #0
    sta row
rows:
    ldx #0
cells:
    lda #$b9                    // LDA colors+n,y
    jsr emit
    ldy row
    lda columnWave,x            // n = one wave per column + one per row
    clc
    adc rowWave,y
    jsr emit
    lda #>colors
    jsr emit
    lda #$8d                    // STA $d800+i
    jsr emit
    lda target
    jsr emit
    lda target+1
    jsr emit
    inc target
    bne !+
    inc target+1
!:  inx
    cpx #40
    bne cells
    inc row
    lda row
    cmp #25
    bne rows
    lda #$60                    // RTS
emit:
    ldy #0
    sta (dst),y
    inc dst
    bne !+
    inc dst+1
!:  rts
generatorEnd:

columnWave: .fill 40, round(48 + 47*sin(toRadians(i*360/40)))
rowWave:    .fill 25, round(48 + 47*cos(toRadians(i*360/25)))

.align $100                     // n + Y stays below 256: no page is crossed
colors:
    .var ramp = List().add(6, 11, 4, 14, 3, 13, 1, 13, 3, 14, 4, 11, 6, 0, 0, 0)
    .fill 256, ramp.get(mod(floor(i/4), 16))
.print "generator bytes: " + (generatorEnd - generate)
```

## constraints
- The memory for the code MUST be RAM that nothing else uses: here `$4000-$5770`.
- `LDA` table,Y costs 1 cycle more when it crosses a page. The table starts on a page, and the largest place plus Y stays below 256.
- The generator takes several frames. Run it before the part starts, or a little in every frame.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with another wave: the picture is different, and with a copy that writes `RTS` too early.
- Time and size were measured with a CIA timer and the display off. The 6,001 bytes were read back: 1000 pairs, last target `$DBE7`, then `RTS`.

## links
- when a loop is enough: [speed.md](speed.md)
- plasma with characters: [../effects/plasma.md](../effects/plasma.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: codebase64.net, [Speedcode](https://codebase64.net/doku.php?id=base:speedcode) — CC BY-NC-SA 4.0
