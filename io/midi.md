---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Send and receive MIDI with a Passport cartridge: registers and three short routines."
keywords: [MIDI, Passport, ACIA, 6850, cartridge, play note, synthesizer]
---

# MIDI with a Passport cartridge
With a MIDI cartridge the C64 can play a synthesizer. This page has the registers of the Passport cartridge, and short routines to start the chip, send a byte or a note, and receive a byte.

## facts
- The C64 has no MIDI of its own. A cartridge adds it, and each make has its own addresses. This page is about **Passport**.
- The chip on the cartridge is a 6850. It sends and receives one byte at a time. The program looks at its status bits to know when.
- A note is three bytes: `$90` + channel (0 to 15), the note (60 = middle C), and how hard it is played (1 to 127). To end the note, send `$80` + channel, the same note and a force.

## lookup
| address | write | read |
|---:|---|---|
| `$DE08` | control | status |
| `$DE09` | send a byte | the byte that came |
| `$DE00`–`$DE07` | timer chip 6840 | |
| `$DE30` | drum clock on | |
| `$DE38` | drum clock off | |

| status bit | 1 means |
|---:|---|
| 0 | a byte has come. Reading `$DE09` clears it |
| 1 | ready to send |

| control | does |
|---:|---|
| `$13` | reset |
| `$11` | no interrupts |
| `$31` | interrupt when ready to send |
| `$91` | interrupt when a byte has come |
| `$B1` | both |

## examples
The whole program: [../examples/io/midi.asm](../examples/io/midi.asm)

The most important lines:

```kickass excerpt
.const CONTROL = $de08          // write: control, read: status
.const DATA    = $de09
// ...
// Once at the start
initmidi: {
    lda #$13                    // reset. This must come first.
    sta CONTROL
    lda #$11                    // 8 bits, clock divided by 16, no interrupts
    sta CONTROL
    rts
}

// Send the byte in A. X and Y are kept.
send: {
    pha
!:  lda CONTROL                 // bit 1: ready for the next byte
    and #%00000010
    beq !-
    pla
    sta DATA
    rts
}

// Get a byte. Carry set: it is in A. Carry clear: nothing has come.
receive: {
    lda CONTROL                 // bit 0: a byte has come
    lsr
    bcc !+
    lda DATA
    sec
!:  rts
}

// Play note X on channel 1 with the force Y
noteon: {
    lda #$90
    jsr send
    txa
    jsr send
    tya
    jmp send
}
```

## constraints
- I/O MUST be on: see [processor-port.md](processor-port.md).
- Without the cartridge, `send` can wait for ever, because nothing answers at `$DE08`.
- `send` waits until the byte before it has left. Call it where the time in the frame does not matter.
- You must call `receive` at least as often as bytes come, or bytes are lost. If many bytes come in, use the interrupt.
- Other makes, such as DATEL, use other addresses. The program must know which one it runs with.

## verification
- Covers: the routines with the Passport cartridge of VICE. Real hardware has not been run.
- The test checks the reset, the status after it, a note sent, and that nothing comes when no instrument is connected.
- Receiving a byte, the interrupts, the timer chip and the drum clock have not been tested. They come from the manual.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits for the wrong status bit fails the test, as it should.

## links
- what else can be at `$DE00`: [../memory/map.md](../memory/map.md)
- cartridges: [../concepts/cartridge-modes.md](../concepts/cartridge-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example of this page.
- original manual: [Passport MIDI Interface User's Manual](https://mirrors.apple2.org.za/ftp.apple.asimov.net/documentation/hardware/misc/passport_midi.pdf): registers, control values and the bytes of a note, pages 15–22
- The code is this repository's own.
