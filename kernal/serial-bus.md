---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "Talk to a drive directly: find it, send commands, read answers, write to its memory."
keywords: [serial bus, IEC, LISTEN, TALK, drive command, M-W, M-R, find drive]
---

## facts
- The bus calls need no open file and no file number. They are good for short commands to the drive.
- **Send:** `LISTEN`, `SECOND`, `CIOUT` for every byte, `UNLSN`. The drive does the command after `UNLSN`.
- **Receive:** `TALK`, `TKSA`, `ACPTR` for every byte, `UNTLK`. Bit 6 of `$90` is set at the last byte.
- `M-W` puts bytes into the memory of the drive, and `M-R` reads them. So a program for the drive's own CPU gets there: this is how a fast loader begins.

## lookup
| symbol | address | does |
|---|---:|---|
| `LISTEN` | `$FFB1` | the drive listens |
| `SECOND` | `$FF93` | channel for `LISTEN` |
| `CIOUT` | `$FFA8` | sends a byte |
| `UNLSN` | `$FFAE` | end of sending |
| `TALK` | `$FFB4` | the drive talks |
| `TKSA` | `$FF96` | channel for `TALK` |
| `ACPTR` | `$FFA5` | receives a byte |
| `UNTLK` | `$FFAB` | end of receiving |

Registers: [registers.md](registers.md).

| command | bytes after it | does |
|---|---|---|
| `I` | | starts the disk again, clears the error |
| `M-W` | address low, high, number, then the data | writes to the memory of the drive |
| `M-R` | address low, high, number | reads from it; the answer comes on channel 15 |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=8000000
//! disk: empty

.const SECOND = $ff93
.const TKSA   = $ff96
.const ACPTR  = $ffa5
.const CIOUT  = $ffa8
.const UNTLK  = $ffab
.const UNLSN  = $ffae
.const LISTEN = $ffb1
.const TALK   = $ffb4
.const STATUS = $90

* = $0810
// Is there a drive with number A? Carry clear = yes.
finddevice: {
    ldx #0
    stx STATUS
    jsr LISTEN
    lda #$6f                    // channel 15
    jsr SECOND
    jsr UNLSN
    lda STATUS                  // bit 7: no answer
    asl
    rts
}

// Send the command at X/Y with A bytes to drive 8
command: {
    stx from
    sty from+1
    sta length
    lda #0
    sta STATUS
    lda #8
    jsr LISTEN
    lda #$6f                    // $60 + channel 15
    jsr SECOND
    ldx #0
!:  lda from: $ffff,x
    jsr CIOUT                   // X and Y are kept
    inx
    cpx length: #0
    bne !-
    jmp UNLSN                   // the drive now does the command
}

// Read the answer of channel 15 from drive 8 into answer. Out: X = number of bytes
getanswer: {
    lda #0
    sta STATUS
    lda #8
    jsr TALK
    lda #$6f
    jsr TKSA
    ldx #0
!:  jsr ACPTR
    sta answer,x
    inx
    lda STATUS                  // bit 6: that was the last byte
    beq !-
    jmp UNTLK
}
answer: .fill 40, 0

.encoding "petscii_upper"
mwrite: .text "M-W"             // write to the memory of the drive: address, number, bytes
        .byte $00, $05, 4, $11, $22, $33, $44
mwrite_end:
mread:  .text "M-R"             // read from the memory of the drive: address, number
        .byte $00, $05, 4
mread_end:
init:   .text "I"
init_end:

// ---- test ----
start:
    lda #8
    jsr finddevice
    Less()
    lda #9                      // there is no drive 9
    jsr finddevice
    bcs !+
    Fail()
!:
    jsr getanswer               // after power on the drive tells its name: 73
    lda answer
    cmp #'7'
    Equal()
    lda answer+1
    cmp #'3'
    Equal()

    lda #init_end - init
    ldx #<init
    ldy #>init
    jsr command
    jsr getanswer
    ldx #ok_end - ok - 1
!:  lda answer,x
    cmp ok,x
    Equal()
    dex
    bpl !-

    lda #mwrite_end - mwrite
    ldx #<mwrite
    ldy #>mwrite
    jsr command
    lda #mread_end - mread
    ldx #<mread
    ldy #>mread
    jsr command
    jsr getanswer
    ldx #3
!:  lda answer,x
    cmp mwrite+6,x
    Equal()
    dex
    bpl !-
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3
ok:     .text "00, OK,00,00"
ok_end:

#import "measure.asm"
```

## constraints
- `$90` MUST be 0 before you begin: the calls only set bits in it.
- The channel is a number from 0 to 15 plus `$60`. Channel 15, `$6F`, is for commands.
- `CIOUT` holds one byte back. Only `UNLSN` sends the last one, so never leave it out.
- The input buffer of a 1541 is short. Send a longer program in pieces, each with its own `M-W`.
- These calls work with every device on the bus. `M-W` and `M-R` depend on the drive: the addresses are those of a 1541.

## verification
- Covers: all eight calls with a 1541, in VICE. Real hardware has not been run.
- Drive 8 is found, and drive 9 is not. The first answer is 73, and after `I` it is `00, OK,00,00`.
- Four bytes go to `$0500` in the 1541 and come back.
- `scripts/test-sources.ps1` compares every address with c64ref.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that reads from another address.

## links
- with file numbers: [file-io.md](file-io.md)
- the lines of the bus: [../io/cia2.md](../io/cia2.md)
- fast loaders: [../tools/irq-loaders.md](../tools/irq-loaders.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt): the calls
- The code is this repository's own.
