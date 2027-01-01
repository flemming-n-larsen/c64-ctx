---
type: reference
domain: charset
granularity: lookup
verified: source
summary: "The 8x8 keyboard matrix as scanned through CIA1, with modifiers and delivered PETSCII."
keywords: [keyboard matrix, key scan, modifiers, SHIFT, matrix position]
---

# The keyboard matrix
The keys of the C64 are wired in 8 rows and 8 columns. Here you can look up where each key is, so that your program can read keys itself, and which PETSCII code each key gives alone or with SHIFT, C= or CTRL.

## facts
- The C64 keyboard is an 8×8 matrix that you read through CIA1. Set one bit of `$DC00` (PRA, output) low, then read `$DC01` (PRB, input). A `0` bit there means that the key is down. In the tables below `row` is the `$DC00` bit and `col` is the `$DC01` bit.
- The scancode of a key is `row × 8 + col`. The values `$00-$3F` are positions in the matrix, NOT PETSCII bytes.
- The interrupt of the KERNAL scans the keyboard with `SCNKEY` (`$FF9F`). Decode tables then turn the key and its modifiers, such as SHIFT, into PETSCII. That is what `GETIN` (`$FFE4`) and `CHRIN` (`$FFCF`) give you.
- `RESTORE` is not in the matrix and has no scancode. It triggers an NMI directly.
- A joystick in port 1 pulls lines of `$DC01` low, exactly like a pressed key. The keyboard scan then reports keys that nobody pressed. Port 2 is on `$DC00`, which only selects the row, so many games use port 2. See [../io/joystick.md](../io/joystick.md).

## lookup — 8×8 matrix
| row | col 0 | col 1 | col 2 | col 3 | col 4 | col 5 | col 6 | col 7 |
|---:|---|---|---|---|---|---|---|---|
| `0` | `INST/DEL` | `RETURN` | `CRSR ↔` | `F7/F8` | `F1/F2` | `F3/F4` | `F5/F6` | `CRSR ↕` |
| `1` | `3 #` | `W` | `A` | `4 $` | `Z` | `S` | `E` | `L.SHIFT` |
| `2` | `5 %` | `R` | `D` | `6 &` | `C` | `F` | `T` | `X` |
| `3` | `7 '` | `Y` | `G` | `8 (` | `B` | `H` | `U` | `V` |
| `4` | `9 )` | `I` | `J` | `0` | `M` | `K` | `O` | `N` |
| `5` | `+` | `P` | `L` | `-` | `.` | `:` | `@` | `,` |
| `6` | `£` | `*` | `;` | `HOME` | `R.SHIFT` | `=` | `↑` | `/` |
| `7` | `1 !` | `←` | `CTRL` | `2 "` | `SPACE` | `C=` | `Q` | `RUN/STOP` |

## lookup — modifiers and special keys
| key | scancode | role |
|---|---:|---|
| `L.SHIFT` | `$0F` (row 1 col 7) | Modifier; not delivered as PETSCII alone. |
| `R.SHIFT` | `$34` (row 6 col 4) | Modifier; not delivered as PETSCII alone. |
| `CTRL` | `$3A` (row 7 col 2) | Modifier; with A–Z produces `$01-$1A`. |
| `C=` | `$3D` (row 7 col 5) | Modifier; with letter keys produces graphics-block PETSCII bytes. |
| `RUN/STOP` | `$3F` (row 7 col 7) | Polled by KERNAL `STOP` (`$FFE1`); delivers PETSCII `$03` via `GETIN`. |
| `RESTORE` | (none) | Triggers an NMI; not in matrix. |
| `SHIFT LOCK` | latch over `L.SHIFT` | Mechanical lock that holds the left SHIFT key down. |

## lookup — decode tables
`—` means that the key gives no byte. `mod` marks a modifier key.

| modifier | row | col 0 | col 1 | col 2 | col 3 | col 4 | col 5 | col 6 | col 7 |
|---|---:|---|---|---|---|---|---|---|---|
| none | `0` | `$14` | `$0D` | `$1D` | `$88` | `$85` | `$86` | `$87` | `$11` |
| none | `1` | `$33` | `$57` | `$41` | `$34` | `$5A` | `$53` | `$45` | mod |
| none | `2` | `$35` | `$52` | `$44` | `$36` | `$43` | `$46` | `$54` | `$58` |
| none | `3` | `$37` | `$59` | `$47` | `$38` | `$42` | `$48` | `$55` | `$56` |
| none | `4` | `$39` | `$49` | `$4A` | `$30` | `$4D` | `$4B` | `$4F` | `$4E` |
| none | `5` | `$2B` | `$50` | `$4C` | `$2D` | `$2E` | `$3A` | `$40` | `$2C` |
| none | `6` | `$5C` | `$2A` | `$3B` | `$13` | mod | `$3D` | `$5E` | `$2F` |
| none | `7` | `$31` | `$5F` | mod | `$32` | `$20` | mod | `$51` | `$03` |
| SHIFT | `0` | `$94` | `$8D` | `$9D` | `$8C` | `$89` | `$8A` | `$8B` | `$91` |
| SHIFT | `1` | `$23` | `$D7` | `$C1` | `$24` | `$DA` | `$D3` | `$C5` | mod |
| SHIFT | `2` | `$25` | `$D2` | `$C4` | `$26` | `$C3` | `$C6` | `$D4` | `$D8` |
| SHIFT | `3` | `$27` | `$D9` | `$C7` | `$28` | `$C2` | `$C8` | `$D5` | `$D6` |
| SHIFT | `4` | `$29` | `$C9` | `$CA` | `$30` | `$CD` | `$CB` | `$CF` | `$CE` |
| SHIFT | `5` | `$DB` | `$D0` | `$CC` | `$DD` | `$3E` | `$5B` | `$BA` | `$3C` |
| SHIFT | `6` | `$A9` | `$C0` | `$5D` | `$93` | mod | `$3D` | `$DE` | `$3F` |
| SHIFT | `7` | `$21` | `$5F` | mod | `$22` | `$A0` | mod | `$D1` | `$83` |
| C= | `0` | `$94` | `$8D` | `$9D` | `$8C` | `$89` | `$8A` | `$8B` | `$91` |
| C= | `1` | `$96` | `$B3` | `$B0` | `$97` | `$AD` | `$AE` | `$B1` | mod |
| C= | `2` | `$98` | `$B2` | `$AC` | `$99` | `$BC` | `$BB` | `$A3` | `$BD` |
| C= | `3` | `$9A` | `$B7` | `$A5` | `$9B` | `$BF` | `$B4` | `$B8` | `$BE` |
| C= | `4` | `$29` | `$A2` | `$B5` | `$30` | `$A7` | `$A1` | `$B9` | `$AA` |
| C= | `5` | `$A6` | `$AF` | `$B6` | `$DC` | `$3E` | `$5B` | `$A4` | `$3C` |
| C= | `6` | `$A8` | `$DF` | `$5D` | `$93` | mod | `$3D` | `$DE` | `$3F` |
| C= | `7` | `$81` | `$5F` | mod | `$95` | `$A0` | mod | `$AB` | `$83` |
| CTRL | `0` | — | — | — | — | — | — | — | — |
| CTRL | `1` | `$1C` | `$17` | `$01` | `$9F` | `$1A` | `$13` | `$05` | mod |
| CTRL | `2` | `$9C` | `$12` | `$04` | `$1E` | `$03` | `$06` | `$14` | `$18` |
| CTRL | `3` | `$1F` | `$19` | `$07` | `$9E` | `$02` | `$08` | `$15` | `$16` |
| CTRL | `4` | `$12` | `$09` | `$0A` | `$92` | `$0D` | `$0B` | `$0F` | `$0E` |
| CTRL | `5` | — | `$10` | `$0C` | — | — | `$1B` | `$00` | — |
| CTRL | `6` | `$1C` | — | `$1D` | — | mod | `$1F` | `$1E` | — |
| CTRL | `7` | `$90` | `$06` | mod | `$05` | — | mod | `$11` | — |

## constraints
- Matrix scancodes, PETSCII output bytes and the bytes from KERNAL `GETIN` are different things. You MUST NOT treat them as the same without a stated conversion.
- Before you read the matrix yourself, you SHOULD set the directions of the CIA1 ports (`$DC02 = $FF`, `$DC03 = $00`). Then select a row of the table with `$DC00`, and read its columns from `$DC01`.
- If you call `GETIN`, you SHOULD NOT also change the CIA1 ports or their directions, unless the KERNAL IRQ scan is disabled.
- To tell a joystick in port 1 from a key, read `$DC01` with `$DC00` = `$FF`. No row is selected then, so only the joystick can pull a line low.

## verification
- `scripts/test-sources.ps1` compares all 64 key positions and the four decode tables with mist64/c64ref at commit `d9e288a9`.
- Which port selects and which is read was checked by hand against the matrix drawing in `c64io_mapc64.txt`.

## links

- read the keyboard in a program: [../tasks/read-keyboard.md](../tasks/read-keyboard.md)
- PETSCII: [petscii.md](petscii.md)
- control codes: [control-codes.md](control-codes.md)
- KERNAL keyboard/screen: [../kernal/keyboard-screen.md](../kernal/keyboard-screen.md)

## sources

- charset index: [README.md](README.md)
- CIA1: [../io/cia1.md](../io/cia1.md)
- c64ref: [charset/keyboard_c64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/charset/keyboard_c64.txt)
- c64ref: [c64io/c64io_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64io/c64io_mapc64.txt)
- `CTRL` with A–Z was checked against the decode table on this page. `$DC02` = `$FF` and `$DC03` = `$00` were read after a normal start in VICE 3.11 x64sc.
- `RESTORE`, `SHIFT LOCK` and the joystick ports are described in `c64io_mapc64.txt` (Mapping the C64).
