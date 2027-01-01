---
type: reference
domain: tasks
granularity: recipe
verified: vice
summary: "Copy the character ROM to RAM, change characters, and show them with `$D018`."
keywords: [custom charset, own characters, character ROM, font]
---

# Make your own character set
How to copy the characters from ROM to RAM, change them, draw new ones, and show them on the screen.

## facts
- A character set has 256 characters of 8 bytes each, which makes 2048 bytes. Each byte is one line of the character, with bit 7 on the left.
- Character number `n` starts at the address of the set + 8 × `n`. The number is the screen code.
- The original characters are in ROM at `$D000`. The CPU sees them there when `$01` = `$33`. The set with lower case starts at `$D800`.
- You do not have to draw bold letters. Take every line and OR it with the same line moved one dot to the right.

## lookup
| need | value |
|---|---|
| place of the set | `$D018` bits 1–3 = address in the VIC bank / `$0800` |
| set at `$3000` | bits 1–3 = 6: `$D018` = `$1C` with the screen at `$0400` |

## examples
![A line of bold text with a small balloon at each end](../images/custom-charset.png)

![The first letters enlarged](../images/custom-charset-zoom.png)

The whole program: [../examples/tasks/custom-charset.asm](../examples/tasks/custom-charset.asm)

The most important lines:

```kickass excerpt
.const CHARSET = $3000          // must be a multiple of $0800, not $1000-$1fff
// ...
// Copy the character ROM, 2048 bytes, and make every character bold on the way
    sei                         // the I/O chips are gone while the ROM is seen
    lda #$33
    sta $01
    ldx #0
copy:
    .for (var page = 0; page < 8; page++) {
        lda $d000 + page * $100,x
        lsr
        ora $d000 + page * $100,x
        sta CHARSET + page * $100,x
    }
    inx
    bne copy
    lda #$37
    sta $01
    cli

// Draw an own character: screen code 0, "@"
    ldx #7
!:  lda balloon,x
    sta CHARSET + 0 * 8,x
    dex
    bpl !-

// Use it: bits 1-3 of $d018 are the character set address / $0800
    lda $d018
    and #%11110001
    ora #(CHARSET / $0800) << 1
    sta $d018
```

## constraints
- The set MUST start at a multiple of `$0800` in the [VIC's bank](../vic/memory-and-banking.md).
- It MUST NOT be at `$1000` to `$1FFF` or `$9000` to `$9FFF`, because the VIC sees the ROM there.
- While the CPU sees the character ROM, it cannot reach the I/O chips. Use `SEI` first, and write `$37` back to `$01` before `CLI`.
- In multicolor text mode, two bits make one wide dot; see [../graphics/screen-modes.md](../graphics/screen-modes.md).

## verification
- Covers: the picture, on PAL in VICE. Real hardware has not been run.
- The picture was compared with a separate model that makes the bold letters from the character ROM: 0 wrong pixels.
- `scripts/test-vice.ps1` runs the program. `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy without the shift that makes the letters bold fails the test, as it should.

## links
- `$01`: [bank-switch-rom-ram.md](bank-switch-rom-ram.md)
- screen codes: [../charset/screen-codes.md](../charset/screen-codes.md)
- characters as graphics: [../display-modes/char-matrix.md](../display-modes/char-matrix.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
