---
type: reference
domain: memory
granularity: recipe
verified: vice
summary: "The whole address space: what is where after power on, mirrors, and the start values."
keywords: [memory map, address ranges, mirrors, free memory, unknown address, start values]
---

# Memory map
What is at each address from `$0000` to `$FFFF` after you switch the C64 on. Use it to look up an unknown address, find free memory, or check the start value of a pointer or vector.

## facts
- The CPU sees 64 KB. In three areas it can see something other than RAM: `$A000`–`$BFFF`, `$D000`–`$DFFF` and `$E000`–`$FFFF`. The value in `$01` decides what: see [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- A chip answers at many addresses. Every copy is the same register, so `$D420` is the same as `$D400`.
- Without a cartridge, `$DE00`–`$DFFF` is empty. If you read there, you get the byte that the VIC-II read in the same cycle.
- The VIC-II has its own view of the memory: see [../vic/memory-and-banking.md](../vic/memory-and-banking.md).

## lookup
| address | size | what is there after power on | read more |
|---|---:|---|---|
| `$0000`–`$0001` | 2 | port of the 6510 | [../io/processor-port.md](../io/processor-port.md) |
| `$0002`–`$00FF` | 254 | zero page, mostly used by BASIC and the KERNAL | [zero-page.md](zero-page.md) |
| `$0100`–`$01FF` | 256 | stack | [../cpu/6502/registers-flags.md](../cpu/6502/registers-flags.md) |
| `$0200`–`$02A6` | 167 | input line, keyboard buffer, KERNAL variables | [symbols.md](symbols.md) |
| `$02A7`–`$02FF` | 89 | **free** | |
| `$0300`–`$0333` | 52 | BASIC and KERNAL vectors. `$0313` is free. | [symbols.md](symbols.md) |
| `$0334`–`$033B` | 8 | **free** | |
| `$033C`–`$03FB` | 192 | tape buffer: **free** without a tape recorder | |
| `$03FC`–`$03FF` | 4 | **free** | |
| `$0400`–`$07E7` | 1000 | screen | [../vic/memory-and-banking.md](../vic/memory-and-banking.md) |
| `$07E8`–`$07F7` | 16 | **free** | |
| `$07F8`–`$07FF` | 8 | sprite pointers | [../sprites/display.md](../sprites/display.md) |
| `$0800`–`$9FFF` | 38 912 | BASIC program and its variables. `$0800` MUST be 0 for `RUN`. | [../tasks/program-entrypoints.md](../tasks/program-entrypoints.md) |
| `$A000`–`$BFFF` | 8192 | BASIC ROM, RAM below | [../basic/README.md](../basic/README.md) |
| `$C000`–`$CFFF` | 4096 | **free** RAM | |
| `$D000`–`$DFFF` | 4096 | chips, with character ROM and RAM below | the next table |
| `$E000`–`$FFFF` | 8192 | KERNAL ROM, RAM below | [../kernal/README.md](../kernal/README.md) |

### Chips
| address | chip | copies |
|---|---|---|
| `$D000`–`$D02E` | VIC-II. `$D02F`–`$D03F` read `$FF`. | 16, every 64 bytes up to `$D3FF` |
| `$D400`–`$D41C` | SID | 32, every 32 bytes up to `$D7FF` |
| `$D800`–`$DBFF` | color RAM, 4 bits each. `$DBE8`–`$DBFF` are not seen on the screen and are free. | none |
| `$DC00`–`$DC0F` | CIA 1 | 16, every 16 bytes up to `$DCFF` |
| `$DD00`–`$DD0F` | CIA 2 | 16, every 16 bytes up to `$DDFF` |
| `$DE00`–`$DEFF` | I/O 1: cartridge | |
| `$DF00`–`$DFFF` | I/O 2: cartridge | |

### Start values
| address | value | means |
|---|---:|---|
| `$0000` | `$2F` | directions of the port |
| `$0001` | `$37` | BASIC, chips and KERNAL are seen |
| `$002B` | `$0801` | start of the BASIC program |
| `$0037` | `$A000` | end of BASIC memory |
| `$0281` | `$0800` | start of memory for the KERNAL |
| `$0283` | `$A000` | end of memory for the KERNAL |
| `$0288` | `$04` | high byte of the screen for the KERNAL |
| `$0314` | `$EA31` | IRQ |
| `$0316` | `$FE66` | BRK |
| `$0318` | `$FE47` | NMI |
| `$FFFA` | `$FE43` | NMI, for the CPU |
| `$FFFC` | `$FCE2` | reset |
| `$FFFE` | `$FF48` | IRQ and BRK, for the CPU |

## examples
This is a test of the tables, not a routine to copy.

The whole program: [../examples/memory/map.asm](../examples/memory/map.asm)

## constraints
- The free places are free when BASIC and the KERNAL run as normal. Other software, such as a loader, can use them too.
- Tape uses its buffer. RS-232 takes 512 bytes at the top of BASIC memory.
- Always use the first address of a chip. An extra SID chip can be placed at the address of a copy, such as `$D420`.
- With a cartridge in the computer, reading `$DE00` or `$DF00` can switch it. Do not read there without a reason.

## verification
- Covers: start values, copies of the chips, color RAM and empty I/O, in VICE. Real hardware has not been run.
- The test checks every start value, every copy of the four chips, all 1024 places of the color RAM, and the empty I/O areas.
- The free places were read in c64ref. Three of its sources agree on them.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every value is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that expects 15 copies of the VIC-II fails the test, as it should.

## links
- names of addresses: [symbols.md](symbols.md)
- zero page: [zero-page.md](zero-page.md)
- `$01`: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- the RAM below `$00` and `$01`: [hidden-ram.md](hidden-ram.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [c64mem/c64mem_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_mapc64.txt): free places
- c64ref: [c64mem/c64mem_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_prg.txt): free places
- The code is this repository's own.
