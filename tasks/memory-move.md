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
The whole program: [../examples/tasks/memory-move.asm](../examples/tasks/memory-move.asm)

The most important lines:

```kickass excerpt
.const from = $fb               // addresses, low byte first
.const to   = $fd
// ...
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
