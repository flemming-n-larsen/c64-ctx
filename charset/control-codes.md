---
type: reference
domain: charset
granularity: lookup
verified: source
summary: "What each PETSCII control code does when printed, and which keys produce it."
keywords: [control codes, cursor control, color codes, reverse mode, editor state]
---

# Control codes
Some PETSCII codes do not print a character. They move the cursor, change the text color or clear the screen. Look up here what each one does and which keys produce it.

## facts
- Control codes are the PETSCII bytes `$00-$1F` and `$80-$9F`. Printing one with `CHROUT` (`$FFD2`) changes the state of the screen editor instead of showing a character.
- The same bytes can also come from the keyboard through `GETIN`. The last column shows the keys that produce them.
- A color code changes `$0286`, the color of the characters you print afterwards. Characters already on the screen keep their color.
- Codes in the two ranges that are not in the table changed nothing when printed.
- All of this was measured outside quote mode, with no inserts pending.

## lookup
| code | name | effect of printing it | keys |
|---:|---|---|---|
| `$03` | `STOP` | none | `RUN/STOP`, `CTRL+C` |
| `$05` | `COL_WHITE` | ![white](../images/color-1.png) text color white (`$0286` = 1) | `CTRL+E`, `CTRL+2` |
| `$08` | `DIS_CASE_SWITCH` | locks SHIFT+C= switching (`$0291` = `$80`) | `CTRL+H` |
| `$09` | `ENA_CASE_SWITCH` | unlocks SHIFT+C= switching (`$0291` = 0) | `CTRL+I` |
| `$0D` | `RETURN` | column 0 of the next line | `RETURN`, `CTRL+M` |
| `$0E` | `LOWER_CASE` | lower/upper set (`$D018` bit 1 = 1) | `CTRL+N` |
| `$11` | `CRSR_DOWN` | cursor down | `CRSR ↕`, `CTRL+Q` |
| `$12` | `RVS_ON` | reverse on (`$C7` = `$12`) | `CTRL+R`, `CTRL+9` |
| `$13` | `CRSR_HOME` | cursor to row 0, column 0 | `HOME`, `CTRL+S` |
| `$14` | `DEL` | deletes the character left of the cursor | `INST/DEL`, `CTRL+T` |
| `$1C` | `COL_RED` | ![red](../images/color-2.png) text color red (`$0286` = 2) | `CTRL+3`, `CTRL+£` |
| `$1D` | `CRSR_RIGHT` | cursor right | `CRSR ↔`, `CTRL+;` |
| `$1E` | `COL_GREEN` | ![green](../images/color-5.png) text color green (`$0286` = 5) | `CTRL+6`, `CTRL+↑` |
| `$1F` | `COL_BLUE` | ![blue](../images/color-6.png) text color blue (`$0286` = 6) | `CTRL+7`, `CTRL+=` |
| `$81` | `COL_ORANGE` | ![orange](../images/color-8.png) text color orange (`$0286` = 8) | `C=+1` |
| `$83` | `RUN` | none | `SHIFT+RUN/STOP` |
| `$85` | `KEY_F1` | none | `F1` |
| `$86` | `KEY_F3` | none | `F3` |
| `$87` | `KEY_F5` | none | `F5` |
| `$88` | `KEY_F7` | none | `F7` |
| `$89` | `KEY_F2` | none | `SHIFT+F1` |
| `$8A` | `KEY_F4` | none | `SHIFT+F3` |
| `$8B` | `KEY_F6` | none | `SHIFT+F5` |
| `$8C` | `KEY_F8` | none | `SHIFT+F7` |
| `$8D` | `SHIFT_RETURN` | column 0 of the next line | `SHIFT+RETURN` |
| `$8E` | `UPPER_CASE` | upper/graphics set (`$D018` bit 1 = 0) | — |
| `$90` | `COL_BLACK` | ![black](../images/color-0.png) text color black (`$0286` = 0) | `CTRL+1` |
| `$91` | `CRSR_UP` | cursor up | `SHIFT+CRSR ↕` |
| `$92` | `RVS_OFF` | reverse off (`$C7` = 0) | `CTRL+0` |
| `$93` | `CLEAR` | clears the screen, cursor to row 0, column 0 | `SHIFT+HOME` |
| `$94` | `INST` | inserts a space at the cursor | `SHIFT+INST/DEL` |
| `$95` | `COL_BROWN` | ![brown](../images/color-9.png) text color brown (`$0286` = 9) | `C=+2` |
| `$96` | `COL_LIGHT_RED` | ![light red](../images/color-a.png) text color light red (`$0286` = 10) | `C=+3` |
| `$97` | `COL_DARK_GRAY` | ![dark gray](../images/color-b.png) text color dark gray (`$0286` = 11) | `C=+4` |
| `$98` | `COL_MEDIUM_GRAY` | ![medium gray](../images/color-c.png) text color medium gray (`$0286` = 12) | `C=+5` |
| `$99` | `COL_LIGHT_GREEN` | ![light green](../images/color-d.png) text color light green (`$0286` = 13) | `C=+6` |
| `$9A` | `COL_LIGHT_BLUE` | ![light blue](../images/color-e.png) text color light blue (`$0286` = 14) | `C=+7` |
| `$9B` | `COL_LIGHT_GRAY` | ![light gray](../images/color-f.png) text color light gray (`$0286` = 15) | `C=+8` |
| `$9C` | `COL_PURPLE` | ![purple](../images/color-4.png) text color purple (`$0286` = 4) | `CTRL+5` |
| `$9D` | `CRSR_LEFT` | cursor left | `SHIFT+CRSR ↔` |
| `$9E` | `COL_YELLOW` | ![yellow](../images/color-7.png) text color yellow (`$0286` = 7) | `CTRL+8` |
| `$9F` | `COL_CYAN` | ![cyan](../images/color-3.png) text color cyan (`$0286` = 3) | `CTRL+4` |

## constraints
- Control codes have no [screen code](screen-codes.md). Do not store them in screen RAM.
- Print them with `CHROUT`, or change the editor state directly.

## verification
- `scripts/test-sources.ps1` compares the code and name of every C64 control code with mist64/c64ref at commit `d9e288a9`. The `keys` column was generated from the key tables of the same source.
- The effects were measured in VICE 3.11 x64sc. All 64 codes were printed from a known state. Color, reverse flag, cursor, `$D018`, `$0291` and the characters around the cursor were compared before and after. This was a one-off run with two different start states.

## links

- PETSCII: [petscii.md](petscii.md)
- screen codes: [screen-codes.md](screen-codes.md)
- KERNAL screen I/O: [../kernal/keyboard-screen.md](../kernal/keyboard-screen.md)

## sources

- charset index: [README.md](README.md)
- palette: [../colors/palette.md](../colors/palette.md)
- c64ref: [charset/control_codes_c64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/control_codes_c64.txt)
