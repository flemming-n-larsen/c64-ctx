---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Copy memory, also when the areas overlap: which end to start from, and cycles."
keywords: [memory copy, block copy, overlap, memmove]
---

## facts
- When source and target overlap, the direction matters. To move data to a lower address, copy the first byte first. To a higher address, copy the last byte first. The other way destroys data that is not copied yet.
- When they do not overlap, both ways are right.
- With fixed addresses and four copies in one loop, a screen takes 11465 cycles, over half a PAL frame of 19656. That is why screens are often switched with `$D018` instead of copied.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `copydown` | X × 256 + Y bytes to a lower address | X, Y, `from`, `to` | both pointers are changed | 38 | 16520 |
| `copyup` | X × 256 + Y bytes to a higher address | X, Y, `from`, `to` | both pointers are changed | 43 | 18068 |
| `copyscreen` | 1000 bytes, fixed addresses |  |  | 31 | 11465 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

The cycles are for 1000 bytes.

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=10000000

.const from = $fb               // addresses, low byte first
.const to   = $fd

* = $0810
// Copy X:Y bytes (X = pages, Y = the rest), first byte first.
// Overlap: right when the data moves to a lower address.
copydown: {
    sty rest
    ldy #0
    cpx #0
    beq last
page:
    lda (from),y
    sta (to),y
    iny
    bne page
    inc from+1
    inc to+1
    dex
    bne page
last:
    cpy rest
    beq done
!:  lda (from),y
    sta (to),y
    iny
    cpy rest: #0
    bne !-
done:
    rts
}
copydown_end:

// The same, last byte first. Overlap: right when the data moves to a higher address.
copyup: {
    txa                         // start with the last, unfinished page
    clc
    adc from+1
    sta from+1
    txa
    clc
    adc to+1
    sta to+1
    tya
    beq next
!:  dey
    lda (from),y
    sta (to),y
    tya
    bne !-
next:
    cpx #0
    beq done
page:
    dec from+1
    dec to+1
!:  dey
    lda (from),y
    sta (to),y
    tya
    bne !-
    dex
    bne page
done:
    rts
}
copyup_end:

// Copy 1000 bytes between fixed addresses, such as a screen
.const SOURCE = $3000
.const TARGET = $3800
copyscreen: {
    ldx #250
!:  dex
    lda SOURCE,x
    sta TARGET,x
    lda SOURCE + 250,x
    sta TARGET + 250,x
    lda SOURCE + 500,x
    sta TARGET + 500,x
    lda SOURCE + 750,x
    sta TARGET + 750,x
    txa
    bne !-
    rts
}
copyscreen_end:

// ---- test: move 600 and 200 bytes by 1, 100 and 300, both ways ----
.const n = $02
.const check = $04
.const value = $06
.errorif copydown_end - copydown != 38, "size"
.errorif copyup_end - copyup != 43, "size"
.errorif copyscreen_end - copyscreen != 31, "size"
.macro Move(routine, source, target, length) {
    jsr pattern
    lda #<source
    sta from
    lda #>source
    sta from+1
    lda #<target
    sta to
    lda #>target
    sta to+1
    ldx #>length
    ldy #<length
    jsr routine
    lda #<target
    sta check
    lda #>target
    sta check+1
    lda #<source                // the pattern of this address: low byte + high byte * 7
    sta value
    lda #>source
    sta value+1
    ldx #>length
    ldy #<length
    jsr compare
}

start:
    TestInit()
    .for (var length = 200; length <= 600; length += 400) {
        .for (var i = 0; i < 3; i++) {
            .var distance = List().add(1, 100, 300).get(i)
            Move(copydown, $3000 + distance, $3000, length)
            Move(copyup, $3000, $3000 + distance, length)
        }
    }
    Move(copydown, $3000, $3400, 512)
    Move(copyup, $3000, $3400, 512)
    jsr pattern
    Timed(copyscreen)
    Cycles(11465, 11465)
    ldx #0
!:  lda SOURCE,x
    cmp TARGET,x
    Equal()
    lda SOURCE + $100,x
    cmp TARGET + $100,x
    Equal()
    lda SOURCE + $200,x
    cmp TARGET + $200,x
    Equal()
    inx
    bne !-
!:  lda SOURCE + $300,x
    cmp TARGET + $300,x
    Equal()
    inx
    cpx #1000 - $300
    bne !-
    jsr thousand
    Timed(copydown)
    Cycles(16520, 16520)
    jsr thousand
    Timed(copyup)
    Cycles(18068, 18068)
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

thousand:
    lda #0
    sta from
    sta to
    lda #>SOURCE
    sta from+1
    lda #>TARGET
    sta to+1
    ldx #>1000
    ldy #<1000
    rts

// $3000-$3fff: low byte + high byte * 7
pattern:
    ldx #>$3000
    stx check+1
    ldy #0
    sty check
!:  jsr byte
    sta (check),y
    iny
    bne !-
    inc check+1
    ldx check+1
    cpx #>$4000
    bne !-
    rts
byte:
    txa
    asl
    asl
    asl
    sec
    sbc check+1                 // high byte * 7
    sty add
    clc
    adc add: #0
    rts

compare: {                      // X:Y bytes at check against the pattern of value
    stx pages
    sty rest
loop:
    lda pages
    ora rest
    beq done
    lda value+1
    asl
    asl
    asl
    sec
    sbc value+1
    clc
    adc value
    ldy #0
    cmp (check),y
    Equal()
    inc value
    bne !+
    inc value+1
!:  inc check
    bne !+
    inc check+1
!:  lda rest
    bne !+
    dec pages
!:  dec rest
    jmp loop
done:
    rts
pages: .byte 0
rest:  .byte 0
}

#import "measure.asm"
```

## constraints
- `from` and `to` MUST be in zero page. For both routines they point to the first byte of the area.
- X = 0 and Y = 0 copies nothing.
- `copyscreen` MUST NOT be used when the areas overlap.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- 200 and 600 bytes, moved by 1, 100 and 300 bytes, and 512 bytes, with both routines. Every byte is checked. `copyscreen`: all 1000 bytes.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that copied to a higher address with `copydown`.

## links
- fill: [memory-clear.md](memory-clear.md)
- copy without loops: [../optimization/speedcode.md](../optimization/speedcode.md)
- RAM under the ROM: [bank-switch-rom-ram.md](bank-switch-rom-ram.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- The code is this repository's own.
