---
type: reference
domain: charset
granularity: code-space
verified: source
summary: "The PETSCII encoding used by CHROUT and GETIN; not the screen-code encoding."
keywords: [PETSCII, character encoding, printable range, code space]
---

# PETSCII
PETSCII is the set of codes that you print with and that the keyboard gives you. Look up a code here, or convert it to the screen code that you need for writing straight to screen memory.

## facts
- The KERNAL uses PETSCII for output with `CHROUT` (`$FFD2`) and for input with `CHRIN`/`GETIN` (`$FFCF`/`$FFE4`). Screen RAM does NOT use it: it holds [screen codes](screen-codes.md).
- There are two character sets, and a program can switch between them by printing `$0E` (lower/upper) or `$8E` (upper/graphics). The same letter code shows a different character in each set.
- Codes `$00-$1F` and `$80-$9F` are control codes. `$20-$7F` and `$A0-$FF` are printable.
- Codes `$60-$7F` print the same as `$C0-$DF`, and `$E0-$FE` the same as `$A0-$BE`. No key gives a code in `$60-$7F` or `$E0-$FE`.
- To convert a printable PETSCII code to a screen code: `$40-$5F` → subtract `$40`; `$60-$7F` → subtract `$20`; `$20-$3F` → unchanged; `$A0-$BF` → subtract `$40`; `$C0-$FE` → subtract `$80`; `$FF` → `$5E`.

## lookup — control codes `$00-$1F`
| code | name | use |
|---:|---|---|
| `$03` | `STOP` | RUN/STOP key signal. |
| `$05` | `COL_WHITE` | ![white](../images/color-1.png) Set output color white. |
| `$08` | `DIS_CASE_SWITCH` | Lock the character set against SHIFT + C=. |
| `$09` | `ENA_CASE_SWITCH` | Allow SHIFT + C= to switch the character set. |
| `$0D` | `RETURN` | Carriage return / end of input. |
| `$0E` | `LOWER_CASE` | Switch to lower/upper character set. |
| `$11` | `CRSR_DOWN` | Cursor down. |
| `$12` | `RVS_ON` | Reverse video on. |
| `$13` | `CRSR_HOME` | Home cursor. |
| `$14` | `DEL` | Delete left of cursor. |
| `$1C` | `COL_RED` | ![red](../images/color-2.png) Set output color red. |
| `$1D` | `CRSR_RIGHT` | Cursor right. |
| `$1E` | `COL_GREEN` | ![green](../images/color-5.png) Set output color green. |
| `$1F` | `COL_BLUE` | ![blue](../images/color-6.png) Set output color blue. |

## lookup — printable `$20-$7F`
| code(s) | name | notes |
|---:|---|---|
| `$20` | `SPACE` | Same byte in both case modes. |
| `$21-$2F` | `!` `"` `#` `$` `%` `&` `'` `(` `)` `*` `+` `,` `-` `.` `/` | ASCII-compatible punctuation. |
| `$30-$39` | `0`-`9` | ASCII-compatible digits. |
| `$3A-$3F` | `:` `;` `<` `=` `>` `?` | ASCII-compatible punctuation. |
| `$40` | `@` | Commercial at. |
| `$41-$5A` | `A`-`Z` in upper/graphics mode; `a`-`z` in lower/upper mode | Letter codes follow case mode. |
| `$5B` | `[` | Left square bracket. |
| `$5C` | `£` | C64 pound sign (NOT ASCII backslash). |
| `$5D` | `]` | Right square bracket. |
| `$5E` | `↑` | Upwards arrow. |
| `$5F` | `←` | Leftwards arrow. |
| `$60-$7F` | graphics block | Aliases for `$C0-$DF` on output; no key produces them. |

## lookup — control codes `$80-$9F`
| code | name | use |
|---:|---|---|
| `$81` | `COL_ORANGE` | ![orange](../images/color-8.png) Set output color orange. |
| `$83` | `RUN` | SHIFT + RUN/STOP key. |
| `$85-$8C` | `KEY_F1`-`KEY_F8` | Function-key input codes (F1, F3, F5, F7 are unshifted; F2, F4, F6, F8 are shifted). |
| `$8D` | `SHIFT_RETURN` | Start of the next line. |
| `$8E` | `UPPER_CASE` | Switch to upper/graphics character set. |
| `$90` | `COL_BLACK` | ![black](../images/color-0.png) Set output color black. |
| `$91` | `CRSR_UP` | Cursor up. |
| `$92` | `RVS_OFF` | Reverse video off. |
| `$93` | `CLEAR` | Clear screen. |
| `$94` | `INST` | Insert blank (SHIFT + INST/DEL). |
| `$95` | `COL_BROWN` | ![brown](../images/color-9.png) Set output color brown. |
| `$96` | `COL_LIGHT_RED` | ![light red](../images/color-a.png) Set output color light red. |
| `$97` | `COL_DARK_GRAY` | ![dark gray](../images/color-b.png) Set output color dark grey. |
| `$98` | `COL_MEDIUM_GRAY` | ![medium gray](../images/color-c.png) Set output color medium grey. |
| `$99` | `COL_LIGHT_GREEN` | ![light green](../images/color-d.png) Set output color light green. |
| `$9A` | `COL_LIGHT_BLUE` | ![light blue](../images/color-e.png) Set output color light blue. |
| `$9B` | `COL_LIGHT_GRAY` | ![light gray](../images/color-f.png) Set output color light grey. |
| `$9C` | `COL_PURPLE` | ![purple](../images/color-4.png) Set output color purple. |
| `$9D` | `CRSR_LEFT` | Cursor left. |
| `$9E` | `COL_YELLOW` | ![yellow](../images/color-7.png) Set output color yellow. |
| `$9F` | `COL_CYAN` | ![cyan](../images/color-3.png) Set output color cyan. |

## lookup — printable `$A0-$FF`
| code(s) | name | notes |
|---:|---|---|
| `$A0` | `SHIFT_SPACE` | Same glyph as `$20` but distinct byte. |
| `$A1-$BF` | CBM graphics block | Lines, blocks, corners; see [chargen-primary.md](chargen-primary.md). |
| `$C0-$DF` | graphics / letter variants | In upper/graphics mode: graphics, including the card suits. In lower/upper mode: uppercase letters. |
| `$DE` | `π` | PI symbol (also reachable as `$FF`). |
| `$E0-$FE` | graphics block | Aliases of `$A0-$BE` on output; no key produces them. |
| `$FF` | `π` | Alias for `$DE`. |

## constraints
- You MUST NOT write PETSCII bytes directly into screen RAM (`$0400-$07E7`). Use screen codes, or call `CHROUT`.
- Examples that print with KERNAL `CHROUT` SHOULD use the PETSCII names from this page.
- For questions about glyphs (the shapes of the characters) or Unicode, you SHOULD look in [screen-codes.md](screen-codes.md) and [chargen-primary.md](chargen-primary.md).
- You MUST NOT assume that a PETSCII letter looks the same in both character sets. The set is selected by printing `$0E`/`$8E`, or by `$D018`.

## verification
- `scripts/test-sources.ps1` compares the names of all listed control codes with mist64/c64ref at commit `d9e288a9`.
- The conversion to screen codes was measured in VICE 3.11. Every code in `$20-$7F` and `$A0-$FF` was printed with `CHROUT`, and the byte was read back from `$0400`. All 192 agreed. This was a one-off run that the script does not repeat.
- That no key produces `$60-$7F` or `$E0-$FE` was read from the decode tables in [keyboard-matrix.md](keyboard-matrix.md).

## links

- screen codes: [screen-codes.md](screen-codes.md)
- keyboard matrix: [keyboard-matrix.md](keyboard-matrix.md)
- KERNAL screen I/O: [../kernal/keyboard-screen.md](../kernal/keyboard-screen.md)
- colors: [../colors/palette.md](../colors/palette.md)

## sources

- charset index: [README.md](README.md)
- control codes: [control-codes.md](control-codes.md)
- primary chargen: [chargen-primary.md](chargen-primary.md)
- c64ref: [charset/control_codes_c64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/control_codes_c64.txt)
- c64ref: [charset/keyboard_c64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/keyboard_c64.txt)
- c64ref: [charset/generate.py](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/generate.py)
- What each control code does was measured in VICE 3.11 x64sc; see [control-codes.md](control-codes.md).
- That `$20` and `$A0` look the same, and where the card suits are, was read from the glyph bytes and names in [chargen-primary.md](chargen-primary.md).
