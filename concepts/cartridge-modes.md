---
type: reference
domain: concepts
granularity: recipe
verified: vice
summary: "Make a cartridge of 8 or 16 KB: start code, and what the CPU sees in each mode."
keywords: [cartridge, EXROM, GAME, CBM80, ROML, ROMH, Ultimax, cartridge start]
---

## facts
- A cartridge pulls one or both of the lines EXROM and GAME down. Together with `$01` they decide what the CPU sees.
- The KERNAL looks for `CBM80` at `$8004` right after reset. If it is there, it jumps to the address at `$8000`, before it has set up anything.
- So the cartridge must call four routines itself before the KERNAL can be used: see `start` in the example.
- Writing to the cartridge writes to the RAM below it, in the 8 KB and the 16 KB mode.

## lookup
| mode | EXROM | GAME | cartridge at | in exchange for |
|---|:---:|:---:|---|---|
| none | 1 | 1 | — | — |
| 8 KB | 0 | 1 | `$8000`–`$9FFF` | RAM |
| 16 KB | 0 | 0 | `$8000`–`$BFFF` | RAM and BASIC |
| Ultimax | 1 | 0 | `$8000`–`$9FFF`, `$E000`–`$FFFF` | RAM and KERNAL |

### What `$01` does then
| `$01` | `$8000`, both | `$A000`, 8 KB | `$A000`, 16 KB | `$D000`, 8 KB | `$D000`, 16 KB | `$E000`, both |
|---:|---|---|---|---|---|---|
| `$37` | cartridge | BASIC | cartridge | I/O | I/O | KERNAL |
| `$36` | RAM | RAM | cartridge | I/O | I/O | KERNAL |
| `$35` | RAM | RAM | RAM | I/O | I/O | RAM |
| `$34` | RAM | RAM | RAM | RAM | RAM | RAM |
| `$33` | cartridge | BASIC | cartridge | characters | characters | KERNAL |
| `$32` | RAM | RAM | cartridge | characters | characters | KERNAL |
| `$31` | RAM | RAM | RAM | characters | **RAM** | RAM |
| `$30` | RAM | RAM | RAM | RAM | RAM | RAM |

With 16 KB, `$31` does not show the character ROM. Use `$33` or `$32` to copy it.

### Ultimax
| addresses | the CPU sees |
|---|---|
| `$0000`–`$0FFF` | RAM |
| `$1000`–`$7FFF`, `$A000`–`$CFFF` | nothing |
| `$8000`–`$9FFF` | cartridge |
| `$D000`–`$DFFF` | I/O chips |
| `$E000`–`$FFFF` | cartridge, with the vectors of the CPU |

`$01` changes nothing in this mode.

## examples
An 8 KB cartridge. Everything after `// ---- test ----` is only the test. The 16 KB and Ultimax programs stand below it.

```kickass
//! cartridge: 8
//! run: cycles=5000000

* = $8000
    .word start                 // the KERNAL jumps here right after reset
    .word nmi                   // and here when RESTORE is pressed
    .byte $c3, $c2, $cd, $38, $30       // "CBM80": the sign of a cartridge

* = $8100 "the cartridge at $8000"
    .byte $4c

* = $8110
start:
    sei
    ldx #$ff
    txs
    jsr $fda3                   // CIAs, interrupt timer, $01
    jsr $fd50                   // clear the memory of BASIC and the KERNAL
    jsr $fd15                   // vectors
    jsr $ff5b                   // VIC-II, screen
    cli                         // from here the KERNAL works as usual
    ldx #0
!:  lda text,x
    beq !+
    jsr $ffd2
    inx
    bne !-
!:

// ---- test ----
    sei
    ldx #0                      // the test runs in RAM, since $01 takes the cartridge away
!:  lda image,x
    sta $0900,x
    lda image + $100,x
    sta $0a00,x
    lda image + $200,x
    sta $0b00,x
    inx
    bne !-
    jmp test
nmi:
    rti
.encoding "petscii_upper"
text:   .text "READY FROM THE CARTRIDGE"
        .byte 0

image:
.pseudopc $0900 {
test:
    lda $0400                   // the text is on the screen: "r" is code 18
    cmp #18
    Equal()
    lda #$11                    // writes go to the RAM, also below a cartridge
    sta $8100
    lda #$22
    sta $a100
    lda #$33
    sta $e100
    lda #$34
    sta $01
    lda #$44
    sta $d100
    lda #$37
    sta $01
    lda #$77                    // X position of sprite 0: shows the I/O chips
    sta $d000
    ldx #7                      // all values of $01
values:
    txa
    ora #$30
    sta $01
    lda $8100
    ldy $a100
    sta seen
    sty seen+1
    lda $e100
    ldy $d100
    sta seen+2
    sty seen+3
    lda #$37
    sta $01
    lda seen
    cmp at8000,x
    Equal()
    lda seen+1
    cmp ata000,x
    Equal()
    lda seen+2
    cmp ate000,x
    Equal()
    lda seen+3
    cmp atd000,x
    Equal()
    dex
    bpl values
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
seen:   .fill 4, 0
// $11 $22 $33 $44: RAM   $4c: cartridge at $8000   $48: cartridge at $a000
// $49: BASIC   $37: KERNAL   $77: I/O   $00: character ROM
//               0    1    2    3    4    5    6    7
at8000: .byte $11, $11, $11, $4c, $11, $11, $11, $4c
ata000: .byte $22, $22, $22, $49, $22, $22, $22, $49
ate000: .byte $33, $33, $37, $37, $33, $33, $37, $37
atd000: .byte $44, $00, $00, $00, $44, $77, $77, $77

#import "measure.asm"
}
```

### 16 KB
The start is the same. Only the first line, the tables for `$A000` and `$D000`, and the second half are new.

```kickass
//! cartridge: 16
//! run: cycles=5000000

* = $8000
    .word start                 // the KERNAL jumps here right after reset
    .word nmi                   // and here when RESTORE is pressed
    .byte $c3, $c2, $cd, $38, $30       // "CBM80": the sign of a cartridge

* = $8100 "the cartridge at $8000"
    .byte $4c

* = $8110
start:
    sei
    ldx #$ff
    txs
    jsr $fda3                   // CIAs, interrupt timer, $01
    jsr $fd50                   // clear the memory of BASIC and the KERNAL
    jsr $fd15                   // vectors
    jsr $ff5b                   // VIC-II, screen
    cli                         // from here the KERNAL works as usual
    ldx #0
!:  lda text,x
    beq !+
    jsr $ffd2
    inx
    bne !-
!:

// ---- test ----
    sei
    ldx #0                      // the test runs in RAM, since $01 takes the cartridge away
!:  lda image,x
    sta $0900,x
    lda image + $100,x
    sta $0a00,x
    lda image + $200,x
    sta $0b00,x
    inx
    bne !-
    jmp test
nmi:
    rti
.encoding "petscii_upper"
text:   .text "READY FROM THE CARTRIDGE"
        .byte 0

image:
.pseudopc $0900 {
test:
    lda $0400                   // the text is on the screen: "r" is code 18
    cmp #18
    Equal()
    lda #$11                    // writes go to the RAM, also below a cartridge
    sta $8100
    lda #$22
    sta $a100
    lda #$33
    sta $e100
    lda #$34
    sta $01
    lda #$44
    sta $d100
    lda #$37
    sta $01
    lda #$77                    // X position of sprite 0: shows the I/O chips
    sta $d000
    ldx #7                      // all values of $01
values:
    txa
    ora #$30
    sta $01
    lda $8100
    ldy $a100
    sta seen
    sty seen+1
    lda $e100
    ldy $d100
    sta seen+2
    sty seen+3
    lda #$37
    sta $01
    lda seen
    cmp at8000,x
    Equal()
    lda seen+1
    cmp ata000,x
    Equal()
    lda seen+2
    cmp ate000,x
    Equal()
    lda seen+3
    cmp atd000,x
    Equal()
    dex
    bpl values
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
seen:   .fill 4, 0
// $11 $22 $33 $44: RAM   $4c: cartridge at $8000   $48: cartridge at $a000
// $49: BASIC   $37: KERNAL   $77: I/O   $00: character ROM
//               0    1    2    3    4    5    6    7
at8000: .byte $11, $11, $11, $4c, $11, $11, $11, $4c
ata000: .byte $22, $22, $48, $48, $22, $22, $48, $48
ate000: .byte $33, $33, $37, $37, $33, $33, $37, $37
atd000: .byte $44, $44, $00, $00, $44, $77, $77, $77

#import "measure.asm"
}
* = $a100 "the cartridge at $a000"
    .byte $48
```

### Ultimax
The mode of the console MAX. The cartridge has the vectors of the CPU.

```kickass
//! cartridge: ultimax
//! run: cycles=5000000

* = $8000
    .byte $4c                   // the cartridge at $8000
* = $e000
start:
    sei
    ldx #$ff
    txs
    ldy #0
    lda #$2f                    // there is no KERNAL: everything is done here
    sta $00
    lda #$30                    // all RAM? No: this mode does not look at $01
    sta $01
    lda $8000                   // the cartridge is still there
    cmp #$4c
    bne bad
    lda #$77
    sta $d000                   // and so are the chips
    lda $d000
    cmp #$77
    bne bad
    lda #$5a                    // RAM from $0000 to $0fff
    sta $0fff
    lda $0fff
    cmp #$5a
    bne bad
    ldx #0                      // no RAM from $1000 on: no value stays there
hole:
    txa
    sta $1000
    cmp $1000
    bne !+
    iny                         // now and then it is the same by chance
!:  inx
    bne hole
    cpy #20
    bcs bad
    lda #$5a                    // the same at $a000 and $c000
    sta $a000
    cmp $a000
    beq bad
    sta $c000
    cmp $c000
    beq bad
good:
    lda $d011                   // wait for a new frame
    bpl good
!:  lda $d011
    bmi !-
passed:                         //! pal: line=0 hits>=100
    jmp good
bad:
    lda #2
    sta $d020
    jmp bad
nmi:
    rti
* = $fffa                       // the vectors of the CPU are in the cartridge too
    .word nmi, start, nmi
```

## constraints
- Code that sets `$01` to `$35` or `$34` takes the cartridge away. It MUST NOT run in the cartridge itself: copy it to RAM first, as the test does.
- Code at `$8000` MUST set the stack pointer first.
- RESTORE goes through the second address at `$8002`. Without an `RTI` there the program can stop.
- An Ultimax cartridge has no KERNAL and no character ROM. It must set up every chip itself.
- More than 16 KB needs a cartridge that switches banks. Each type does it in its own way.

## verification
- Covers: the three modes, in VICE. Real hardware has not been run.
- 8 KB and 16 KB: the start, the text through the KERNAL, and all eight values of `$01` at the four addresses. Ultimax: RAM, cartridge, chips and the empty areas.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects the cartridge with `$01` = `$31`.

## links
- `$01` without a cartridge: [../tasks/bank-switch-rom-ram.md](../tasks/bank-switch-rom-ram.md)
- the port: [../io/processor-port.md](../io/processor-port.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) and [../scripts/lib/measure.asm](../scripts/lib/measure.asm), run against the example on this page.
- idea: codebase64.net, [Memory management](https://codebase64.net/doku.php?id=base:memory_management) — CC BY-NC-SA 4.0. The code is this repository's own.
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): the start at `$FCE2`
