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
The whole program: [../examples/effects/text-animation.asm](../examples/effects/text-animation.asm)

The most important lines:

```kickass excerpt
.const SETS  = $2000                    // four character sets, 2048 bytes apart
.const WATER = 27                       // characters 27 to 29 get new shapes
.const FLAME = 28
.const STICK = 29
.const count = $fb
// ...
irq:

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
done:
    jmp $ea81

pulse: .byte 11, 11, 4, 4, 14, 14, 3, 3, 3, 3, 14, 14, 4, 4, 11, 11
sets:  .fill 4, $10 | (SETS / $400 + i * 2)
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
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
