---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "MIDI with five makes of cartridge: registers, how to find out which one is there, messages."
keywords: [MIDI, Passport, DATEL, Sequential, ACIA 6850, running status, play note, synthesizer]
---

# MIDI with a cartridge
With a MIDI cartridge the C64 can play a synthesizer, or be played from a keyboard. This page has the addresses of five makes, a routine that finds out which one is connected, and short routines to send and receive.

## facts
- The C64 has no MIDI of its own. A cartridge adds it, and each make has its own addresses.
- The chip on all of them is a 6850. It sends and receives one byte at a time. The program looks at its status bits to know when.
- A note is three bytes: `$90` + channel (0 to 15), the note (60 = middle C), and how hard it is played (1 to 127). To end the note, send `$80` + channel, the same note and a force.

- When several messages in a row have the same first byte, the sender may leave it out after the first one. This is called running status, and keyboards do it. A receiver must remember the last first byte.
- Bytes from `$F8` up are single messages, such as the clock. They can come in the middle of another message and change nothing in it.

## lookup
### The five makes
| make | control | status | send | receive | start with | interrupt |
|---|---|---|---|---|---:|---|
| Passport, Syntech | `$DE08` | `$DE08` | `$DE09` | `$DE09` | `$11` | IRQ |
| DATEL, Siel, JMS | `$DE04` | `$DE06` | `$DE05` | `$DE07` | `$12` | IRQ |
| Sequential Circuits | `$DE00` | `$DE02` | `$DE01` | `$DE03` | `$11` | IRQ |
| Namesoft | `$DE00` | `$DE02` | `$DE01` | `$DE03` | `$11` | NMI |
| Maplin | `$DF00` | `$DF00` | `$DF01` | `$DF01` | `$12` | none |

`$11` divides the clock on the cartridge by 16, and `$12` by 64. Write `$13`, the reset, first.

### Registers of the Passport cartridge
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

With a clock divided by 64 the last digit is 2: `$32`, `$92` and `$B2`.

### Length of a message
| first byte | data bytes | message |
|---|---:|---|
| `$80`–`$8F` | 2 | end of a note |
| `$90`–`$9F` | 2 | note; with the force 0 it is the end of the note |
| `$A0`–`$BF` | 2 | pressure on one key, controller |
| `$C0`–`$DF` | 1 | program, pressure on all keys |
| `$E0`–`$EF` | 2 | pitch bend |
| `$F0`–`$F7` | differs | system messages; they end the running status |
| `$F8`–`$FF` | 0 | clock, start, stop and other single bytes |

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

The program for all makes: [../examples/io/midi-makes.asm](../examples/io/midi-makes.asm). It has `findmidi`, which tries the addresses one after the other, and this routine that puts messages together:

```kickass excerpt
// Give it every byte that comes, in A. Carry set: a message is complete in `message`.
collect: {
    cmp #$f8
    bcs nothing                 // clock and other single bytes may come anywhere
    cmp #$80
    bcc value
    cmp #$f0
    bcc !+
    lda #0                      // a system message: forget the status byte
!:  sta message
    lda #0
    sta count
nothing:
    clc
    rts
value:
    ldx message
    beq nothing                 // no status byte yet
    ldx count
    sta message+1,x
    lda message
    and #%11100000
    cmp #%11000000              // $C0 to $DF have one data byte
    beq complete
    inx
    cpx #2
    bcs complete
    stx count
    clc
    rts
complete:
    ldx #0                      // the next one may come without a status byte
    stx count
    sec
    rts
count: .byte 0
}
```

`findmidi` sends two bytes `$F7`, the end of a system message that never began. The chip is busy until the first one has left, and that shows that it is there. With no cartridge the addresses can give any value, so the routine wants exactly the right status, four times in a row.

## constraints
- I/O MUST be on: see [processor-port.md](processor-port.md).
- Without the cartridge, `send` can wait for ever, because nothing answers at `$DE08`.
- `send` waits until the byte before it has left. Call it where the time in the frame does not matter.
- You must call `receive` at least as often as bytes come, or bytes are lost. If many bytes come in, use the interrupt.
- Sequential and Namesoft have the same addresses. `findmidi` cannot tell them apart: when you use interrupts, be ready for both IRQ and NMI.
- `findmidi` writes to `$DE00`–`$DE09` and `$DF00`–`$DF01`. Another cartridge may take that as a command, for example to change its bank. Ask the user first.

## verification
- Covers: the routines with the five cartridges of VICE. Real hardware has not been run.
- The test checks the reset, the status after it, a note sent, and that nothing comes when no instrument is connected.
- The program for all makes runs once with each. It checks that the right addresses are found, that a byte is sent, and which interrupt the cartridge makes when it is ready to send.
- `collect` got a stream with status bytes left out, a clock byte inside a message and a system message, and every message came out right.
- Receiving a byte from an instrument, the timer chip and the drum clock have not been tested. They come from the manual.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- A copy that waits for the wrong status bit fails the test, as it should.

## links
- what else can be at `$DE00`: [../memory/map.md](../memory/map.md)
- cartridges: [../concepts/cartridge-modes.md](../concepts/cartridge-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the examples of this page.
- addresses, clock and interrupts of the five makes: VICE, [c64-midi.c](https://github.com/VICE-Team/svn-mirror/blob/main/vice/src/c64/cart/c64-midi.c)
- running status: [MIDI Specification: Running Status](http://midi.teragonaudio.com/tech/midispec/run.htm), by Jeff Glatt
- original manual: [Passport MIDI Interface User's Manual](https://mirrors.apple2.org.za/ftp.apple.asimov.net/documentation/hardware/misc/passport_midi.pdf): registers, control values and the bytes of a note, pages 15–22
- The code is this repository's own.
