---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "Write and read a file byte by byte, and ask the drive whether it went well."
keywords: [file I/O, OPEN, CHKIN, CHKOUT, sequential file, drive status, error channel]
---

## facts
- `OPEN` gives a file a number. `CHKIN` or `CHKOUT` then makes it the source of `CHRIN` or the target of `CHROUT`. `CLRCHN` goes back to keyboard and screen, and `CLOSE` ends it.
- `OPEN` does not tell that a file is missing. The carry is clear, and only the drive knows. Ask it through channel 15.
- After the last byte, `READST` gives `$40`. Look at it after every `CHRIN`.
- To load or save a whole piece of memory, use `LOAD` and `SAVE`: see [../tasks/load-save-file.md](../tasks/load-save-file.md).

## lookup
| symbol | address | does |
|---|---:|---|
| `SETNAM` | `$FFBD` | sets the name |
| `SETLFS` | `$FFBA` | sets file number, device and channel |
| `OPEN` | `$FFC0` | opens the file |
| `CHKIN` | `$FFC6` | `CHRIN` now reads from the file |
| `CHKOUT` | `$FFC9` | `CHROUT` now writes to the file |
| `CHRIN` | `$FFCF` | reads a byte |
| `CHROUT` | `$FFD2` | writes a byte |
| `READST` | `$FFB7` | status after a byte |
| `CLRCHN` | `$FFCC` | back to keyboard and screen |
| `CLOSE` | `$FFC3` | closes the file |

Registers: [registers.md](registers.md).

| error in A, carry set | means |
|---:|---|
| 1 | too many files: 10 are open |
| 2 | this file number is open already |
| 3 | this file number is not open |
| 4 | file not found, from `LOAD` |
| 5 | device not present |
| 6 | not an input file |
| 7 | not an output file |
| 8 | no file name |
| 9 | wrong device number |

| `READST` on the serial bus | means |
|---:|---|
| `$01` | time out while writing |
| `$02` | time out while reading |
| `$40` | that was the last byte |
| `$80` | device not present |

| answer of the drive | means |
|---|---|
| `00, OK,00,00` | no error |
| `62,FILE NOT FOUND,00,00` | the file is not there |
| `63,FILE EXISTS,00,00` | a new file cannot have this name |
| `73,CBM DOS V2.6 1541,00,00` | the drive was just switched on |

| name | opens |
|---|---|
| `NAME,S,W` | a new sequential file for writing |
| `NAME,S,R` | a sequential file for reading |
| `NAME,P,W`, `NAME,P,R` | the same for a program file |

## examples
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=13000000
//! disk: empty

.const READST = $ffb7
.const SETLFS = $ffba
.const SETNAM = $ffbd
.const OPEN   = $ffc0
.const CLOSE  = $ffc3
.const CHKIN  = $ffc6
.const CHKOUT = $ffc9
.const CLRCHN = $ffcc
.const CHRIN  = $ffcf
.const CHROUT = $ffd2

* = $0810
// Write 250 bytes from data to a new sequential file. Carry set = error, number in A.
writefile: {
    lda #writename_end - writename
    ldx #<writename
    ldy #>writename
    jsr SETNAM
    lda #2                      // file number, drive, channel 2 to 14
    ldx #8
    ldy #2
    jsr SETLFS
    jsr OPEN
    bcs error
    ldx #2                      // from now on CHROUT goes to the file
    jsr CHKOUT
    bcs error
    ldx #0
!:  lda data,x
    jsr CHROUT                  // X is kept
    inx
    cpx #250
    bne !-
    jsr READST                  // not 0: something went wrong
    cmp #1                      // carry set when it is not 0
error:
    php
    pha
    jsr CLRCHN                  // CHROUT goes to the screen again
    lda #2
    jsr CLOSE                   // without this the file is not finished
    pla
    plp
    rts
}

// Read the file into copy until it ends. Out: Y = number of bytes. Carry set = error.
readfile: {
    lda #readname_end - readname
    ldx #<readname
    ldy #>readname
    jsr SETNAM
    lda #2
    ldx #8
    ldy #2
    jsr SETLFS
    jsr OPEN
    bcs error
    ldx #2
    jsr CHKIN
    bcs error
    ldy #0
!:  jsr CHRIN                   // X and Y are kept
    sta copy,y
    iny
    jsr READST                  // 0: more to come, $40: that was the last byte
    beq !-
    eor #$40                    // 0 when nothing else is wrong
    cmp #1                      // carry set when it is not 0
error:
    php
    pha
    jsr CLRCHN
    lda #2
    sty length
    jsr CLOSE
    ldy length: #0
    pla
    plp
    rts
}

// Ask the drive how it went. Out: text in answer, A = first figure ("0" or "1" = no error)
drivestatus: {
    lda #0                      // no name
    jsr SETNAM
    lda #15
    ldx #8
    ldy #15                     // channel 15
    jsr SETLFS
    jsr OPEN
    ldx #15
    jsr CHKIN
    ldx #0
!:  jsr CHRIN
    sta answer,x
    inx
    jsr READST
    beq !-
    jsr CLRCHN
    lda #15
    jsr CLOSE
    lda answer
    rts
}

.encoding "petscii_upper"
writename: .text "SCORES,S,W"   // S = sequential file, W = write
writename_end:
readname:  .text "SCORES,S,R"   // R = read
readname_end:
answer: .fill 40, 0
data:   .fill 250, (i * 7 + 3) & 255
copy:   .fill 256, 0

// ---- test ----
start:
    jsr drivestatus             // "73,CBM DOS V2.6 1541,00,00"
    cmp #'7'
    Equal()

    jsr readfile                // the file is not there. OPEN does not tell!
    jsr drivestatus
    cmp #'6'                    // "62,FILE NOT FOUND,00,00"
    Equal()
    lda answer+1
    cmp #'2'
    Equal()

    jsr writefile
    Less()
    jsr drivestatus
    cmp #'0'
    Equal()
    jsr readfile
    Less()
    cpy #250
    Equal()
    ldx #249
!:  lda data,x
    cmp copy,x
    Equal()
    dex
    cpx #$ff
    bne !-

    jsr writefile               // it is there now: no new file
    jsr drivestatus
    cmp #'6'                    // "63,FILE EXISTS,00,00"
    Equal()
    lda answer+1
    cmp #'3'
    Equal()

    lda #3                      // drive 9 is not there: error 5 from OPEN
    ldx #9
    ldy #2
    jsr SETLFS
    lda #1
    ldx #<readname
    ldy #>readname
    jsr SETNAM
    jsr OPEN
    bcs !+
    Fail()
!:  cmp #5
    Equal()
    lda #3
    jsr CLOSE
    jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- A file that was written MUST be closed, or it cannot be read later.
- Channels 2 to 14 are for files. Channel 15 takes commands and gives the status. Channels 0 and 1 are for `LOAD` and `SAVE`.
- Names use PETSCII. In Kick Assembler: `.encoding "petscii_upper"`.
- `CHRIN` MUST NOT be called after the last byte.
- The KERNAL is slow: see [../tasks/load-save-file.md](../tasks/load-save-file.md). For more than a high score table, load whole files, or use a fast loader.
- After an error from `OPEN`, `CLOSE` the file number too.

## verification
- Covers: writing, reading and three errors with a 1541, in VICE. Real hardware has not been run.
- 250 bytes are written and read back. A missing file, an existing file and a missing drive give the answers in the tables.
- The other error numbers were read in the KERNAL listing at `$F6FB`, and the status bits in the Programmer's Reference Guide.
- `scripts/test-sources.ps1` compares every address with c64ref.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that expects error 4 from a missing drive.

## links
- whole files: [../tasks/load-save-file.md](../tasks/load-save-file.md)
- directly on the bus: [serial-bus.md](serial-bus.md)
- disk images: [../io/disk-formats.md](../io/disk-formats.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- c64ref: [c64disasm/c64disasm_cbm.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/c64disasm/c64disasm_cbm.txt): error numbers
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt): status bits
- The code is this repository's own.
