---
type: reference
domain: effects
granularity: recipe
verified: vice
summary: "25 different rows of text with one bad line, so every line has the same cycles; tested."
keywords: [no bad lines with text, doubled text lines, repeat text row, YSCROLL trick, line 48, text and 8 sprites]
---

## facts
- Normally each text row needs a bad line, because the VIC-II reads the 40 character codes there.
- The trick: read one row, and let the VIC-II show it again and again. Each time another character set is on, so the rows look different.
- The example has 25 rows of text, **one** bad line, and 80 balloons from eight sprites over it.
- After the first row all lines have the same number of cycles: 44 with eight sprites. On a normal bad line with eight sprites there is 1.

## pictures
| one moment | later |
|---|---|
| ![Eight columns of ten colored balloons over 25 rows of text](../images/text-no-bad-lines-1.png) | ![The columns have moved sideways](../images/text-no-bad-lines-2.png) |

The balloons are on every line. The text has ![light gray](../images/color-f.png) light gray light gray letters.

## sequence
1. Fill the first screen row with the codes 0, 1, 2 … 39.
2. Copy the letters of text row 1 into the first 40 characters of set 0, those of row 2 into set 1, and so on.
3. Let line 51 be a normal bad line.
4. On the last line of each text row, set YSCROLL to that line modulo 8 **in cycle 55**. It becomes a bad line, but too late to read characters. The display goes on, and the row counter starts at 0 again.
5. On the next line, write `$D018` for the next character set before cycle 16.
6. Then set YSCROLL to another value, so the next last line is not a bad line too early.

| line modulo 8 | YSCROLL written in cycle 55 | why |
|---:|---:|---|
| 2, last line of a row | 2 | the row is shown again |
| all other lines | 3 | no real bad line |

## lookup — ways to avoid bad lines
| way | text | side effect |
|---|:---:|---|
| display off in line 48: [no-bad-lines.md](no-bad-lines.md) | no | no bad lines in the whole frame |
| move YSCROLL before each bad line: [fld.md](fld.md) | later | the text moves down |
| this page | yes | each row costs a character set |

## constraints
- **One character set for each row**, of which 40 characters are used: 320 bytes of 2 KB. A VIC bank has eight sets, so the example repeats after eight rows. For more rows, change the bank too. The gaps can hold sprites, the screen, or code.
- **The same colors in every row:** color RAM is read together with the character codes, so only on the one bad line.
- **The text cannot be written as usual.** To change a letter, copy its 8 bytes.
- **Not together with open side borders.** Step 4 needs a write in cycles 54–57 and the side border one in cycle 56. Two writes are at least four cycles apart. For text and open sides see [../sprites/open-sides-over-text.md](../sprites/open-sides-over-text.md).
- **The CPU follows the beam** from line 34 to 256. In the example there are 38 cycles per line to use, in fixed portions.
- If a line gets one cycle too few or too many, real bad lines come back and the picture falls apart. Of the delays 880–885 only 883 and 884 gave a right picture.
- The timing is for PAL and eight sprites.

## examples
The whole program: [../examples/effects/text-without-bad-lines.asm](../examples/effects/text-without-bad-lines.asm)

The most important lines:

```kickass excerpt
.const LINE   = 34                      // irq1; stable point two lines later
.const DELAY  = 883                     // to line 53
.const SPRY   = 45                      // first sprite row: lines 46-66
.const SCREEN = $4400                   // VIC bank 1, inside the unused part of set 0
.const IMAGE  = $4180
// ...
stable:
    wait(DELAY)
lines:
    .for (var line = 53; line <= 250; line++) {
        .var row = floor((line - 51)/8)
        .var r = mod(line - SPRY - 1, 21)
        .var next = floor((line - SPRY - 1)/21) + 1
        .var n = 38
        .if (mod(line, 8) == 3) {       // first line of a text row: the next character set
            stx $d018                   // in cycle 14, before the first character is drawn
            .eval n -= 4
        }
        .if (mod(line, 8) == 2 && row < 24) {
            ldx #setval(row + 1)
            .eval n -= 2
        }
        .var job = 4                    // sprite line for the new Y
        .if (mod(line - r + job, 8) == 2) .eval job = 6
        .if (mod(line - r + job, 8) == 3) .eval job = 5
        .if (next == 1) .eval job = 9   // the program starts in line 53
        .if (r == job && next < 10) {
            ldy #SPRY + next*21
            .for (var c = 0; c < 8; c++) sty $d001 + c*2
            .eval n -= 34
        }
        wait(n)
        // The last line of a text row becomes a bad line in cycle 55. That is too late to read
        // characters, but in time to keep the display going.
        lda #(mod(line, 8) == 2 && row < 24 ? $1a : $1b)
        sta $d011
    }
```

## verification
- Covers: PAL in VICE. NTSC and real hardware have not been run.
- `scripts/test-vice.ps1` runs the example, and `image:` locks the picture. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The picture was compared with a separate model that uses the character ROM: 0 wrong pixels at 6 moments. The test does not repeat this, because the picture moves.
- The test was seen to fail on a copy with `DELAY` = 885.

## links
- bad lines: [../concepts/vic-bad-lines.md](../concepts/vic-bad-lines.md)
- a giant object over normal text: [../sprites/giant-object.md](../sprites/giant-object.md)
- own characters: [../tasks/custom-charset.md](../tasks/custom-charset.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page. The code is this repository's own.
- the rule: Christian Bauer, [The MOS 6567/6569 video controller (VIC-II)](https://pc.sux.org/files/vic-article_html_engl_vic_article_1.pdf), section 3.14.5, "Doubled text lines"
- the balloon: [Commodore 64 User's Guide, chapter 6](https://www.commodore.ca/manuals/c64_users_guide/c64-users_guide-06-sprite_graphics.pdf), program "Up, up, and away!", lines 200–240
