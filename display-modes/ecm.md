---
type: reference
domain: display-modes
granularity: recipe
verified: vice
summary: "Extended Color Mode: a choice of four backgrounds for every character, with tested code."
keywords: [ECM, extended color mode, extended background, 64 characters, D022, highlight, text window]
---

## facts
- ECM is a text mode. Bits 6–7 of the screen code choose one of four background colors, and bits 0–5 the character.
- It is on when bit 6 of `$D011` is 1, and bit 5 of `$D011` and bit 4 of `$D016` are 0. The example writes `$5B` and `$C8`.
- Letter colors still come from color RAM, one per character. Pixels are as narrow as in normal text.
- Only the first 64 characters can be shown, because two bits are used for the background. A character set needs 512 bytes.
- A menu line can be highlighted by changing screen codes only, for example with `ORA #$40`.

## pictures
![The same words on blue, red, green and dark gray](../images/ecm.png)

| screen codes | bits 7–6 | background | in the example | `A` is |
|---|---|---|---|---|
| 0–63 | `00` | `$D021` | ![blue](../images/color-6.png) blue | `$01` |
| 64–127 | `01` | `$D022` | ![red](../images/color-2.png) red | `$41` |
| 128–191 | `10` | `$D023` | ![green](../images/color-5.png) green | `$81` |
| 192–255 | `11` | `$D024` | ![dark gray](../images/color-b.png) dark gray | `$C1` |

## constraints
- Reversed characters (screen codes 128–255 in normal text) are not available. The codes give other backgrounds instead.
- Together with bitmap or multicolor, ECM gives a black picture; see [../graphics/screen-modes.md](../graphics/screen-modes.md).

## examples
```kickass
// Extended color mode: the same words on four backgrounds, chosen by bits 6-7 of the screen code.
BasicUpstart2(start)
//! run: cycles=5000000

* = $0810
start:
    sei
    ldx #0
!:  lda #$20                        // clear the screen; white letters
    sta $0400,x
    sta $0500,x
    sta $0600,x
    sta $06e8,x
    lda #1
    sta $d800,x
    sta $d900,x
    sta $da00,x
    sta $dae8,x
    inx
    bne !-
    ldx #15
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
    sta $d016
wait:
    lda $d012                       // one complete picture in the new mode
    bne wait
    lda $d011
    bmi wait
!:  bit $d011
    bpl !-
!:  bit $d011
    bmi !-
shown:                          //! pal: line=0 hits>=1
                                //! image: pal=ce778c2fbadb161e
                                //! picture: images/ecm.png
    nop
    jmp *
text:
    .encoding "screencode_upper"
    .text " COMMODORE  64  "
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that uses the character ROM: 0 wrong pixels.
- The test was seen to fail on a copy with `$1B` in `$D011`, which is normal text.

## links
- a pulsing menu line and moving water: [../effects/text-animation.md](../effects/text-animation.md)
- all eight modes: [../graphics/screen-modes.md](../graphics/screen-modes.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- registers: [../io/vic-ii.md](../io/vic-ii.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
