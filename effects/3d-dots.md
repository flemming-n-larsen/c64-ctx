---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "144 dots that fly towards you, 50 pictures per second: one piece of code for each dot."
keywords: [3D dots, 3D starfield, dot field, perspective, generated code, plot]
---

# Dots that fly towards you
144 dots come out of the middle of the screen and spread towards the edges, as if they fly towards you. The page shows how to get 50 pictures per second by giving each dot its own piece of code.

## facts
- Each dot has a fixed place to the side and up or down. Only its distance changes. All dots share one counter for the distance, but each starts at a different value.
- Near things look larger, so the place on the screen is the place in the room × size. A table gives the size for each of 256 distances, so the program never has to divide.
- The multiplication takes two table reads: a × s / 64 = `quarter[s+a] - quarter[s-a]`, with `quarter[n]` = n² / 256. Here a is the place of the dot and s is the size.
- The place a is known when the program is assembled, so it is part of the address in the instruction. Y holds s. The multiplication then takes 10 cycles.
- Every dot has its own piece of code, so there is no loop and no table of dots. One dot takes about 70 cycles.
- Each dot remembers where it was drawn. Its address is written into the `STA` that removes the dot in the next frame.
- The program draws while the beam is outside the window with the dots, so one window is enough.

## lookup
| event | raster line (PAL) |
|---|---:|
| drawing starts, just below the window | 212 |
| finished | 55–64 in the next frame |
| first line of the window | 83 |

| part | bytes |
|---|---:|
| code for 144 dots | about 8000 |
| tables | about 1800 |
| window of 128 × 128 pixels | 2048 |

## pictures
| one moment | 10 frames later |
|---|---|
| ![White dots, dense in the middle and spread out at the edges](../images/3d-dots-1.png) | ![The dots have moved outwards](../images/3d-dots-2.png) |

## examples
The whole program: [../examples/effects/3d-dots.asm](../examples/effects/3d-dots.asm)

The most important lines:

```kickass excerpt
.const DOTS   = 144
.const SPEED  = 2
.const WINDOW = $3800                   // 16 columns of 128 lines, as characters
.const ptr  = $fb                       // the low byte is always 0
.const time = $fd

.const olds = List()                    // where the address of each old dot is

.const place = List()                   // x and y from -127 to 127, not in the middle
// ...
// ---- one piece of code for each dot, with its place written into the instructions ----
// quarter[n] = n * n / 256, so quarter[s+x] - quarter[s-x] = s * x / 64
dots:
    lda #0                              // remove the old dots
    .for (var i = 0; i < DOTS; i++) {
old:    sta WINDOW
        .eval olds.add(old)
    }
    .for (var i = 0; i < DOTS; i++) {
        .var x = place.get(i*2)
        .var y = place.get(i*2 + 1)
        ldx time
        ldy size + mod(i * 101, 256),x  // how large everything is at this distance
        lda quarter64 + x,y
        sec
        sbc quarter - x,y
        tax                             // X = column on the screen, 64 is the middle
        bmi skip                        // outside
        lda quarter64 + y,y
        sec
        sbc quarter - y,y
        bmi skip                        // A = line on the screen
        ora column_low,x
        sta olds.get(i) + 1
        tay
        lda column_high,x
        sta olds.get(i) + 2
        sta ptr + 1
        lda (ptr),y
        ora bit,x
        sta (ptr),y
skip:
    }
    jmp ready
```

## constraints
- Place × size / 64 MUST stay between −192 and 191. Then one byte is enough to tell whether a dot is inside the window: 0 to 127 is inside. In this example the places go to ±127 and the size to 96.
- The program skips a dot that is outside. The dot comes back when its distance starts again at 255.
- The program is large because the assembler writes the code for every dot. To load faster, let a small loop write it when the program starts.
- Dots near the middle hardly move, so the example leaves them out.

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- The picture was compared with a separate model of the 144 dots: 0 wrong pixels in 3 moments. The test does not repeat this, because the picture changes every frame.
- `scripts/test-vice.ps1` runs the program. It checks the lines and cycles in the comments. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that starts two lines later fails the test, as it should.

## links
- turn the dots and draw lines between them: [../algorithms/3d-math.md](../algorithms/3d-math.md)
- stars without depth: [starfield.md](starfield.md), [sprite-stars.md](sprite-stars.md)
- how the multiplication works: [../math/multiply.md](../math/multiply.md)
- code written for each object: [../optimization/speedcode.md](../optimization/speedcode.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- The code is this repository's own.
