---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Extended Color Mode: a choice of four backgrounds for every character, with tested code."
keywords: [ECM, extended color mode, extended background, 64 characters, D022, highlight, text window]
---

# Extended color mode: text with four backgrounds
In this text mode every character can have one of four background colors. The price is that only 64 different characters are left. Use it, for example, to highlight a menu line by changing nothing but its screen codes.

## facts
- ECM is a text mode. Bits 6–7 of the screen code choose one of four background colors, and bits 0–5 choose the character.
- To switch it on, set bit 6 of `$D011` to 1, and bit 5 of `$D011` and bit 4 of `$D016` to 0. The example writes `$5B` and `$C8`.
- The letter colors still come from color RAM, one per character. Pixels are as narrow as in normal text.
- Only the first 64 characters can be shown, because two bits of the screen code choose the background. A character set needs 512 bytes.
- You can highlight a menu line by changing only its screen codes, for example with `ORA #$40`.

## pictures
![The same words on blue, red, green and dark gray](../images/ecm.png)

| screen codes | bits 7–6 | background | in the example | `A` is |
|---|---|---|---|---|
| 0–63 | `00` | `$D021` | ![blue](../images/color-6.png) blue | `$01` |
| 64–127 | `01` | `$D022` | ![red](../images/color-2.png) red | `$41` |
| 128–191 | `10` | `$D023` | ![green](../images/color-5.png) green | `$81` |
| 192–255 | `11` | `$D024` | ![dark gray](../images/color-b.png) dark gray | `$C1` |

## constraints
- Reversed characters (screen codes 128–255 in normal text) are not available. Those codes choose other backgrounds instead.
- Together with bitmap or multicolor mode, ECM gives a black picture; see [../graphics/screen-modes.md](../graphics/screen-modes.md).

## examples
The whole program: [../examples/display-modes/ecm.asm](../examples/display-modes/ecm.asm)

The most important lines:

```kickass excerpt
copy:
    lda text,x
    sta $0400 + 5*40 + 12,x         // codes 0-63: background $d021
    ora #%01000000
    sta $0400 + 9*40 + 12,x         // codes 64-127: $d022
    eor #%11000000
    sta $0400 + 13*40 + 12,x        // codes 128-191: $d023
    ora #%11000000
    sta $0400 + 17*40 + 12,x        // codes 192-255: $d024
    dex
    bpl copy
    lda #6
    sta $d021
    lda #2
    sta $d022
    lda #5
    sta $d023
    lda #11
    sta $d024
    lda #0
    sta $d020
    lda #$5b                        // ECM on, bitmap off
    sta $d011
    lda #$c8                        // multicolor off
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that uses the character ROM: 0 wrong pixels.
- A copy with `$1B` in `$D011`, which is normal text, fails the test, as it should.

## links
- a pulsing menu line and moving water: [../effects/text-animation.md](../effects/text-animation.md)
- all eight modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
