---
type: reference
domain: memory
granularity: address-range
verified: source
summary: "Who owns which zero-page bytes and which are safe for user code."
keywords: [zero page, free bytes, KERNAL workspace, BASIC workspace]
---

# Zero page: what is free
Zero page is `$0000-$00FF`, and BASIC and the KERNAL use most of it. Here you can see who uses which bytes, and which ones are safe for your own program.

## facts
- `$0000` and `$0001` are NOT ordinary RAM. They are the registers of the 6510's own I/O port: direction and data.
- The stack of the 6502 is at `$0100-$01FF`. The stack pointer `S` points into this page, and the stack grows from the top down.
- BASIC and the KERNAL together use most of `$0002-$00FF` for pointers, status, vectors and other work. Few bytes are safe unless your program takes over the system.
- `$00FB-$00FE` and `$0002` are the bytes that are most reliably free while BASIC and the KERNAL stay active. Machine-language programs commonly use them.

## lookup — broad allocation
| range | use | examples |
|---|---|---|
| `$0000-$0001` | 6510 port (DDR, data) | `D6510`, `R6510` — banking + cassette. |
| `$0002` | Unused | — |
| `$0003-$008F` | BASIC interpreter workspace | `TXTTAB`, `VARTAB`, `ARYTAB`, `STREND`, `FRETOP`, `MEMSIZ`, `CHRGET`, `TXTPTR`. |
| `$0090-$00BF` | KERNAL I/O / file / tape / serial workspace | `STATUS`, `FNLEN`, `LA`, `SA`, `FA`, `FNADR`. |
| `$00C0-$00FA` | KERNAL editor, keyboard, RS-232, screen workspace | `LSTX`, `NDX`, `PNT`, `PNTR`, `TBLX`, `RIBUF`, `ROBUF`. |
| `$00FB-$00FE` | Free for user programs | — |
| `$00FF` | BASIC, first byte of the number-to-text work area | Continues to `$010A`. |
| `$0100-$01FF` | 6502 stack page | Pushed by `JSR`, `PHA`, `PHP`, IRQ/BRK/NMI. |

## lookup — KERNAL workspace `$0090-$00FF`
| address | symbol | use |
|---:|---|---|
| `$0090` | `STATUS` | I/O status word from KERNAL routines. |
| `$0091` | `STKEY` | RUN/STOP column flag. |
| `$0099` | `DFLTN` | Default input device (0 = keyboard). |
| `$009A` | `DFLTO` | Default output device (3 = screen). |
| `$00A0-$00A2` | `TIME` | Jiffy clock (60 Hz, 3-byte counter, high byte first). |
| `$00B7` | `FNLEN` | Filename length. |
| `$00B8` | `LA` | Current logical file number. |
| `$00B9` | `SA` | Current secondary address. |
| `$00BA` | `FA` | Current device number. |
| `$00BB-$00BC` | `FNADR` | Pointer to filename. |
| `$00C5` | `LSTX` | Matrix code of last key (`$40` = none). |
| `$00C6` | `NDX` | Keyboard buffer count. |
| `$00CB` | `SFDX` | Matrix code of current key. |
| `$00D1-$00D2` | `PNT` | Pointer to current screen line. |
| `$00D3` | `PNTR` | Cursor column. |
| `$00D6` | `TBLX` | Cursor row. |
| `$00F7-$00F8` | `RIBUF` | RS-232 input buffer pointer. |
| `$00F9-$00FA` | `ROBUF` | RS-232 output buffer pointer. |
| `$00FB-$00FE` | (free) | Conventionally free for user ML code. |

## constraints
- You MUST NOT overwrite BASIC's `$0003-$008F` while the BASIC interpreter is active.
- For values you only need for a short time, you SHOULD use `$00FB-$00FE` and `$0002` while BASIC and the KERNAL remain in use.
- If you call KERNAL routines, you SHOULD assume that the call may read or change any byte of the KERNAL workspace in zero page.
- If you switch off the keyboard scan in the KERNAL IRQ, or take over `CINV` (`$0314`), you MAY reuse the keyboard and screen workspace. You then lose those services.

## verification
- `scripts/test-sources.ps1` compares the start address of every named symbol in the KERNAL workspace table with mist64/c64ref at commit `d9e288a9`.
- That `$0002` is unused and `$00FB-$00FE` are free for user programs was read in `c64mem_prg.txt`.

## links

- map: [map.md](map.md)
- CPU registers: [../cpu/6502/registers-flags.md](../cpu/6502/registers-flags.md)
- processor port: [../io/processor-port.md](../io/processor-port.md)

## sources

- memory symbols: [symbols.md](symbols.md)
- c64ref: [c64mem/symbols.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/symbols.txt)
- c64ref: [c64mem/c64mem_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_prg.txt)
- The allocation table and the `use` column were read against `c64mem_prg.txt`.
