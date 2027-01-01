---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "Water, fire and a pulsing menu line with two writes per frame: $D018 and $D022."
keywords: [character animation, charset animation, pulsing text, D018, ECM, water, menu]
---

## facts
- All characters with the same code change together when their shape changes. So a whole lake moves without one write to the screen.
- With several character sets in memory, one write to `$D018` changes all shapes at once. Characters that should stand still are the same in all sets.
- In extended color mode, one write to `$D022` changes the background of every character with a code from 64 to 127. That makes a chosen line in a menu pulse. To choose another line, change its codes with `ORA #$40`.
- The interrupt is finished one line later. Writing the same 200 characters of water again would take at least 800 cycles.

## lookup
| what | how | in the example |
|---|---|---|
| water | 4 shapes that move 2 pixels each | a new set every 8 frames |
| fire | 4 shapes drawn by hand | the same sets |
| menu line | 16 colors in a table, from dark to light and back | a new color every 4 frames |

| memory | holds |
|---|---|
| `$2000`, `$2800`, `$3000`, `$3800` | the four sets, 512 bytes each in extended color mode |

## pictures
| one moment | 16 frames later |
|---|---|
| ![A menu with a colored line, two torches and a lake below](../images/text-animation-1.png) | ![The same with other flames, moved waves and another color on the line](../images/text-animation-2.png) |

## examples
The program is complete.

```kickass
// Text that moves without being redrawn: a pulsing line with $D022, water and fire with $D018.
BasicUpstart2(start)
//! run: cycles=8000000

.const SETS  = $2000                    // four character sets, 2048 bytes apart
.const WATER = 27                       // characters 27 to 29 get new shapes
.const FLAME = 28
.const STICK = 29
.const count = $fb

* = $0810
start:
    sei
    lda #$33                            // character ROM instead of I/O
    sta $01
    ldx #0
!:  .for (var s = 0; s < 4; s++) {      // ECM has 64 characters: 512 bytes of each set
        lda $d000,x
        sta SETS + s*$800,x
        lda $d100,x
        sta SETS + s*$800 + $100,x
    }
    inx
    bne !-
    lda #$37
    sta $01
    ldx #23                             // the three new characters, different in each set
!:  .for (var s = 0; s < 4; s++) {
        lda shapes + s*24,x
        sta SETS + s*$800 + WATER*8,x
    }
    dex
    bpl !-
    ldx #0
!:  .for (var p = 0; p < 4; p++) {
        lda screen + p*250,x
        sta $0400 + p*250,x
        lda colors + p*250,x
        sta $d800 + p*250,x
    }
    inx
    cpx #250
    bne !-
    stx count
    lda #0
    sta $d020
    sta $d021
    lda #$5b                            // extended color mode
    sta $d011
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #<irq
    sta $0314
    lda #>irq
    sta $0315
    lda #251
    sta $d012
    lda #1
    sta $d01a
    asl $d019
    cli
    jmp *

irq:                                    //! pal: line=251 hits>=100
                                        //! picture: images/text-animation-1.png cycles=8000000
                                        //! picture: images/text-animation-2.png cycles=8320000
    asl $d019
    inc count
    lda count
    lsr
    lsr
    and #15
    tax
    lda pulse,x                         // the background of codes 64-127
    sta $d022
    lda count
    lsr
    lsr
    lsr
    and #3
    tax
    lda sets,x                          // the next character set every 8 frames
    sta $d018
done:                                   //! pal: line=252 hits>=100
    jmp $ea81

pulse: .byte 11, 11, 4, 4, 14, 14, 3, 3, 3, 3, 14, 14, 4, 4, 11, 11
sets:  .fill 4, $10 | (SETS / $400 + i * 2)

shapes:
.for (var s = 0; s < 4; s++) {
    .for (var y = 0; y < 8; y++) {      // water: two waves that move to the left
        .var b = 0
        .for (var x = 0; x < 8; x++) {
            .var top = 2 + round(1.4 * sin(toRadians((x + s * 2) * 45)))
            .eval b = b * 2 + (y >= top && (y < top + 2 || mod(x + s * 2 + y * 3, 4) != 0) ? 1 : 0)
        }
        .byte b
    }
    .var flames = List().add(            // one flame for each set
        List().add($08, $08, $1c, $2c, $3e, $36, $3e, $1c),
        List().add($10, $18, $18, $3c, $34, $7e, $3e, $1c),
        List().add($04, $10, $1c, $3c, $3e, $36, $3c, $1c),
        List().add($10, $08, $1c, $38, $3e, $3e, $36, $1c))
    .fill 8, flames.get(s).get(i)
    .fill 8, i < 7 ? $18 : $3c          // the stick is the same in all sets
}

.const lines = Hashtable().put(6, "THE LAKE", 10, "  START A NEW GAME  ", 12, "  LOAD A GAME       ", 14, "  TURN MUSIC OFF    ")
.function code(r, c) {                   // what stands in row r, column c
    .if (r > 19) .return WATER
    .if ((r == 8 || r == 9) && (c == 5 || c == 34)) .return r == 8 ? FLAME : STICK
    .if (!lines.containsKey(r)) .return 32
    .var line = lines.get(r)
    .var x = c - floor((40 - line.size()) / 2)
    .if (x < 0 || x >= line.size()) .return 32
    .var letters = " ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    .for (var k = 1; k < 27; k++) .if (line.charAt(x) == letters.charAt(k)) .return k + (r == 10 ? 64 : 0)
    .return 32 + (r == 10 ? 64 : 0)     // codes 64-127 have the background of $D022
}
screen: .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte code(r, c)
colors: .for (var r = 0; r < 25; r++) .for (var c = 0; c < 40; c++) .byte r > 19 ? (r == 20 ? 14 : 6) : (c == 5 || c == 34 ? (r == 8 ? 7 : 9) : 1)
```

## constraints
- A whole set is 2048 bytes, and four of them are half a VIC bank. In extended color mode only the first 512 bytes are used, and the 1536 bytes after them are free for other things.
- Extended color mode has only 64 characters, and here 3 of them are water, flame and stick.
- The writes MUST come while no text is drawn. Line 251 is the first one below it.
- To change only a few characters, rewriting their bytes saves memory: 8 bytes for each.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The lines where the interrupt starts and ends are checked. The two pictures were looked at.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that starts one line later.

## links
- the mode with four backgrounds: [../display-modes/ecm.md](../display-modes/ecm.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)
- stars that move inside characters: [starfield.md](starfield.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- The code is this repository's own.
