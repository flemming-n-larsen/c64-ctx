---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Send and receive MIDI with a Passport cartridge: registers and three short routines."
keywords: [MIDI, Passport, ACIA, 6850, cartridge, play note, synthesizer]
---

## facts
- The C64 has no MIDI. A cartridge adds it, and each make has its own addresses. This page is for **Passport**.
- The chip is a 6850. It sends and receives one byte at a time, and the program waits for its status bits.
- A note is three bytes: `$90` + channel (0 to 15), the note (60 = middle C), and the force (1 to 127). `$80` + channel with the same note and a force ends it.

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
The routines stand first. Everything after `// ---- test ----` is only the test.

```kickass
BasicUpstart2(start)
//! run: cycles=9000000
//! midi: passport

.const CONTROL = $de08          // write: control, read: status
.const DATA    = $de09

* = $0810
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

// ---- test ----
start:
    TestInit()
    jsr initmidi
    lda CONTROL                 // ready to send, nothing received
    and #%00000011
    cmp #%00000010
    Equal()
    ldx #60                     // the middle C
    ldy #100
    jsr noteon
    cpx #60
    Equal()
    cpy #100
    Equal()
    jsr receive                 // no instrument: nothing comes
    bcc !+
    Fail()
!:  jsr test_frame
passed:                         //! pal: line=100 hits>=100
    jmp *-3

#import "measure.asm"
```

## constraints
- I/O MUST be on: see [processor-port.md](processor-port.md).
- Without the cartridge `send` can wait for ever, since nothing answers at `$DE08`.
- `send` waits until the byte before has left. Call it where the time of the frame does not matter.
- `receive` must be called at least as often as bytes come, or bytes are lost. Use the interrupt when much comes in.
- Other makes, such as DATEL, use other addresses. The program must know which one it runs with.

## verification
- Covers: the routines with the Passport cartridge of VICE. Real hardware has not been run.
- Reset, the status after it, a note sent, and that nothing comes when no instrument is connected.
- Receiving a byte, the interrupts, the timer chip and the drum clock were not run. They come from the manual.
- `scripts/test-vice.ps1` runs the program. It only reaches `passed:` when every result is right. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The test was seen to fail on a copy that waits for the wrong status bit.

## links
- what else can be at `$DE00`: [../memory/map.md](../memory/map.md)
- cartridges: [../concepts/cartridge-modes.md](../concepts/cartridge-modes.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page.
- original manual: [Passport MIDI Interface User's Manual](https://mirrors.apple2.org.za/ftp.apple.asimov.net/documentation/hardware/misc/passport_midi.pdf): registers, control values and the bytes of a note, pages 15–22
- The code is this repository's own.
