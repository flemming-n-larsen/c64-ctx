---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Fill any number of bytes, or a whole screen, with one value; bytes and cycles."
keywords: [memory clear, fill memory, clear screen, zero fill]
---

# Clear or fill memory
Two routines that fill memory with one value: one for any number of bytes, and a faster one for a whole screen.

## facts
- If you know the area when you write the program, use `STA address,X` with several stores in one loop. This is the fastest way: it fills a whole screen in 6251 cycles, about 6 cycles per byte.
- If the address and length are only known when the program runs, use `STA (pointer),Y`. It takes about 11 cycles per byte.
- A loop that counts X down from 250 and stores four times fills exactly 1000 bytes. Filling 1024 bytes would overwrite the sprite pointers at `$07F8` to `$07FF`.

## lookup
| routine | does | in | out | bytes | cycles |
|---|---|---|---|---:|---:|
| `fill` | X × 256 + Y bytes | A = value, X, Y, `ptr` | `ptr` is changed | 29 | 2839 |
| `screen` | 1000 bytes at `$0400` | A = value | X = 0 | 18 | 6251 |

Bytes include `RTS`. Cycles do not include `JSR` and `RTS`, which take 12 together, and there are no bad lines.

| area | routine | cycles |
|---|---|---:|
| 256 bytes | `fill` | 2839 |
| 1000 bytes | `fill` | 11039 |
| 1000 bytes | `screen` | 6251 |

## examples
The whole program: [../examples/tasks/memory-clear.asm](../examples/tasks/memory-clear.asm)

The most important lines:

```kickass excerpt
.const ptr = $fb                // address, low byte first
// ...
// Fill X:Y bytes (X = pages, Y = the rest) from ptr with A
fill: {
    sty rest
    ldy #0
    cpx #0
    beq last
page:
    sta (ptr),y
    iny
    bne page
    inc ptr+1
    dex
    bne page
last:
    ldy rest: #0
    beq done
!:  dey
    sta (ptr),y
    bne !-                      // STA does not change the flags from DEY
done:
    rts
}
fill_end:

// Fill the 1000 characters of a screen with A
screen: {
    ldx #250
!:  dex
    sta $0400,x
    sta $0400 + 250,x
    sta $0400 + 500,x
    sta $0400 + 750,x
    bne !-
    rts
}
screen_end:
```

## constraints
- `ptr` MUST be in zero page.
- `fill` can fill 0 to 65535 bytes. With X = 0 and Y = 0 it fills nothing.
- Even `screen` takes about a third of a PAL frame. Do it while the screen is off, or below the picture.

## verification
- Covers: the results and cycles of every routine on the page, in VICE. Real hardware has not been run.
- `fill` was tested with 256 lengths from 0 to 1020 bytes, with a check of the bytes before and after. For `screen`, the program checks all 1000 bytes, and that the 24 after them are kept.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that filled 249 bytes in each part fails the test, as it should.

## links
- copy: [memory-move.md](memory-move.md)
- faster still: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example of this page.
- The code is this repository's own.
