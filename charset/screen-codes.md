---
type: reference
domain: charset
granularity: code-space
verified: source
summary: "The byte values stored in screen matrix RAM, each indexing one glyph in the active set."
keywords: [screen codes, screen matrix, reverse range, glyph index]
---

# Screen codes
A screen code is the byte in screen memory that decides which character you see in a cell. Look up the code for a character here, or convert it from PETSCII.

## facts
- Screen codes are the bytes in screen memory (default `$0400-$07E7`). Each byte picks one 8×8 glyph, the shape of a character, from the active character set.
- Screen codes are NOT [PETSCII](petscii.md). When you print PETSCII with KERNAL `CHROUT`, the screen editor in ROM translates it to screen codes.
- The character base bits in `$D018` of the VIC-II choose the character set (upper/graphics or lower/upper). The same screen code shows a different glyph in each set.
- Screen codes `$80-$FF` are the reversed versions of `$00-$7F`. Bit 7 of the byte switches reverse on.
- To convert PETSCII to a screen code: `$20-$3F` → unchanged; `$40-$5F` → subtract `$40`; `$60-$7F` → subtract `$20`; `$A0-$BF` → subtract `$40`; `$C0-$FE` → subtract `$80`; `$FF` → `$5E`. PETSCII control codes (`$00-$1F`, `$80-$9F`) have NO screen code.

## lookup — primary set `$00-$7F`
| sc | glyph | PETSCII equiv | notes |
|---:|---|---:|---|
| `$00` | `@` | `$40` | Commercial at. |
| `$01-$1A` | `A`-`Z` | `$41-$5A` | Uppercase letters (primary set) / lowercase (alternate set). |
| `$1B` | `[` | `$5B` | Left square bracket. |
| `$1C` | `£` | `$5C` | Pound sign. |
| `$1D` | `]` | `$5D` | Right square bracket. |
| `$1E` | `↑` | `$5E` | Upwards arrow. |
| `$1F` | `←` | `$5F` | Leftwards arrow. |
| `$20` | space | `$20` | Blank cell. |
| `$21-$2F` | `!` `"` `#` `$` `%` `&` `'` `(` `)` `*` `+` `,` `-` `.` `/` | `$21-$2F` | Punctuation. |
| `$30-$39` | `0`-`9` | `$30-$39` | Digits. |
| `$3A-$3F` | `:` `;` `<` `=` `>` `?` | `$3A-$3F` | Punctuation. |
| `$40-$5F` | CBM graphics block A | `$C0-$DF` | Suits and lines; uppercase letters in the alternate set. Includes `$5E` = `π`. |
| `$60-$7F` | CBM graphics block B | `$A0-$BF` | Blocks and line corners; see [chargen-primary.md](chargen-primary.md). |

## lookup — reverse range `$80-$FF`
| sc | meaning | notes |
|---:|---|---|
| `$80-$FF` | reverse-video form of `$00-$7F` | `sc XOR $80` selects the reverse glyph of base sc; bit 7 = reverse on. |

## constraints
- You MUST keep screen codes apart from PETSCII and control codes. The same byte means different things in screen RAM and as a value for `CHROUT`.
- When the text color matters, you SHOULD write to [color RAM](../io/color-ram.md) (`$D800+`) as well as to the screen (`$0400+`).
- An explanation of custom character sets MUST include how `$D018` of the VIC-II selects the character base, and that its addresses are relative to the VIC bank.
- You MUST NOT assume that a screen code shows the same glyph in both character sets. Bit 1 of `$D018` selects the set.

## verification
- `scripts/test-sources.ps1` compares the PETSCII equivalent of every range in the primary table with mist64/c64ref at commit `d9e288a9`.
- The same conversion was measured in VICE 3.11: all 192 printable codes were printed with `CHROUT` and read back from `$0400`. This was a one-off run that the script does not repeat.

## links

- screen memory and banks: [../vic/memory-and-banking.md](../vic/memory-and-banking.md)
- PETSCII: [petscii.md](petscii.md)
- bytes of the alternate character set: [chargen-alternate.md](chargen-alternate.md)
- VIC-II: [../io/vic-ii.md](../io/vic-ii.md)
- color RAM: [../io/color-ram.md](../io/color-ram.md)

## sources

- charset index: [README.md](README.md)
- the four kinds of numbers: [README.md](README.md)
- primary chargen: [chargen-primary.md](chargen-primary.md)
- c64ref: [charset/generate.py](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/generate.py)
- `$D018` bit 1 was seen to change when the character set was switched in VICE 3.11 x64sc. Glyph names agree with [chargen-primary.md](chargen-primary.md).
