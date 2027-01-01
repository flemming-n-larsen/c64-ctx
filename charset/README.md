---
type: index
domain: charset
source: c64ref
---

# Characters and keyboard
Text on the C64 is confusing at first, because the same letter has four different numbers. The keyboard, PETSCII, the screen memory and the character ROM each count in their own way:

| numbers | where | `A` |
|---|---|---:|
| position in the matrix | what the keyboard gives: `$CB` | `$0A` |
| PETSCII | `CHROUT`, `GETIN`, file names, BASIC strings | `$41` |
| screen code | bytes in screen RAM | `$01` |
| glyph | 8 bytes in the character ROM, at 8 × screen code | `$18` … |

Mixing them up is the usual reason for wrong letters on the screen. To draw your own characters, see [custom character sets](../tasks/custom-charset.md).

## pages
### Codes
| topic | page | what you get |
|---|---|---|
| PETSCII values and their other names | [petscii.md](petscii.md) | Codes for printing, input and file names |
| Screen codes | [screen-codes.md](screen-codes.md) | The bytes you write to screen memory |
| Control codes | [control-codes.md](control-codes.md) | Move the cursor, change color, switch to reverse |

### Keyboard
| topic | page | what you get |
|---|---|---|
| The keyboard matrix | [keyboard-matrix.md](keyboard-matrix.md) | Read keys and key combinations yourself |

### Shapes of the letters
| topic | page | what you get |
|---|---|---|
| Capital letters and graphics | [chargen-primary.md](chargen-primary.md) | 8 bytes for each screen code, from the ROM |
| Small and capital letters | [chargen-alternate.md](chargen-alternate.md) | 8 bytes for each screen code, from the ROM |

## related
- [Memory](../memory/map.md): Screen matrix and character ROM locations.
- [Colors](../colors/palette.md): Color control codes and palette values.
- [Tasks](../tasks/print-to-screen.md): Screen output recipe.
