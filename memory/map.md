---
type: reference
domain: memory
granularity: recipe
verified: vice
summary: "The whole address space: what is where after power on, mirrors, and the start values."
keywords: [memory map, address ranges, mirrors, free memory, unknown address, start values]
---

## facts
- The CPU sees 64 KB. In three areas it can see something else than RAM: `$A000`–`$BFFF`, `$D000`–`$DFFF` and `$E000`–`$FFFF`. `$01` decides: see [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md).
- A chip answers at many addresses. Every copy is the same register, so `$D420` is `$D400`.
- Without a cartridge, `$DE00`–`$DFFF` is empty. A read there gives the byte that the VIC-II read in the same cycle.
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
| `$A000`–`$BFFF` | 8192 | BASIC ROM, RAM below | [../basic/INDEX.md](../basic/INDEX.md) |
| `$C000`–`$CFFF` | 4096 | **free** RAM | |
| `$D000`–`$DFFF` | 4096 | chips, with character ROM and RAM below | the next table |
| `$E000`–`$FFFF` | 8192 | KERNAL ROM, RAM below | [../kernal/INDEX.md](../kernal/INDEX.md) |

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

```kickass
BasicUpstart2(start)
//! run: cycles=7000000

// address and value
.var defaults = List().add(
    $0000,$2f, $0001,$37, $002b,$01, $002c,$08, $0037,$00, $0038,$a0, $0288,$04,
    $0281,$00, $0282,$08, $0283,$00, $0284,$a0, $0800,$00,
    $0314,$31, $0315,$ea, $0316,$66, $0317,$fe, $0318,$47, $0319,$fe,
    $fffa,$43, $fffb,$fe, $fffc,$e2, $fffd,$fc, $fffe,$48, $ffff,$ff)
.const count = defaults.size() / 2

* = $0810
start:
    ldx #count - 1              // the values after power on, two bytes each
!:  lda where,x
    sta from
    lda wherehi,x
    sta from+1
    lda from: $ffff
    cmp value,x
    Equal()
    dex
    bpl !-
    sei

    ldx #0                      // VIC-II: 16 copies, every 64 bytes
vic:
    stx $d020
mirror1:
    lda $d020
    and #15
    sta now
    txa
    and #15
    cmp now
    Equal()
    lda mirror1+1
    clc
    adc #$40
    sta mirror1+1
    lda mirror1+2
    adc #0
    sta mirror1+2
    inx
    cmp #$d4
    bne vic
    cpx #16
    Equal()

    ldx #$2f                    // the holes behind the last register read $ff
!:  lda $d000,x
    cmp #$ff
    Equal()
    inx
    cpx #$40
    bne !-

    ldx #0                      // SID: 32 copies, every 32 bytes. Voice 3 is stopped and started.
    lda #$ff
    sta $d40f
sid:
    lda #$28                    // sawtooth with the test bit: the waveform stands at 0
mirror2:
    sta $d412
    lda $d41b
    cmp #0
    Equal()
    lda #$20                    // sawtooth
    sta $d412
    ldy #40
!:  dey
    bne !-
mirror3:
    lda $d41b
    bne !+
    Fail()
!:  lda mirror2+1
    clc
    adc #$20
    sta mirror2+1
    lda mirror3+1
    clc
    adc #$20
    sta mirror3+1
    bcc !+
    inc mirror3+2
!:  lda mirror2+1
    cmp #$12
    bne !+
    inc mirror2+2
!:  inx
    cpx #32
    bne sid

    ldx #0                      // CIA 1 and 2: 16 copies, every 16 bytes
cia:
    txa
    sta $dc03
    eor #$ff
    sta $dd03
mirror4:
    lda $dc03
    stx now
    cmp now
    Equal()
mirror5:
    lda $dd03
    eor #$ff
    cmp now
    Equal()
    lda mirror4+1
    clc
    adc #$10
    sta mirror4+1
    lda mirror5+1
    clc
    adc #$10
    sta mirror5+1
    inx
    cpx #16
    bne cia
    lda #0
    sta $dc03
    sta $dd03

    ldx #0                      // color RAM: all 1024 places can be used
!:  txa
    sta $d800,x
    sta $d900,x
    sta $da00,x
    eor #5
    sta $db00,x
    inx
    bne !-
!:  txa
    eor $d800,x
    and #15
    Equal()
    txa
    eor $db00,x
    and #15
    cmp #5
    Equal()
    inx
    bne !-

    lda #$c3                    // $de00 and $df00 without a cartridge: the byte the VIC reads
    sta $3fff
    lda #$ff                    // line 255: below the picture it reads $3fff
!:  cmp $d012
    bne !-
    ldy #4
!:  dey
    bne !-
    lda $de00
    ldx $df00
    cmp #$c3
    Equal()
    cpx #$c3
    Equal()
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
now:     .byte 0

where:   .fill count, <defaults.get(i * 2)
wherehi: .fill count, >defaults.get(i * 2)
value:   .fill count, defaults.get(i * 2 + 1)

#import "measure.asm"
```

## constraints
- Free places are free when BASIC and the KERNAL run as normal. Other software, such as a loader, can use them too.
- Tape uses its buffer, and RS-232 takes 512 bytes at the top of BASIC memory.
- Use the first address of a chip. An extra SID chip can be placed at the address of a copy, such as `$D420`.
- Reading `$DE00` or `$DF00` with a cartridge in the computer can switch it. Do not read there without a reason.

## verification
- Covers: start values, copies of the chips, color RAM and empty I/O, in VICE. Real hardware has not been run.
- Every start value, every copy of the four chips, all 1024 places of the color RAM, and the empty I/O areas.
- The free places were read in c64ref. Three of its sources agree on them.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every value is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects 15 copies of the VIC-II.

## links
- names of addresses: [symbols.md](symbols.md)
- zero page: [zero-page.md](zero-page.md)
- `$01`: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- the RAM below `$00` and `$01`: [hidden-ram.md](hidden-ram.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [c64mem/c64mem_mapc64.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_mapc64.txt): free places
- c64ref: [c64mem/c64mem_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64mem/c64mem_prg.txt): free places
- The code is this repository's own.
