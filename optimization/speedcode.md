---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "A 91-byte generator writes 6,001 bytes of fast code that moves 1000 colors per frame; tested."
keywords: [speedcode, code generator, runtime code generation, unrolled code, color plasma, page crossing]
---

# Let a program write fast code
Speedcode is a loop written out in full, so it runs fast but takes a lot of memory. The page shows a 91-byte program that writes 6,001 bytes of such code, and uses it to give 1000 cells a new color in every frame.

## facts
- Speedcode is a loop written out, with only the useful instructions left.
- It is large and regular, so a small program can write it when the part of the demo starts. It then takes no room in the file.
- The code can have a different address or number in every place. This replaces calculations that the frame would otherwise need.
- One register can still move everything. Here the instructions add Y to all 1000 table addresses.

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
The whole program: [../examples/optimization/speedcode.asm](../examples/optimization/speedcode.asm)

The most important lines:

```kickass excerpt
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
```

## constraints
- The memory for the code MUST be RAM that nothing else uses: here `$4000-$5770`.
- `LDA` table,Y costs 1 cycle more when it crosses a page. The table starts on a page, and the largest place plus Y stays below 256.
- The generator takes several frames. Run it before the part starts, or a little in every frame.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test fails, as it should, on a copy with another wave, because the picture is different. It also fails on a copy that writes `RTS` too early.
- Time and size were measured with a CIA timer and the display off. The 6,001 bytes were read back: 1000 pairs, last target `$DBE7`, then `RTS`.

## links
- when a loop is enough: [speed.md](speed.md)
- plasma with characters: [../effects/plasma.md](../effects/plasma.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- background: codebase64.net, [Speedcode](https://codebase64.net/doku.php?id=base:speedcode), by Cruzer — CC BY-NC-SA 4.0
