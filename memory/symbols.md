---
type: reference
domain: memory
granularity: lookup
verified: source
summary: "Named addresses and their aliases: processor port, BASIC and KERNAL workspace, vectors."
keywords: [symbols, aliases, labels, workspace, vector table]
---

# Names of addresses
BASIC, the KERNAL and the CPU keep their pointers, flags and vectors at fixed addresses, and each has a name. Look up a name here to find its address, or an address to find out what it holds.

## lookup — processor port and BASIC workspace
| address | symbol | owner | aliases / notes |
|---:|---|---|---|
| `$0000` | `D6510` | hardware | 6510 on-chip I/O data direction register. |
| `$0001` | `R6510` | hardware | 6510 on-chip I/O port; LORAM/HIRAM/CHAREN banking + cassette. |
| `$0003` | `ADRAY1` | BASIC | Float-to-fixed conversion vector. |
| `$0005` | `ADRAY2` | BASIC | Fixed-to-float conversion vector. |
| `$0007` | `CHARAC` | BASIC | Search character; also `INTEGR`. |
| `$002B` | `TXTTAB` | BASIC | Start of BASIC text (default `$0801`). |
| `$002D` | `VARTAB` | BASIC | Start of BASIC variables. |
| `$002F` | `ARYTAB` | BASIC | Start of BASIC arrays. |
| `$0031` | `STREND` | BASIC | End of BASIC arrays. |
| `$0033` | `FRETOP` | BASIC | Bottom of string storage; strings grow down from `MEMSIZ`. |
| `$0037` | `MEMSIZ` | BASIC | Top of BASIC memory (default `$A000`). |
| `$0073` | `CHRGET` | BASIC | Get next BASIC character (RAM routine). |
| `$0079` | `CHRGOT` | BASIC | Re-get current BASIC character. |
| `$007A` | `TXTPTR` | BASIC | BASIC text pointer. |

## lookup — KERNAL zero-page workspace `$0090-$00FF`
| address | symbol | owner | aliases / notes |
|---:|---|---|---|
| `$0090` | `STATUS` | KERNAL | I/O status word (`ST`). |
| `$0091` | `STKEY` | KERNAL | RUN/STOP key column flag. |
| `$0093` | `VERCK` | KERNAL | Load/verify flag (0=load, 1=verify). |
| `$0098` | `LDTND` | KERNAL | Number of open files; index to the end of the file tables. |
| `$0099` | `DFLTN` | KERNAL | Default input device (0 = keyboard). |
| `$009A` | `DFLTO` | KERNAL | Default output device (3 = screen). |
| `$009D` | `MSGFLG` | KERNAL | KERNAL messages flag. |
| `$00A0` | `TIME` | KERNAL | Jiffy clock high byte (`TI`/`TI$` base). |
| `$00A1` | `TIME` | KERNAL | Jiffy clock middle byte. |
| `$00A2` | `TIME` | KERNAL | Jiffy clock low byte (incremented at 60Hz). |
| `$00B7` | `FNLEN` | KERNAL | Current filename length. |
| `$00B8` | `LA` | KERNAL | Current logical file number. |
| `$00B9` | `SA` | KERNAL | Current secondary address. |
| `$00BA` | `FA` | KERNAL | Current device number. |
| `$00BB` | `FNADR` | KERNAL | Pointer to current filename. |
| `$00C5` | `LSTX` | KERNAL | Matrix code of last key pressed (`$40` = none). |
| `$00C6` | `NDX` | KERNAL | Number of chars in keyboard buffer. |
| `$00CB` | `SFDX` | KERNAL | Matrix code of current key. |
| `$00D1` | `PNT` | screen editor | Pointer to current screen line. |
| `$00D3` | `PNTR` | screen editor | Cursor column on current line. |
| `$00D6` | `TBLX` | screen editor | Cursor row. |
| `$00F7` | `RIBUF` | KERNAL | RS-232 input buffer pointer. |
| `$00F9` | `ROBUF` | KERNAL | RS-232 output buffer pointer. |

## lookup — page-2/page-3 vectors and buffers
| address | symbol | owner | aliases / notes |
|---:|---|---|---|
| `$0200-$0258` | `BUF` | KERNAL | BASIC/KERNAL input line buffer. |
| `$0277-$0280` | `KEYD` | KERNAL | Keyboard buffer (10 bytes). |
| `$0281` | `MEMSTR` | KERNAL | Start of usable RAM low byte. |
| `$0283` | `MEMSIZ` | KERNAL | End of usable RAM low byte. |
| `$0286` | `COLOR` | screen editor | Current foreground color for editor output. |
| `$0288` | `HIBASE` | screen editor | Screen matrix base (high byte; default `$04`). |
| `$0314` | `CINV` | KERNAL | IRQ vector (RAM indirect; default `$EA31`). |
| `$0316` | `CBINV` | KERNAL | BRK vector (default `$FE66`). |
| `$0318` | `NMINV` | KERNAL | NMI vector (default `$FE47`). |
| `$031A` | `IOPEN` | KERNAL | OPEN vector. |
| `$031C` | `ICLOSE` | KERNAL | CLOSE vector. |
| `$031E` | `ICHKIN` | KERNAL | CHKIN vector. |
| `$0320` | `ICKOUT` | KERNAL | CHKOUT vector. |
| `$0322` | `ICLRCH` | KERNAL | CLRCHN vector. |
| `$0324` | `IBASIN` | KERNAL | CHRIN/BASIN vector. |
| `$0326` | `IBSOUT` | KERNAL | CHROUT/BSOUT vector. |
| `$0328` | `ISTOP` | KERNAL | STOP vector. |
| `$032A` | `IGETIN` | KERNAL | GETIN vector. |
| `$032C` | `ICLALL` | KERNAL | CLALL vector. |
| `$0330` | `ILOAD` | KERNAL | LOAD vector. |
| `$0332` | `ISAVE` | KERNAL | SAVE vector. |

## lookup — CPU hardware vectors
| address | symbol | owner | aliases / notes |
|---:|---|---|---|
| `$FFFA` | — | CPU | NMI vector, low byte first; KERNAL ROM holds `$FE43`. |
| `$FFFC` | — | CPU | RESET vector; KERNAL ROM holds `$FCE2`. |
| `$FFFE` | — | CPU | IRQ/BRK vector; KERNAL ROM holds `$FF48`. |

## constraints
- When a source lists several names for one address, you MUST keep them all.
- To change what the KERNAL does, you SHOULD use the vectors in RAM (`$0314-$0332`). You cannot patch the ROM directly while the KERNAL ROM is banked in.
- You MUST NOT overwrite the BASIC workspace `$0003-$008F` while the BASIC interpreter is still active.
- When you install your own IRQ handler, you SHOULD switch interrupts off while you write `CINV` (`$0314`), with `SEI`/`CLI`. No interrupt can then come halfway through the change.

## verification
- `scripts/test-sources.ps1` compares the address of every symbol in the workspace, vector and buffer tables with mist64/c64ref at commit `d9e288a9`.

## links

- map: [map.md](map.md)
- KERNAL file I/O: [../kernal/file-io.md](../kernal/file-io.md)
- BASIC vectors: [../basic/vectors.md](../basic/vectors.md)
- set up a raster interrupt: [../irq/raster-interrupt.md](../irq/raster-interrupt.md)

## sources

- memory index: [README.md](README.md)
- zero page: [zero-page.md](zero-page.md)
- c64ref: [c64mem/symbols.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/symbols.txt)
- c64ref: [c64mem/c64mem_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_prg.txt)
- Default values (`TXTTAB`, `MEMSIZ`, `HIBASE`, the vectors at `$0314-$0319`, the CPU vectors, `LSTX` and `SFDX` with no key down) were read from memory in VICE 3.11 x64sc after a normal start.
- Notes and the ends of ranges were read against `c64mem_prg.txt`; `SFDX` against `c64mem_mapc64.txt`.
