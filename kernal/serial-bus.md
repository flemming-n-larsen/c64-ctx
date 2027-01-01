---
type: reference
domain: kernal
granularity: recipe
verified: vice
summary: "Talk to a drive directly: find it, send commands, read answers, write to its memory."
keywords: [serial bus, IEC, LISTEN, TALK, drive command, M-W, M-R, find drive]
---

# Talking to a disk drive directly
The disk drive is connected through the serial bus. With the calls on this page you can check whether a drive is there, send it commands, read its answers, and write to its memory.

## facts
- The bus calls need no open file and no file number, so they are good for short commands to the drive.
- **Send:** call `LISTEN`, `SECOND`, `CIOUT` for every byte, then `UNLSN`. The drive carries out the command after `UNLSN`.
- **Receive:** call `TALK`, `TKSA`, `ACPTR` for every byte, then `UNTLK`. Bit 6 of `$90` is set at the last byte.
- `M-W` puts bytes into the memory of the drive, and `M-R` reads them. This is how you get a program to the drive's own CPU, and how a fast loader begins.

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
The whole program: [../examples/kernal/serial-bus.asm](../examples/kernal/serial-bus.asm)

The most important lines:

```kickass excerpt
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
```

## constraints
- `$90` MUST be 0 before you begin, because the calls only set bits in it.
- The channel is a number from 0 to 15 plus `$60`. Channel 15, `$6F`, is for commands.
- `CIOUT` always holds one byte back. Only `UNLSN` sends the last one, so never leave it out.
- The input buffer of a 1541 is short. Send a longer program in pieces, each with its own `M-W`: see [../drive/own-code.md](../drive/own-code.md).
- These calls work with every device on the bus. `M-W` and `M-R` depend on the drive: the addresses here are those of a 1541.

## verification
- Covers: all eight calls with a 1541, in VICE. Real hardware has not been run.
- The test finds drive 8, and does not find drive 9. The first answer is 73, and after `I` it is `00, OK,00,00`.
- Four bytes are sent to `$0500` in the 1541 and read back.
- `scripts/test-sources.ps1` compares every address with c64ref.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result, cycle number and size is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that reads from another address fails the test, as it should.

## links
- with file numbers: [file-io.md](file-io.md)
- the lines of the bus: [../io/cia2.md](../io/cia2.md)
- run a program in the drive: [../drive/own-code.md](../drive/own-code.md)
- a fast loader: [../drive/irq-loader.md](../drive/irq-loader.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- c64ref: [kernal/kernal_prg.txt](https://github.com/mist64/c64ref/blob/d9e288a9024d756e3216adc8ad6cba972fcb164e/src/kernal/kernal_prg.txt): the calls
- The code is this repository's own.
