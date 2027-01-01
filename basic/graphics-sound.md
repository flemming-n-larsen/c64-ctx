---
type: reference
domain: basic
granularity: route
verified: vice
summary: "Graphics and sound from BASIC V2: POKE recipes that work, in decimal, and how fast they are."
keywords: [POKE graphics, POKE sound, BASIC graphics, BASIC sound, decimal addresses]
---

# Graphics and sound from BASIC
How to set colors, show a sprite and play a tone from BASIC V2 with `POKE`. The addresses are in decimal, ready to type.

## facts
- BASIC V2 has no commands for graphics or sound. `POKE` writes to the chips' registers, and `PRINT` with control characters sets colors and moves the cursor.
- BASIC has no hexadecimal numbers. The VIC-II starts at 53248, so `$D020` is `53248+32`; the SID starts at 54272.
- `PRINT` is much faster than `POKE` for text. Color characters are in [../charset/petscii.md](../charset/petscii.md).

## lookup
The table gives the decimal addresses. The linked pages say what the registers do.

| for | decimal | page |
|---|---:|---|
| border, background | 53280, 53281 | [../io/vic-ii.md](../io/vic-ii.md) |
| VIC-II registers | 53248 + number | [../io/vic-ii.md](../io/vic-ii.md) |
| screen, 1000 screen codes | 1024 + column + 40 × row | [../charset/screen-codes.md](../charset/screen-codes.md) |
| color of the same place | 55296 + column + 40 × row | [../io/color-ram.md](../io/color-ram.md) |
| color of the text that `PRINT` writes | 646 | [../colors/palette.md](../colors/palette.md) |
| pointer of sprite n: address of the data / 64 | 2040 + n | [../sprites/display.md](../sprites/display.md) |
| room for sprite data: blocks 11, 13, 14, 15 | 704, 832, 896, 960 | [../memory/map.md](../memory/map.md) |
| SID registers | 54272 + number | [../sid/registers.md](../sid/registers.md) |

## constraints
- To change one bit, keep the others: `POKE A,PEEK(A) OR 16` sets bit 4, `POKE A,PEEK(A) AND 239` clears it.
- The upper bits of color registers read as ones. Use `PEEK(53280) AND 15`.
- You cannot read the SID registers 0 to 24. Keep their values in variables.
- A `POKE` of a character into the screen does not set its color. Write to the color memory too.
- One `POKE` in a loop takes 3 to 8 ms, so BASIC cannot follow the raster beam. See [program-structure.md](program-structure.md#speed).

## examples
Black border, blue background, white text:

```basic
10 POKE 53280,0:POKE 53281,6:POKE 646,1
20 PRINT CHR$(147)"WHITE ON BLUE"
30 PRINT PEEK(53280) AND 15;PEEK(53281) AND 15;PEEK(55296) AND 15
```

```screen
WHITE ON BLUE
 0  6  1
```

A yellow A in column 5 of row 2:

```basic
10 PRINT CHR$(147):P=5+40*2
20 POKE 1024+P,1:POKE 55296+P,7
30 PRINT PEEK(55296+P) AND 15
```

```screen
 7
     A
```

Sprite 0 as a white block:

```basic
10 V=53248:FOR I=832 TO 894:POKE I,255:NEXT
20 POKE 2040,13:POKE V+39,1
30 POKE V,100:POKE V+1,100:POKE V+21,1
40 PRINT PEEK(V+21);PEEK(V+39) AND 15
```

```screen
 1  1
```

Starts a tone on voice 1 and ends it. 7493 is 440 Hz on PAL; other notes are in [../sid/frequency-table.md](../sid/frequency-table.md):

```basic
10 S=54272:FOR I=S TO S+24:POKE I,0:NEXT
20 POKE S+24,15:POKE S+5,9:POKE S+6,0
30 F=7493:H=INT(F/256):POKE S+1,H:POKE S,F-256*H
40 POKE S+4,17:FOR T=1 TO 500:NEXT:POKE S+4,16
50 PRINT H;F-256*H
```

```screen
 29  69
```

## verification
- Covers: every listing, typed into a C64 in VICE 3.11 by `scripts/test-basic.ps1`. The test does not hear the sound itself. The registers are tested in [../sid/play-note.md](../sid/play-note.md).
- A copy that expects color 8 for the A fails the test, as it should.

## links
- more programs: [examples.md](examples.md)

## sources
- registers: [../io/vic-ii.md](../io/vic-ii.md), [../sid/registers.md](../sid/registers.md)
- ROM listings: [mist64/c64ref, c64disasm](https://github.com/mist64/c64ref/tree/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm)
