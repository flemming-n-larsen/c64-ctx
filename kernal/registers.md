---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "What goes in and comes out of every KERNAL call, and which registers it changes."
keywords: [KERNAL registers, clobbered registers, calling convention, inputs, outputs, MEMTOP, VECTOR]
---

## facts
- A call changes only the registers in the last column. All others are as before.
- `CHROUT`, `CIOUT`, `SETNAM`, `SETLFS` and `SETTIM` change no register at all. `CHRIN` and `ACPTR` keep X and Y, so X or Y can count bytes in a loop.
- The Programmer's Reference Guide says for some calls that they change more than they do: `CHROUT` changes A, `CHRIN` and `ACPTR` change X. The ROM does not.
- C means the carry flag. X/Y means an address, low byte in X and high byte in Y.

## lookup
### Files and channels
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `SETNAM` | `$FFBD` | A = length of the name, X/Y = its address | | — |
| `SETLFS` | `$FFBA` | A = file number, X = device, Y = channel (secondary address) | | — |
| `OPEN` | `$FFC0` | | C = 1: error in A | A X Y |
| `CHKIN` | `$FFC6` | X = file number | C = 1: error in A | A X |
| `CHKOUT` | `$FFC9` | X = file number | C = 1: error in A | A X |
| `CHRIN` | `$FFCF` | | A = byte | A |
| `CHROUT` | `$FFD2` | A = byte | | — |
| `GETIN` | `$FFE4` | | A = key, 0 = none | A, and X Y when there is a key |
| `READST` | `$FFB7` | | A = status | A |
| `CLRCHN` | `$FFCC` | | | A X |
| `CLOSE` | `$FFC3` | A = file number | | A X, and Y when other files stay open |
| `CLALL` | `$FFE7` | | | A X |
| `LOAD` | `$FFD5` | A = 0, X/Y = address | C = 1: error in A; else X/Y = end | A X Y |
| `SAVE` | `$FFD8` | A = zero-page place of the start address, X/Y = end | C = 1: error in A | A X Y |
| `SETMSG` | `$FF90` | A = `$00` no messages, `$C0` all | A = status | A |

### Serial bus
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `LISTEN` | `$FFB1` | A = device | | A |
| `SECOND` | `$FF93` | A = channel + `$60` | | A |
| `CIOUT` | `$FFA8` | A = byte | | — |
| `UNLSN` | `$FFAE` | | | A |
| `TALK` | `$FFB4` | A = device | | A |
| `TKSA` | `$FF96` | A = channel + `$60` | | A |
| `ACPTR` | `$FFA5` | | A = byte | A |
| `UNTLK` | `$FFAB` | | | A |
| `SETTMO` | `$FFA2` | A | | — |

### Screen, keyboard and clock
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `PLOT` | `$FFF0` | C = 1 | X = row, Y = column of the cursor | X Y |
| `PLOT` | `$FFF0` | C = 0, X = row, Y = column | | A |
| `SCREEN` | `$FFED` | | X = 40, Y = 25 | X Y |
| `SCNKEY` | `$FF9F` | | a key goes into the buffer | A X Y |
| `STOP` | `$FFE1` | | Z = 1: STOP is down | A, and X when it is down |
| `SETTIM` | `$FFDB` | A = low byte, X = middle, Y = high | | — |
| `RDTIM` | `$FFDE` | | A = low byte, X = middle, Y = high | A X Y |
| `UDTIM` | `$FFEA` | | the clock goes one step | A X |

### Memory and start
| symbol | address | in | out | changes |
|---|---:|---|---|---|
| `MEMTOP` | `$FF99` | C = 1 | X/Y = end of BASIC memory | X Y |
| `MEMTOP` | `$FF99` | C = 0, X/Y = new end | | — |
| `MEMBOT` | `$FF9C` | C = 1 | X/Y = start of BASIC memory | X Y |
| `MEMBOT` | `$FF9C` | C = 0, X/Y = new start | | — |
| `VECTOR` | `$FF8D` | C = 1, X/Y = 32 bytes of yours | the vectors `$0314`–`$0333` go there | A Y |
| `VECTOR` | `$FF8D` | C = 0, X/Y = 32 bytes of yours | they become the vectors | A Y |
| `RESTOR` | `$FF8A` | | the vectors are as after power on | A X Y |
| `IOINIT` | `$FF84` | | CIAs, SID volume 0, `$01`; starts the interrupt | A X |
| `CINT` | `$FF81` | | VIC-II, screen cleared, PAL or NTSC in `$02A6` | A X Y |
| `RAMTAS` | `$FF87` | | clears `$0002`–`$0101` and `$0200`–`$03FF` | A X Y |
| `IOBASE` | `$FFF3` | | X/Y = `$DC00` | X Y |

## examples
This is a test of the tables, not a routine to copy. The columns `A` to `C` hold the values that are given to the call.

```kickass
BasicUpstart2(start)
//! run: cycles=27000000
//! disk: empty

.const enable = $0810            // the two routines and names have fixed addresses
.const onekey = $0820
.const wname  = $0840
.const pname  = $0848

.const A = 1                    // for the two columns with registers
.const X = 2
.const Y = 4

.var calls = List()
.macro Call(name, address, given, a, x, y, carryIn, kept) {
    .eval calls.add(List().add(address, given, a, x, y, carryIn, kept))
}
//    name      address given  A     X      Y      C  kept
Call("RAMTAS", $ff87,  0,     0,    0,     0,     0, 0)
Call("RESTOR", $ff8a,  0,     0,    0,     0,     0, 0)
Call("IOINIT", $ff84,  0,     0,    0,     0,     0, Y)
Call("CINT",   $ff81,  0,     0,    0,     0,     0, 0)
Call("",       enable, 0,     0,    0,     0,     0, A|X|Y)
Call("SETMSG", $ff90,  0,     0,    0,     0,     0, X|Y)
Call("SETMSG", $ff90,  A,     0,    0,     0,     0, A|X|Y)      // A = status, which is 0
Call("MEMTOP", $ff99,  0,     0,    0,     0,     1, A)
Call("MEMTOP", $ff99,  X|Y,   0,    0,     $a0,   0, A|X|Y)
Call("MEMBOT", $ff9c,  0,     0,    0,     0,     1, A)
Call("MEMBOT", $ff9c,  X|Y,   0,    0,     $08,   0, A|X|Y)
Call("SCNKEY", $ff9f,  0,     0,    0,     0,     0, 0)
Call("SETTMO", $ffa2,  0,     0,    0,     0,     0, A|X|Y)
Call("IOBASE", $fff3,  0,     0,    0,     0,     0, A)
Call("SCREEN", $ffed,  0,     0,    0,     0,     0, A)
Call("PLOT",   $fff0,  0,     0,    0,     0,     1, A)
Call("PLOT",   $fff0,  X|Y,   0,    5,     6,     0, X|Y)
Call("CHROUT", $ffd2,  A,     $41,  0,     0,     0, A|X|Y)
Call("RDTIM",  $ffde,  0,     0,    0,     0,     0, 0)
Call("SETTIM", $ffdb,  0,     0,    0,     0,     0, A|X|Y)
Call("UDTIM",  $ffea,  0,     0,    0,     0,     0, Y)
Call("STOP",   $ffe1,  0,     0,    0,     0,     0, X|Y)
Call("GETIN",  $ffe4,  0,     0,    0,     0,     0, X|Y)
Call("",       onekey, A,     $41,  0,     0,     0, A|X|Y)
Call("GETIN",  $ffe4,  0,     0,    0,     0,     0, 0)
Call("VECTOR", $ff8d,  X|Y,   0,    0,     $c8,   1, X)
Call("VECTOR", $ff8d,  X|Y,   0,    0,     $c8,   0, X)
Call("SETNAM", $ffbd,  A|X|Y, 5,    <wname, >wname, 0, A|X|Y)
Call("SETLFS", $ffba,  A|X|Y, 2,    8,     2,     0, A|X|Y)
Call("OPEN",   $ffc0,  0,     0,    0,     0,     0, 0)
Call("CHKOUT", $ffc9,  X,     0,    2,     0,     0, Y)
Call("CHROUT", $ffd2,  A,     $41,  0,     0,     0, A|X|Y)
Call("CLRCHN", $ffcc,  0,     0,    0,     0,     0, Y)
Call("CLOSE",  $ffc3,  A,     2,    0,     0,     0, Y)          // Y too is changed when another file stays open
Call("SETNAM", $ffbd,  A|X|Y, 1,    <wname, >wname, 0, A|X|Y)
Call("SETLFS", $ffba,  A|X|Y, 2,    8,     2,     0, A|X|Y)
Call("OPEN",   $ffc0,  0,     0,    0,     0,     0, 0)
Call("CHKIN",  $ffc6,  X,     0,    2,     0,     0, Y)
Call("CHRIN",  $ffcf,  0,     0,    0,     0,     0, X|Y)
Call("READST", $ffb7,  0,     0,    0,     0,     0, X|Y)
Call("CLALL",  $ffe7,  0,     0,    0,     0,     0, Y)
Call("SETNAM", $ffbd,  A|X|Y, 1,    <pname, >pname, 0, A|X|Y)
Call("SETLFS", $ffba,  A|X|Y, 1,    8,     1,     0, A|X|Y)
Call("SAVE",   $ffd8,  A|X|Y, $fb,  $20,   $c1,   0, 0)
Call("LOAD",   $ffd5,  A|X|Y, 0,    0,     $c0,   0, 0)
Call("LISTEN", $ffb1,  A,     8,    0,     0,     0, X|Y)
Call("SECOND", $ff93,  A,     $6f,  0,     0,     0, X|Y)
Call("CIOUT",  $ffa8,  A,     'i',  0,     0,     0, A|X|Y)
Call("UNLSN",  $ffae,  0,     0,    0,     0,     0, X|Y)
Call("TALK",   $ffb4,  A,     8,    0,     0,     0, X|Y)
Call("TKSA",   $ff96,  A,     $6f,  0,     0,     0, X|Y)
Call("ACPTR",  $ffa5,  0,     0,    0,     0,     0, X|Y)
Call("UNTLK",  $ffab,  0,     0,    0,     0,     0, X|Y)
Call("",       onekey, A,     13,   0,     0,     0, A|X|Y)
Call("CHRIN",  $ffcf,  0,     0,    0,     0,     0, X|Y)

.macro Column(n) { .fill calls.size(), calls.get(i).get(n) }

* = enable
    cli
    rts

* = onekey                      // as if a key was pressed
    sta $0277
    pha
    lda #1
    sta $c6
    pla
    rts

.encoding "petscii_upper"
* = wname
    .text "E,S,W"
* = pname
    .text "P"

* = $0900
// ---- test ----
start:
    sei
    lda #$00                    // for SAVE: from $c000
    sta $fb
    lda #$c0
    sta $fc
    ldx #0
next:
    stx row
    lda lo,x
    sta target
    lda hi,x
    sta target+1
    ldy pass                    // every register that is not given gets a start value
    lda freea,y
    sta ina
    lda freex,y
    sta inx
    lda freey,y
    sta iny
    lda given,x
    lsr
    bcc !+
    ldy ga,x
    sty ina
!:  lsr
    bcc !+
    ldy gx,x
    sty inx
!:  lsr
    bcc !+
    ldy gy,x
    sty iny
!:  lda gc,x
    lsr
    lda ina
    ldx inx
    ldy iny
    jsr target: $ffff
    php
    cld
    sta outa
    stx outx
    sty outy
    ldx #0                      // which registers are the same as before?
    cmp ina
    bne !+
    ldx #A
!:  lda outx
    cmp inx
    bne !+
    txa
    ora #X
    tax
!:  lda outy
    cmp iny
    bne !+
    txa
    ora #Y
    tax
!:  txa
    plp
    ldx row
    ldy pass
    bne second
    sta seen,x
    jmp more
second:
    sta seen2,x
more:
    lda #$00
    sta $fb
    lda #$c0
    sta $fc
    inx
    cpx #calls.size()
    beq !+
    jmp next
!:  ldx pass
    bne done
    inc pass
    inc wname                   // another file name in the second round
    inc pname
    sei
    ldx #0
    jmp next
done:
    ldx #calls.size() - 1       // exactly the registers in the table are kept
!:  lda seen,x
    and seen2,x
    cmp kept,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

row:    .byte 0
pass:   .byte 0
ina:    .byte 0
inx:    .byte 0
iny:    .byte 0
outa:   .byte 0
outx:   .byte 0
outy:   .byte 0
freea:  .byte $12, $c9
freex:  .byte $34, $7b
freey:  .byte $56, $8d
lo:     .fill calls.size(), <calls.get(i).get(0)
hi:     .fill calls.size(), >calls.get(i).get(0)
given:  Column(1)
ga:     Column(2)
gx:     Column(3)
gy:     Column(4)
gc:     Column(5)
kept:   Column(6)
seen:   .fill calls.size(), 0
seen2:  .fill calls.size(), 0

#import "measure.asm"
```

## constraints
- Flags are not in the tables. The carry only means something where it says so.
- `CHRIN` from the keyboard waits until the user presses RETURN. `GETIN` does not wait.
- `RAMTAS` also clears the vectors. `RESTOR` MUST follow before an interrupt comes.
- `SETTMO` only has a use with an IEEE-488 cartridge.
- `OPEN`, `LOAD` and `SAVE` can also use RS-232 or tape. That was not run.
- Interrupts of the KERNAL keep all registers. Your own interrupt must do that too, or these tables are worth nothing.

## verification
- Covers: which registers each of the 39 calls changes, in VICE. Real hardware has not been run.
- Every call is made twice with other values in the registers that are not inputs. Exactly the registers in the table must be the same afterwards.
- It was run with an empty disk in a 1541: a file is written, read, saved and loaded. `STOP` was not pressed here; that case is in [time-irq.md](time-irq.md).
- `scripts/test-sources.ps1` compares every address with c64ref.
- The case of `CLOSE` with more files was read in the KERNAL listing at `$F2F2`.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every row is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy with the claim of the manual that `CHROUT` changes A.

## links
- all calls by address: [jump-table.md](jump-table.md)
- files: [file-io.md](file-io.md)
- serial bus: [serial-bus.md](serial-bus.md)
- screen and keyboard: [keyboard-screen.md](keyboard-screen.md)
- clock and STOP key: [time-irq.md](time-irq.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt): meaning of inputs and outputs
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): `CLOSE`, `RAMTAS`, `IOINIT` and `CINT`
- The code is this repository's own.
