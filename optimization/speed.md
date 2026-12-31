---
type: reference
domain: optimization
granularity: atomic
verified: vice
summary: "The same job in several ways, from 37,547 cycles to 4,014, with a guard against slow loops; tested."
keywords: [speed optimization, rastertime, loop unrolling, unrolled loop, screen clear, KERNAL, page crossing, errorif]
---

## lookup — fill 1000 bytes
| method | cycles | PAL frames | code |
|---|---:|---:|---|
| KERNAL `$E544` (also sets the colors) | 37,547 | 1.91 | 3 bytes |
| pointer: `STA ($FB),Y`, 1024 bytes | 11,315 | 0.58 | small |
| self-modifying: `STA $xxxx,X`, 1024 bytes | 10,291 | 0.52 | small |
| one loop, 4 stores | 6,253 | 0.32 | small |
| one loop, 25 stores | 5,203 | 0.26 | 82 bytes |
| no loop, 1000 stores | 4,014 | 0.20 | 3,003 bytes |

## lookup — copy 1000 bytes
| method | cycles | code |
|---|---:|---|
| two pointers, 1024 bytes | 16,463 | small |
| self-modifying, 1024 bytes | 14,415 | small |
| one loop, 4 bytes in each round | 11,215 | small |
| the same, but 1,024 bytes in whole pages | 10,497 | small |
| no loop | 8,012 | 6,001 bytes |

A PAL frame has 19,656 cycles. All numbers are without bad lines and sprites.

## facts
- The first step gives the most: more stores in one loop. 25 stores in a loop are only 1,189 cycles slower than no loop, with 82 bytes instead of 3,003.
- `STA` with an index is 5 cycles, without 4. That and `DEX` + `BNE` are all that unrolling removes.
- If the address is known only while the program runs, write it into the instruction: 1 cycle less for each byte filled and 2 for each byte copied. See [self-modifying-code.md](self-modifying-code.md).
- **More bytes can be faster.** The loop for 1000 bytes reads across pages, and each such `LDA` costs 1 cycle more. Four whole pages do not.
- **A loop can get slower because code above it changed.** If the branch jumps to another page, every round costs 1 cycle more. The macro `SamePage` in the program stops the assembler when that happens.

## sequence
1. Do the work once, outside the frame, if it can be a table.
2. Take KERNAL calls out of code that runs in every frame.
3. Put more work in each round of the loop.
4. Count down to 0: [advanced.md](advanced.md).
5. Unroll completely, or let a generator do it: [speedcode.md](speedcode.md).

## lookup — what the assembler does for you
| assembler | help |
|---|---|
| Kick Assembler | Removes and changes nothing: what you write is what you get. It takes the short zero-page form only when the label is defined *before* the line. `.errorif` stops on a slow loop, and macros can write unrolled code. |
| 64tass | `.page` and `.endp` stop on a page crossing. `-Wbranch-page` warns of such branches, and `-Woptimize` of code that could be shorter. |

## examples
The program measures all eleven and reaches `passed` only when every number is right:

```kickass
// The same job done in several ways. The timer counts the cycles.
BasicUpstart2(start)
//! run: cycles=6000000

.const SCREEN = $0400

* = $0860                       // a place where no loop crosses a page
start:
    sei
    lda #$0b                    // display off: no bad lines,
    sta $d011                   // but only from the next frame
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
again:
    // --- fill 1000 bytes ---
    Begin()
    jsr $e544                   // KERNAL: clear the screen
    End(37547)

    Begin()
    lda #<SCREEN                // pointer in zero page
    sta $fb
    lda #>SCREEN
    sta $fc
    ldx #4
    ldy #0
    lda #32
loop1:
    sta ($fb),y
    iny
    bne loop1
    inc $fc
    dex
    bne loop1
    SamePage(loop1)
    End(11315)

    Begin()
    lda #>SCREEN                // self-modifying: the address is in the code
    sta fill + 2
    ldx #0
    ldy #4
    lda #32
fill:
    sta SCREEN,x
    inx
    bne fill
    inc fill + 2
    dey
    bne fill
    SamePage(fill)
    End(10291)

    Begin()
    lda #32                     // four stores in one loop
    ldx #250
loop2:
    sta SCREEN-1,x
    sta SCREEN+249,x
    sta SCREEN+499,x
    sta SCREEN+749,x
    dex
    bne loop2
    SamePage(loop2)
    End(6253)

    Begin()
    lda #32                     // one store for each row
    ldx #39
loop3:
    .for (var row = 0; row < 25; row++) sta SCREEN + row*40,x
    dex
    bpl loop3
    SamePage(loop3)
    End(5203)

    Begin()
    jsr unrolled                // no loop at all
    End(4014)

    // --- copy 1000 bytes ---
    Begin()
    lda #<$4000                 // two pointers in zero page
    sta $fb
    lda #>$4000
    sta $fc
    lda #<SCREEN
    sta $fd
    lda #>SCREEN
    sta $fe
    ldx #4
    ldy #0
loop4:
    lda ($fb),y
    sta ($fd),y
    iny
    bne loop4
    inc $fc
    inc $fe
    dex
    bne loop4
    SamePage(loop4)
    End(16463)

    Begin()
    lda #>$4000                 // self-modifying: both addresses are in the code
    sta from + 2
    lda #>SCREEN
    sta to + 2
    ldx #0
    ldy #4
from:
    lda $4000,x
to:
    sta SCREEN,x
    inx
    bne from
    inc from + 2
    inc to + 2
    dey
    bne from
    SamePage(from)
    End(14415)

    Begin()
    ldx #250
loop5:
    lda $4000-1,x
    sta SCREEN-1,x
    lda $4000+249,x
    sta SCREEN+249,x
    lda $4000+499,x
    sta SCREEN+499,x
    lda $4000+749,x
    sta SCREEN+749,x
    dex
    bne loop5
    SamePage(loop5)
    End(11215)

    Begin()
    ldx #0                      // whole pages, 1024 bytes: nothing is crossed
loop6:
    lda $4000,x
    sta SCREEN,x
    lda $4100,x
    sta SCREEN+$100,x
    lda $4200,x
    sta SCREEN+$200,x
    lda $4300,x
    sta SCREEN+$300,x
    dex
    bne loop6
    SamePage(loop6)
    End(10497)

    Begin()
    jsr copy
    End(8012)
!:  bit $d011                   // report in line 0
    bpl !-
!:  bit $d011
    bmi !-
passed:                         //! pal: line=0 hits>=10
    jmp again
failed:
    inc $d020
    jmp failed

.macro SamePage(loop) {         // a taken branch to another page costs 1 cycle more
    .errorif floor(loop/256) != floor(*/256), "the loop crosses a page"
}
.macro Begin() {
    lda #$ff
    sta $dd04
    sta $dd05
    lda #$11
    sta $dd0e
}
.macro End(expected) {          // stop the timer and compare
    lda #0
    sta $dd0e
    lda $dd04
    ldx $dd05
    cmp #<($ffff - 5 - expected)
    beq !+
    jmp failed
!:  cpx #>($ffff - 5 - expected)
    beq !+
    jmp failed
!:
}

unrolled:
    lda #32
    .for (var i = 0; i < 1000; i++) sta SCREEN + i
    rts
copy:
    .for (var i = 0; i < 1000; i++) {
        lda $4000 + i
        sta SCREEN + i
    }
    rts
```

## constraints
- A number of cycles MUST be measured with the display on if the code runs over bad lines. See [../vic/timing.md](../vic/timing.md).
- To measure without bad lines, switch the display off **and wait for the next frame**. Otherwise the rest of the frame still has them: `$E544` then took 38,619 cycles.
- `$E544` SHOULD only be used where nothing moves: it takes almost two frames.

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` runs the example in x64sc and checks the stated labels.
- Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects 6,503 cycles for the loop with four stores.
- Kick Assembler: two equal `LDA #0`, two `CLC` and a `JMP` to the next line came out unchanged.
- The page guard was seen to stop the assembler with the program at `$0810`.

## links
- small tricks: [advanced.md](advanced.md)
- cycles of all opcodes: [../cpu/6502/instruction-set.md](../cpu/6502/instruction-set.md)
- a frame without bad lines: [../effects/no-bad-lines.md](../effects/no-bad-lines.md)
- interrupts without the KERNAL: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- background: codebase64.net, [Speeding up and optimising demo routines](https://codebase64.net/doku.php?id=base:speeding_up_and_optimising_demo_routines) — CC BY-NC-SA 4.0
- 64tass options: [64tass manual](https://tass64.sourceforge.net/)
