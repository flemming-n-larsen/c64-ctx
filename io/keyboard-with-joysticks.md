---
type: reference
domain: io
granularity: recipe
verified: vice
summary: "Keyboard players together with one or two joysticks: safe keys and a tested read routine."
keywords: [keyboard and joystick, three players, extra buttons, ghost keys, key conflict, multiplayer]
---

## facts
- Both joysticks share CIA1 with the keyboard. Port 1 uses the lines of `$DC01` where keys are read, and port 2 uses the lines of `$DC00` that select a keyboard row.
- **Port 1 disturbs the keyboard.** A direction or the fire button looks like keys that nobody pressed.
- **Port 2 disturbs it less.** It makes no keys by itself, but it can make a held key look like another key in the same `$DC01` column.
- A held key can also connect the two ports, so one joystick shows up on the other.
- A joystick uses only 5 of the 8 lines of its port. Nine keys are on the lines that no joystick uses, and they work at any time together with both joysticks.

## lookup — the nine safe keys
| `$DC00` bit cleared | `$DC01` bit 5 | bit 6 | bit 7 |
|---|---|---|---|
| 5 (`$DF`) | `:` | `@` | `,` |
| 6 (`$BF`) | `=` | `↑` | `/` |
| 7 (`$7F`) | `C=` | `Q` | `RUN/STOP` |

If three held keys are corners of a rectangle in this table, the fourth corner looks pressed too. Five keys can be chosen so that this never matters. This set lies well under the hands:

| key | player 3 |
|---|---|
| `@` | up |
| `/` | down |
| `:` | left |
| `=` | right |
| `C=` | fire |

## lookup — wrong readings with random joystick movement
| keys in the game | joysticks | keys read wrong | joystick read wrong |
|---|---|---:|---:|
| the five keys above | both | 0 of 160 | 0 of 160 |
| `A` `S` `W` `SPACE` | port 2 only | 0 of 128 | 0 of 128 |
| `W` `A` `S` `D` | port 2 only | 17 of 128 | 10 of 128 |
| `A` `S` `W` `SPACE` | port 1 only | 50 of 128 | 10 of 128 |
| `A` `S` `W` `SPACE` | both | 35 of 80 | port 1: 16, port 2: 11 |
| the five keys above + `Q` + `RUN/STOP` | none | 54 of 128 | — |

With one joystick, use port 2, and choose keys from different `$DC01` columns. `A` and `D` share a column, so `WASD` fails.

## constraints
- Two joysticks and one keyboard player work at full speed: every direction and fire can be read in every frame. The routine below takes 144 cycles, less than 1% of a PAL frame.
- A second keyboard player cannot get a full set of safe keys. Seven safe keys already give wrong readings.
- As extra buttons for joystick players, up to five of the safe keys can be used, as long as no four of them are the corners of a rectangle in the table.
- Other keys held at the same time can still disturb the reading.
- Select no keyboard row (`$FF` in `$DC00`) before reading the joysticks.

## examples
```kickass
// Two joysticks and a third player on the keyboard, read once per frame.
BasicUpstart2(start)
//! run: cycles=8000000

.const joy1 = $c000             // all three: bit 0 up, 1 down, 2 left, 3 right, 4 fire
.const joy2 = $c001             // a cleared bit means pressed
.const joy3 = $c002
.const row5 = $c003
.const row6 = $c004
.const row7 = $c005

* = $0810
start:
    sei                         // the KERNAL keyboard scan must not run in between
    lda #$7f
    sta $dc0d
    lda $dc0d
    lda #$ff
    sta $dc02                   // port A: output
    lda #0
    sta $dc03                   // port B: input
frame:
    lda #248
!:  cmp $d012
    bne !-
read:                           //! pal: line=248 cycle=3-9 hits>=100
    lda #$ff                    // no keyboard row selected: only the joysticks answer
    sta $dc00
    lda $dc01
    ora #$e0
    sta joy1
    lda $dc00
    ora #$e0
    sta joy2
    lda #%11011111              // the three keyboard rows no joystick touches
    sta $dc00
    lda $dc01
    sta row5
    lda #%10111111
    sta $dc00
    lda $dc01
    sta row6
    lda #%01111111
    sta $dc00
    lda $dc01
    sta row7
    lda #$ff
    sta joy3
    key(row7, $20)              // C=   fire
    key(row6, $20)              // =    right
    key(row5, $20)              // :    left
    key(row6, $80)              // /    down
    key(row5, $40)              // @    up
done:                           //! pal: line=250 cycle=21-27 hits>=100
!:  lda $d012                   // the game runs here
    cmp #248
    beq !-
    jmp frame

.macro key(row, bit) {          // C = 1 when the key is up
    lda row
    and #bit
    cmp #bit
    rol joy3
}
```

## verification
- Covers: PAL in VICE. Real hardware has not been run.
- `scripts/test-vice.ps1` assembles and runs the example, and checks how long the reading takes. Measured with VICE 3.11 x64sc and Kick Assembler 5.25.
- The table and the routine were tested by sending key presses to the VICE window, for two joysticks and the keys at the same time. The routine gave the right value for all three players in 408 of 408 cases: all 32 combinations of the five keys, with random joystick positions. The test script does not repeat this.
- The test was seen to fail on a copy with one `NOP` more in the routine.
- VICE follows every connection made by held keys and joysticks. Its notes say that the rules were checked against tests on one real C64.

## links
- joystick ports: [joystick.md](joystick.md)
- CIA1: [cia1.md](cia1.md)

## sources
- measurement: [../scripts/test-vice.ps1](../scripts/test-vice.ps1) run against the example on this page. The code is this repository's own.
- VICE: [c64cia1.c](https://svn.code.sf.net/p/vice-emu/code/trunk/vice/src/c64/c64cia1.c) and the notes on [CIA port tests](https://svn.code.sf.net/p/vice-emu/code/testprogs/CIA/ciaports/readme.txt)
- key positions: [../charset/keyboard-matrix.md](../charset/keyboard-matrix.md)
